import "jsr:@supabase/functions-js/edge-runtime.d.ts";
import { withSupabase } from "@supabase/server";

const REVERSE_FK_WORKSPACE_TABLES = [
  "recipe_lines",
  "purchase_lines",
  "recipes",
  "purchases",
  "ingredients",
  "workspace_members",
] as const;

export default {
  fetch: withSupabase({ auth: "user" }, async (req, ctx) => {
    if (req.method !== "POST") {
      return Response.json(
        { error: "Method not allowed. Use POST." },
        { status: 405 },
      );
    }

    const userId = ctx.userClaims?.id;
    if (!userId) {
      return Response.json(
        { error: "Missing authenticated user identity." },
        { status: 401 },
      );
    }

    const admin = ctx.supabaseAdmin;

    // 1. Find workspaces owned by the calling user and clean up child rows in
    // reverse foreign-key order (purchase_lines & recipe_lines reference
    // ingredients with ON DELETE RESTRICT, so deleting them first guarantees
    // clean cascade removal).
    const { data: ownedWorkspaces, error: listErr } = await admin
      .from("workspaces")
      .select("id")
      .eq("owner_id", userId);

    if (listErr) {
      return Response.json(
        { error: `Failed to inspect user workspaces: ${listErr.message}` },
        { status: 500 },
      );
    }

    for (const ws of ownedWorkspaces ?? []) {
      const wsId = ws.id as string;
      for (const table of REVERSE_FK_WORKSPACE_TABLES) {
        const { error } = await admin
          .from(table)
          .delete()
          .eq("workspace_id", wsId);
        if (error) {
          return Response.json(
            { error: `Failed to clean ${table}: ${error.message}` },
            { status: 500 },
          );
        }
      }

      const { error: wsDeleteErr } = await admin
        .from("workspaces")
        .delete()
        .eq("id", wsId);
      if (wsDeleteErr) {
        return Response.json(
          { error: `Failed to delete workspace: ${wsDeleteErr.message}` },
          { status: 500 },
        );
      }
    }

    // 2. Remove any remaining memberships in workspaces owned by others.
    const { error: memberErr } = await admin
      .from("workspace_members")
      .delete()
      .eq("user_id", userId);

    if (memberErr) {
      return Response.json(
        { error: `Failed to remove workspace memberships: ${memberErr.message}` },
        { status: 500 },
      );
    }

    // 3. Permanently delete the Auth user (cascades auth.sessions & revokes
    // refresh tokens).
    const { error: deleteUserErr } = await admin.auth.admin.deleteUser(userId);
    if (deleteUserErr) {
      return Response.json(
        { error: `Failed to delete auth account: ${deleteUserErr.message}` },
        { status: 500 },
      );
    }

    return Response.json({ deleted: true });
  }),
};
