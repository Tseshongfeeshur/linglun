import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:linglun/app/shell/app_shell.dart';
import 'package:linglun/features/album_detail/album_detail.dart';
import 'package:linglun/features/albums/albums.dart';
import 'package:linglun/features/artists/artists.dart';
import 'package:linglun/features/now_playing/now_playing.dart';
import 'package:linglun/features/playlists/playlists.dart';
import 'package:linglun/features/settings/settings.dart';
import 'package:linglun/features/sources/sources.dart';
import 'package:linglun/features/tracks/tracks.dart';
import 'package:material_ui/material_ui.dart';

final _rootKey = GlobalKey<NavigatorState>();

final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    navigatorKey: _rootKey,
    initialLocation: '/tracks',
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            AppShell(shell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/tracks',
                name: 'tracks',
                builder: (context, state) => const Tracks(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/albums',
                name: 'albums',
                builder: (context, state) => const Albums(),
                routes: [
                  GoRoute(
                    path: 'album-detail',
                    name: 'album-detail',
                    builder: (context, state) => AlbumDetail(
                      albumKey: state.uri.queryParameters['albumKey'] ?? '',
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/artists',
                name: 'artists',
                builder: (context, state) => const Artists(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/playlists',
                name: 'playlists',
                builder: (context, state) => const Playlists(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/sources',
                name: 'sources',
                builder: (context, state) => const Sources(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/settings',
                name: 'settings',
                builder: (context, state) => const Settings(),
              ),
            ],
          ),
        ],
      ),
      // 全屏播放页，盖住底栏
      GoRoute(
        path: '/now-playing',
        name: 'now-playing',
        parentNavigatorKey: _rootKey,
        builder: (context, state) => const NowPlaying(),
      ),
    ],
  );

  ref.onDispose(router.dispose);
  return router;
});
