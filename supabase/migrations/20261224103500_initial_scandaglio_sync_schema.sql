-- Scandaglio multi-device sync schema (US-802 / US-803)
-- Mirrors Drift SQLite tables 1:1 with exact Decimal TEXT columns, UUIDv7 TEXT
-- primary keys, soft deletes (`deleted_at`), server-monotonic `server_updated_at`
-- watermarks for clock-skew-safe incremental pulls, and strict Postgres RLS.

create schema if not exists private;
revoke all on schema private from public;
grant usage on schema private to authenticated;

-- ---------------------------------------------------------------------------
-- 1. Core tables
-- ---------------------------------------------------------------------------

create table public.workspaces (
  id text primary key,
  owner_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  name text not null,
  currency text not null,
  vat_rate text not null,
  target_food_cost text not null,
  default_q_factor text not null,
  costing_method text not null check (costing_method in ('lastPrice', 'weightedAverage')),
  created_at timestamptz not null,
  updated_at timestamptz not null,
  deleted_at timestamptz,
  server_updated_at timestamptz not null default clock_timestamp()
);

create table public.workspace_members (
  workspace_id text not null references public.workspaces(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  role text not null default 'owner' check (role in ('owner', 'chef', 'viewer')),
  created_at timestamptz not null default clock_timestamp(),
  primary key (workspace_id, user_id)
);

create table public.ingredients (
  id text primary key,
  workspace_id text not null references public.workspaces(id) on delete cascade,
  name text not null,
  category text not null default '',
  dimension text not null check (dimension in ('mass', 'volume', 'count')),
  yield_fraction text not null,
  default_unit_cost_amount text,
  default_unit_cost_currency text,
  density_g_per_ml text,
  grams_per_piece text,
  created_at timestamptz not null,
  updated_at timestamptz not null,
  deleted_at timestamptz,
  server_updated_at timestamptz not null default clock_timestamp()
);

create table public.purchases (
  id text primary key,
  workspace_id text not null references public.workspaces(id) on delete cascade,
  purchased_at timestamptz not null,
  currency text not null,
  supplier text not null default '',
  note text not null default '',
  created_at timestamptz not null,
  updated_at timestamptz not null,
  deleted_at timestamptz,
  server_updated_at timestamptz not null default clock_timestamp()
);

create table public.purchase_lines (
  id text primary key,
  workspace_id text not null references public.workspaces(id) on delete cascade,
  purchase_id text not null references public.purchases(id) on delete cascade,
  ingredient_id text not null references public.ingredients(id) on delete restrict,
  position integer not null,
  pack_count text not null,
  pack_size_amount text not null,
  pack_size_unit text not null,
  total_price_amount text not null,
  currency text not null,
  created_at timestamptz not null,
  updated_at timestamptz not null,
  deleted_at timestamptz,
  server_updated_at timestamptz not null default clock_timestamp()
);

create table public.recipes (
  id text primary key,
  workspace_id text not null references public.workspaces(id) on delete cascade,
  name text not null,
  portions text not null,
  q_factor_fraction text,
  target_food_cost_fraction text,
  menu_price_amount text,
  menu_price_currency text,
  notes text not null default '',
  created_at timestamptz not null,
  updated_at timestamptz not null,
  deleted_at timestamptz,
  server_updated_at timestamptz not null default clock_timestamp()
);

create table public.recipe_lines (
  id text primary key,
  workspace_id text not null references public.workspaces(id) on delete cascade,
  recipe_id text not null references public.recipes(id) on delete cascade,
  ingredient_id text not null references public.ingredients(id) on delete restrict,
  position integer not null,
  quantity_amount text not null,
  quantity_unit text not null,
  created_at timestamptz not null,
  updated_at timestamptz not null,
  deleted_at timestamptz,
  server_updated_at timestamptz not null default clock_timestamp()
);

-- ---------------------------------------------------------------------------
-- 2. Foreign-key, RLS, and delta-sync indexes
-- ---------------------------------------------------------------------------

create index idx_workspaces_owner_id on public.workspaces (owner_id);
create index idx_workspaces_server_updated_at on public.workspaces (server_updated_at);

create index idx_workspace_members_user_id on public.workspace_members (user_id);

create index idx_ingredients_workspace_sync on public.ingredients (workspace_id, server_updated_at);
create index idx_purchases_workspace_sync on public.purchases (workspace_id, server_updated_at);
create index idx_purchase_lines_workspace_sync on public.purchase_lines (workspace_id, server_updated_at);
create index idx_purchase_lines_purchase_id on public.purchase_lines (purchase_id);
create index idx_purchase_lines_ingredient_id on public.purchase_lines (ingredient_id);
create index idx_recipes_workspace_sync on public.recipes (workspace_id, server_updated_at);
create index idx_recipe_lines_workspace_sync on public.recipe_lines (workspace_id, server_updated_at);
create index idx_recipe_lines_recipe_id on public.recipe_lines (recipe_id);
create index idx_recipe_lines_ingredient_id on public.recipe_lines (ingredient_id);

-- ---------------------------------------------------------------------------
-- 3. Private helper functions & triggers
-- ---------------------------------------------------------------------------

-- Fast membership lookup used by RLS policies. Lives in non-exposed `private`
-- schema and checks the calling user via auth.uid().
create or replace function private.is_workspace_member(p_workspace_id text)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from public.workspace_members wm
    where wm.workspace_id = p_workspace_id
      and wm.user_id = (select auth.uid())
  );
