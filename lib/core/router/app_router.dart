import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../features/notices/presentation/notices_screen.dart';

part 'app_router.g.dart';

abstract final class AppRoutes {
  static const notices = '/';
}

/// The app has one screen. Opening a notice expands it in place, so there is
/// no detail route. go_router is still used so deep links and new screens can
/// be added later without changing `app.dart`.
@Riverpod(keepAlive: true)
GoRouter appRouter(Ref ref) {
  return GoRouter(
    initialLocation: AppRoutes.notices,
    routes: [
      GoRoute(
        path: AppRoutes.notices,
        builder: (context, state) => const NoticesScreen(),
      ),
    ],
  );
}
