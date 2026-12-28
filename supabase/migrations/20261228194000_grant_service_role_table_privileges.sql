-- ============================================================================
-- Grant least-privilege table access to service_role for server-side Edge
-- Functions (such as delete-account), while keeping anon completely revoked
-- and authenticated restricted to RLS-enforced SELECT/INSERT/UPDATE.
-- ============================================================================

grant usage on schema public to service_role;

grant select, insert, update, delete on
  public.workspaces,
  public.workspace_members,
  public.ingredients,
  public.purchases,
  public.purchase_lines,
  public.recipes,
  public.recipe_lines
to service_role;
