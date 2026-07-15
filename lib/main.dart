import 'package:flutter/material.dart';
import 'services/profile_session.dart';
import 'services/notification_service.dart';
import 'screens/startup_screen.dart';
import 'theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationService.instance.initialize();
  runApp(const UniJobsApp());
}

class UniJobsApp extends StatelessWidget {
  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();
  const UniJobsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: ProfileSession.instance,
      builder: (context, _) {
        return MaterialApp(
          navigatorKey: navigatorKey,
          title: 'UniJobs LK',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          home: const StartupScreen(),
        );
      },
    );
  }
}