$$;

revoke all on function private.is_workspace_member(text) from public, anon, service_role;
grant execute on function private.is_workspace_member(text) to authenticated;

-- Automatically register the workspace creator as owner in workspace_members.
create or replace function private.add_workspace_owner_member()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into public.workspace_members (workspace_id, user_id, role)
  values (new.id, new.owner_id, 'owner')
  on conflict (workspace_id, user_id) do nothing;
  return new;
end;
$$;

revoke all on function private.add_workspace_owner_member() from public, anon, authenticated, service_role;

create trigger trg_workspaces_add_owner_member
  after insert on public.workspaces
  for each row
  execute function private.add_workspace_owner_member();

-- Prevent stale offline writes from overwriting newer rows (LWW on updated_at)
-- and stamp server_updated_at with monotonic server clock for delta pulls.
create or replace function private.lww_sync_guard()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  if tg_op = 'UPDATE' and new.updated_at < old.updated_at then
    return old;
  end if;
  new.server_updated_at := clock_timestamp();
  return new;
end;
$$;

revoke all on function private.lww_sync_guard() from public, anon, authenticated, service_role;

-- Keep workspace ownership immutable across normal updates.
create or replace function private.protect_workspace_owner()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  new.owner_id := old.owner_id;
  return new;
end;
$$;

revoke all on function private.protect_workspace_owner() from public, anon, authenticated, service_role;

create trigger trg_workspaces_protect_owner
  before update on public.workspaces
  for each row execute function private.protect_workspace_owner();

create trigger trg_workspaces_lww_sync
  before insert or update on public.workspaces
  for each row execute function private.lww_sync_guard();

create trigger trg_ingredients_lww_sync
  before insert or update on public.ingredients
  for each row execute function private.lww_sync_guard();

create trigger trg_purchases_lww_sync
  before insert or update on public.purchases
  for each row execute function private.lww_sync_guard();

create trigger trg_purchase_lines_lww_sync
  before insert or update on public.purchase_lines
  for each row execute function private.lww_sync_guard();

create trigger trg_recipes_lww_sync
  before insert or update on public.recipes
  for each row execute function private.lww_sync_guard();

create trigger trg_recipe_lines_lww_sync
  before insert or update on public.recipe_lines
  for each row execute function private.lww_sync_guard();

-- ---------------------------------------------------------------------------
-- 4. Least-privilege Data API grants (no anon access, no hard DELETE)
-- ---------------------------------------------------------------------------

revoke all on all tables in schema public from public, anon;

grant usage on schema public to authenticated;
grant select, insert, update on
  public.workspaces,
  public.ingredients,
  public.purchases,
  public.purchase_lines,
  public.recipes,
  public.recipe_lines
