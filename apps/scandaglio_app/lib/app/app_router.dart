import 'package:go_router/go_router.dart';
import 'package:scandaglio_app/app/app_shell.dart';
import 'package:scandaglio_app/features/guide/presentation/guide_screen.dart';
import 'package:scandaglio_app/features/ingredients/presentation/ingredients_screen.dart';
import 'package:scandaglio_app/features/purchases/presentation/purchases_screen.dart';
import 'package:scandaglio_app/features/recipes/presentation/recipe_detail_screen.dart';
import 'package:scandaglio_app/features/recipes/presentation/recipes_screen.dart';
import 'package:scandaglio_app/features/settings/presentation/settings_screen.dart';

/// Default route shown at startup and for unrecognized deep links.
const String defaultAppRoute = '/recipes';

/// Builds the application [GoRouter] with stateful branch navigation.
GoRouter createAppRouter({String initialLocation = defaultAppRoute}) =>
    GoRouter(
      initialLocation: initialLocation,
      // Custom URL schemes (e.g. SideStore's `sidestore-<bundleId>:///`) and
      // unknown paths fall back to the recipes home screen instead of showing
      // GoRouter's unstyled "Page Not Found" error page.
      redirect: (context, state) {
        if (state.uri.scheme.isNotEmpty || state.uri.path == '/') {
          return defaultAppRoute;
        }
        return null;
      },
      onException: (context, state, router) => router.go(defaultAppRoute),
      routes: [
        GoRoute(path: '/', redirect: (context, state) => defaultAppRoute),
        StatefulShellRoute.indexedStack(
          builder: (context, state, navigationShell) =>
              AppShell(navigationShell: navigationShell),
          branches: [
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/recipes',
                  builder: (context, state) => const RecipesScreen(),
                  routes: [
                    GoRoute(
                      path: ':id',
                      builder: (context, state) => RecipeDetailScreen(
                        recipeId: state.pathParameters['id'] ?? '',
                      ),
                    ),
                  ],
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/purchases',
                  builder: (context, state) => const PurchasesScreen(),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/ingredients',
                  builder: (context, state) => const IngredientsScreen(),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/guide',
                  builder: (context, state) => const GuideScreen(),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/settings',
                  builder: (context, state) => const SettingsScreen(),
                ),
              ],
            ),
          ],
        ),
      ],
    );
