import 'package:material_ui/material_ui.dart';

import 'screens/auth_screen.dart';
import 'screens/student_dashboard_screen.dart';
import 'screens/warden_dashboard_screen.dart';
import 'services/hostel_safe_store.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = HostelSafeStore();
  await store.init();
  runApp(HostelSafeApp(store: store));
}

/// Root widget for the HostelSafe Mobile & Web application.
class HostelSafeApp extends StatefulWidget {
  const HostelSafeApp({super.key, this.store});

  final HostelSafeStore? store;

  @override
  State<HostelSafeApp> createState() => _HostelSafeAppState();
}

class _HostelSafeAppState extends State<HostelSafeApp> {
  late final HostelSafeStore _store = widget.store ?? HostelSafeStore();

  @override
  void dispose() {
    if (widget.store == null) {
      _store.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return HostelSafeScope(
      store: _store,
      child: MaterialApp(
        title: 'HostelSafe',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const _HomeRouter(),
      ),
    );
  }
}

class _HomeRouter extends StatelessWidget {
  const _HomeRouter();

  @override
  Widget build(BuildContext context) {
    final store = HostelSafeScope.of(context);
    final user = store.currentUser;

    if (user == null) {
      return const AuthScreen();
    }
    if (user.isWarden) {
      return const WardenDashboardScreen();
    }
    return const StudentDashboardScreen();  }
}
