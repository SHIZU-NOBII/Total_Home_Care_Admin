import 'package:go_router/go_router.dart';
import '../admin/screens/login_screen.dart';
import '../admin/screens/dashboard_screen.dart';
import '../admin/screens/categories_screen.dart';
import '../admin/screens/services_screen.dart';
import '../admin/screens/orders_screen.dart';
import '../admin/screens/users_screen.dart';
import '../admin/screens/forbidden_screen.dart';
import '../admin/screens/not_found_screen.dart';
import '../admin/screens/splash_screen.dart';
import '../admin/screens/signup_screen.dart';



final appRouter = GoRouter(
  initialLocation: '/splash',
  routes: [
    GoRoute(path: '/splash', builder: (_, __) => const SplashScreen()),
    GoRoute(path: '/login', builder: (_, __) => const LoginScreen()),
    GoRoute(path: '/signup', builder: (_, __) => const SignupScreen()),
    GoRoute(path: '/admin/dashboard', builder: (_, __) => const DashboardScreen()),
    GoRoute(path: '/admin/categories', builder: (_, __) => const AdminCategoriesScreen()),
    GoRoute(path: '/admin/services', builder: (_, __) => const AdminServicesScreen()),
    GoRoute(path: '/admin/orders', builder: (_, __) =>  AdminOrdersScreen()),
    GoRoute(path: '/admin/users', builder: (_, __) =>  AdminUsersScreen()),
    GoRoute(path: '/forbidden', builder: (_, __) => const ForbiddenScreen()),
  ],
  errorBuilder: (_, __) => const NotFoundScreen(),
);
