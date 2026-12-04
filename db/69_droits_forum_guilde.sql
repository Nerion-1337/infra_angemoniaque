SET search_path TO game_schema;
-- 2026-12-04 : droits du forum de guilde dissociés : créer des catégories (create_categories), créer des sujets (create_topics),
-- régler qui voit / écrit à la création (set_rights). Les rangs existants qui pouvaient « créer catégories et sujets » gardent
-- tout. Idempotente (ne touche pas un rang qui a déjà ces clés).
UPDATE guild_ranks SET permissions = permissions
  || jsonb_build_object('create_categories', COALESCE((permissions->>'create_topics')::boolean, false))
  || jsonb_build_object('set_rights', COALESCE((permissions->>'create_topics')::boolean, false))
WHERE NOT (permissions ? 'create_categories');
