import 'package:go_router/go_router.dart';
import 'package:gestcrm/presentation/screens/home/home_screen.dart';
import 'package:gestcrm/presentation/screens/gestantes_list/gestantes_list_screen.dart';
import 'package:gestcrm/presentation/screens/gestante_form/gestante_form_screen.dart';
import 'package:gestcrm/presentation/screens/settings/settings_screen.dart';
import 'package:gestcrm/presentation/screens/splash/splash_screen.dart';

final appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const SplashScreen(),
    ),
    GoRoute(
      path: '/home',
      builder: (context, state) => const HomeScreen(),
    ),
    GoRoute(
      path: '/gestantes',
      builder: (context, state) => const GestantesListScreen(),
    ),
    GoRoute(
      path: '/novo',
      builder: (context, state) => const GestanteFormScreen(),
    ),
    GoRoute(
      path: '/gestante/:id',
      builder: (context, state) {
        final id = state.pathParameters['id'];
        return GestanteFormScreen(id: id);
      },
    ),
    GoRoute(
      path: '/config',
      builder: (context, state) => const SettingsScreen(),
    ),
  ],
);
