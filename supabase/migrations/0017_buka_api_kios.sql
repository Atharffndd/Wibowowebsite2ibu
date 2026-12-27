-- API Supabase melayani juga schema kios (public & graphql_public tetap).
-- Batalkan: alter role authenticator reset pgrst.db_schemas; notify pgrst, 'reload config';
alter role authenticator set pgrst.db_schemas = 'public, graphql_public, kios';
notify pgrst, 'reload config';
notify pgrst, 'reload schema';