to authenticated;
grant select on public.workspace_members to authenticated;

-- ---------------------------------------------------------------------------
-- 5. Row-Level Security (RLS) policies
-- ---------------------------------------------------------------------------

alter table public.workspaces enable row level security;
alter table public.workspace_members enable row level security;
alter table public.ingredients enable row level security;
alter table public.purchases enable row level security;
alter table public.purchase_lines enable row level security;
alter table public.recipes enable row level security;
alter table public.recipe_lines enable row level security;

-- Workspaces: readable by members or creator, creatable for self, updatable by members.
create policy "workspaces_select_member"
  on public.workspaces for select
  to authenticated
  using (
    owner_id = (select auth.uid())
    or (select private.is_workspace_member(id))
  );

create policy "workspaces_insert_owner"
  on public.workspaces for insert
  to authenticated
  with check (owner_id = (select auth.uid()));

create policy "workspaces_update_member"
  on public.workspaces for update
  to authenticated
  using ((select private.is_workspace_member(id)))
  with check ((select private.is_workspace_member(id)));

-- Workspace members: users only see their own memberships.
create policy "workspace_members_select_own"
  on public.workspace_members for select
  to authenticated
  using (user_id = (select auth.uid()));

-- Ingredients
create policy "ingredients_select_member"
  on public.ingredients for select
  to authenticated
  using ((select private.is_workspace_member(workspace_id)));

create policy "ingredients_insert_member"
  on public.ingredients for insert
  to authenticated
  with check ((select private.is_workspace_member(workspace_id)));

create policy "ingredients_update_member"
  on public.ingredients for update
  to authenticated
  using ((select private.is_workspace_member(workspace_id)))
  with check ((select private.is_workspace_member(workspace_id)));

-- Purchases
create policy "purchases_select_member"
  on public.purchases for select
  to authenticated
  using ((select private.is_workspace_member(workspace_id)));

create policy "purchases_insert_member"
  on public.purchases for insert
  to authenticated
  with check ((select private.is_workspace_member(workspace_id)));

create policy "purchases_update_member"
  on public.purchases for update
  to authenticated
  using ((select private.is_workspace_member(workspace_id)))
  with check ((select private.is_workspace_member(workspace_id)));

-- Purchase lines
create policy "purchase_lines_select_member"
  on public.purchase_lines for select
  to authenticated
  using ((select private.is_workspace_member(workspace_id)));

create policy "purchase_lines_insert_member"
  on public.purchase_lines for insert
  to authenticated
  with check ((select private.is_workspace_member(workspace_id)));

create policy "purchase_lines_update_member"
  on public.purchase_lines for update
  to authenticated
  using ((select private.is_workspace_member(workspace_id)))
  with check ((select private.is_workspace_member(workspace_id)));

-- Recipes
create policy "recipes_select_member"
  on public.recipes for select
  to authenticated
  using ((select private.is_workspace_member(workspace_id)));

create policy "recipes_insert_member"
  on public.recipes for insert
  to authenticated
  with check ((select private.is_workspace_member(workspace_id)));

create policy "recipes_update_member"
  on public.recipes for update
  to authenticated
  using ((select private.is_workspace_member(workspace_id)))
  with check ((select private.is_workspace_member(workspace_id)));

-- Recipe lines
create policy "recipe_lines_select_member"
  on public.recipe_lines for select
  to authenticated
  using ((select private.is_workspace_member(workspace_id)));

create policy "recipe_lines_insert_member"
  on public.recipe_lines for insert
  to authenticated
  with check ((select private.is_workspace_member(workspace_id)));

create policy "recipe_lines_update_member"
  on public.recipe_lines for update
  to authenticated
  using ((select private.is_workspace_member(workspace_id)))
  with check ((select private.is_workspace_member(workspace_id)));

-- ---------------------------------------------------------------------------
-- 6. Enable Realtime notifications on synced tables
-- ---------------------------------------------------------------------------

alter publication supabase_realtime add table
  public.workspaces,
  public.ingredients,
  public.purchases,
  public.purchase_lines,
  public.recipes,
  public.recipe_lines;
