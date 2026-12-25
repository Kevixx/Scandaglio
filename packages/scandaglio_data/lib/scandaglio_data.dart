/// Drift SQLite persistence and Supabase local-first sync layer for Scandaglio.
library;

export 'src/ai/ai_endpoint_config.dart';
export 'src/ai/ai_gateway_exception.dart';
export 'src/ai/ai_provider_preset.dart';
export 'src/ai/openai_compatible_recipe_gateway.dart';
export 'src/daos/sync_dao.dart';
export 'src/database/scandaglio_database.dart';
export 'src/ids/uuid_v7_generator.dart';
export 'src/mappers/ingredient_mapper.dart';
export 'src/mappers/purchase_mapper.dart';
export 'src/mappers/recipe_mapper.dart';
export 'src/mappers/workspace_mapper.dart';
export 'src/repositories/drift_ingredient_repository.dart';
export 'src/repositories/drift_purchase_repository.dart';
export 'src/repositories/drift_recipe_repository.dart';
export 'src/repositories/drift_workspace_repository.dart';
export 'src/sync/cloud_auth_gateway.dart';
export 'src/sync/remote_sync_gateway.dart';
export 'src/sync/supabase_sync_client.dart';
export 'src/sync/sync_config.dart';
export 'src/sync/sync_engine.dart';
export 'src/sync/sync_models.dart';
export 'src/updates/github_release_feed_reader.dart';
export 'src/updates/release_feed_exception.dart';
