import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:flutter/foundation.dart';

import 'core/routes/app_route.dart';
import 'features/auth/providers/auth_provider.dart';
import 'features/rooms/providers/room_provider.dart';
import 'features/tasks/providers/task_provider.dart';
import './firebase_options.dart';
import 'features/home/providers/home_provider.dart';
import 'features/profile/providers/profile_provider.dart';
import 'features/tasks/providers/activity_provider.dart';
import 'features/profile/providers/notification_provider.dart';
import 'features/tasks/providers/manage_task_provider.dart';
import 'core/services/notification_service.dart';

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  if (message.notification != null) {
    NotificationService.showNotification(
      title: message.notification!.title ?? 'Notifikasi Baru',
      body: message.notification!.body ?? '',
    );
  }
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: ".env");
  await Supabase.initialize(
    url: dotenv.env['SUPABASE_URL']!,
    publishableKey: dotenv.env['SUPABASE_ANON_KEY']!,
  );

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );

    await NotificationService.initialize(AppRouter.navigatorKey);

    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      if (message.notification != null) {
        NotificationService.showNotification(
          title: message.notification!.title ?? 'Notifikasi Baru',
          body: message.notification!.body ?? '',
        );
      }
    });

    _setupSupabaseRealtime();
  } catch (e) {
    debugPrint("Error Firebase/Notifikasi saat inisialisasi: $e");
  }

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => RoomProvider()),
        ChangeNotifierProvider(create: (_) => TaskProvider()),
        ChangeNotifierProvider(create: (_) => HomeProvider()),
        ChangeNotifierProvider(create: (_) => ProfileProvider()),
        ChangeNotifierProvider(create: (_) => ActivityProvider()),
        ChangeNotifierProvider(create: (_) => NotificationProvider()),
        ChangeNotifierProvider(create: (_) => ManageTaskProvider()),
      ],
      child: const ParentSync(),
    ),
  );
}

void _setupSupabaseRealtime() {
  final supabase = Supabase.instance.client;

  supabase.auth.onAuthStateChange.listen((data) async {
    final AuthChangeEvent event = data.event;
    final user = data.session?.user;

    if (event == AuthChangeEvent.signedIn && user != null) {
      if (!kIsWeb) {
        try {
          String? token = await FirebaseMessaging.instance.getToken();
          if (token != null) {
            await supabase
                .from('profiles')
                .update({'fcm_token': token})
                .eq('id', user.id);
          }
        } catch (e) {
          debugPrint("Gagal mengambil/menyimpan FCM token: $e");
        }
      }

      supabase
          .from('notifications')
          .stream(primaryKey: ['id'])
          .eq('user_id', user.id)
          .listen((List<Map<String, dynamic>> payload) {
            if (payload.isNotEmpty) {
              final latestData = payload.last;
              NotificationService.showNotification(
                title: latestData['title'] ?? 'ParentSync',
                body: latestData['description'] ?? '',
              );
            }
          });
    }
  });
}

class ParentSync extends StatelessWidget {
  const ParentSync({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = context.read<AuthProvider>();
    return MaterialApp.router(
      title: 'ParentSync',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      debugShowCheckedModeBanner: false,
      routerConfig: AppRouter.router(authProvider),
    );
  }
}
