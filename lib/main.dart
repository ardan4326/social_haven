import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'package:social_haven/core/themes/app_theme.dart';

import 'package:social_haven/presentation/providers/auth_provider.dart';
import 'package:social_haven/presentation/providers/home_provider.dart';
import 'package:social_haven/presentation/providers/event_provider.dart';
import 'package:social_haven/presentation/providers/friend_provider.dart';
import 'package:social_haven/presentation/providers/chat_provider.dart';
import 'package:social_haven/presentation/providers/profile_provider.dart';
import 'package:social_haven/presentation/providers/place_provider.dart';
import 'package:social_haven/presentation/providers/partner_provider.dart';
import 'package:social_haven/presentation/providers/chat_bot_provider.dart';
import 'package:social_haven/presentation/providers/notification_provider.dart';
import 'package:social_haven/presentation/providers/theme_provider.dart';
import 'package:social_haven/presentation/providers/block_provider.dart';
import 'package:social_haven/presentation/providers/group_chat_provider.dart';
import 'package:social_haven/presentation/pages/auth/splash_page.dart';
import 'package:social_haven/presentation/pages/auth/login_page.dart';
import 'package:social_haven/presentation/pages/auth/register_page.dart';
import 'package:social_haven/presentation/pages/auth/forgot_password_page.dart';
import 'package:social_haven/presentation/pages/auth/reset_password_page.dart';
import 'package:social_haven/presentation/pages/main_page.dart';
import 'package:social_haven/presentation/pages/event_detail_page.dart';
import 'package:social_haven/presentation/pages/event_create_page.dart';
import 'package:social_haven/presentation/pages/user_profile_page.dart';
import 'package:social_haven/presentation/pages/edit_profile_page.dart';
import 'package:social_haven/data/models/user_model.dart';
import 'package:social_haven/presentation/pages/chat_detail_page.dart';
import 'package:social_haven/presentation/pages/place_create_page.dart';
import 'package:social_haven/presentation/pages/place_detail_page.dart';
import 'package:social_haven/presentation/pages/places_page.dart';
import 'package:social_haven/presentation/pages/friends_page.dart';
import 'package:social_haven/presentation/pages/partners_page.dart';
import 'package:social_haven/presentation/pages/partner_create_page.dart';
import 'package:social_haven/presentation/pages/user_search_page.dart';
import 'package:social_haven/presentation/pages/chat_bot_page.dart';
import 'package:social_haven/presentation/pages/notifications_page.dart';
import 'package:social_haven/presentation/pages/settings_page.dart';
import 'package:social_haven/presentation/pages/onboarding_page.dart';
import 'package:social_haven/presentation/pages/group_chat_list_page.dart';
import 'package:social_haven/presentation/pages/group_chat_detail_page.dart';
import 'package:social_haven/data/models/group_chat_model.dart';
import 'package:social_haven/presentation/pages/sport/futsal_page.dart';
import 'package:social_haven/presentation/pages/sport/badminton_page.dart';
import 'package:social_haven/presentation/pages/sport/jogging_page.dart';
import 'package:social_haven/presentation/pages/event_edit_page.dart';
import 'package:social_haven/presentation/pages/events_page.dart';
import 'package:social_haven/presentation/pages/community_page.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'firebase_options.dart';
import 'package:social_haven/core/navigation.dart';
import 'package:social_haven/core/services/push_notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Register background message handler
  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

  // Initialize push notification service (FCM + local notifications)
  try {
    await PushNotificationService().initialize();
  } catch (_) {
    // Notifications are optional — don't crash app if they fail
  }

  await initializeDateFormatting('id', null);

  runApp(const CariSobatApp());
}

class CariSobatApp extends StatefulWidget {
  const CariSobatApp({super.key});

  @override
  State<CariSobatApp> createState() => _CariSobatAppState();
}

class _CariSobatAppState extends State<CariSobatApp> {
  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => HomeProvider()),
        ChangeNotifierProvider(create: (_) => EventProvider()),
        ChangeNotifierProvider(create: (_) => FriendProvider()),
        ChangeNotifierProvider(create: (_) => ChatProvider()),
        ChangeNotifierProvider(create: (_) => ProfileProvider()),
        ChangeNotifierProvider(create: (_) => PlaceProvider()),
        ChangeNotifierProvider(create: (_) => PartnerProvider()),
        ChangeNotifierProvider(create: (_) => ChatBotProvider()),
        ChangeNotifierProvider(create: (_) => NotificationProvider()),
        ChangeNotifierProvider(
          create: (_) => ThemeProvider()..loadThemeMode(),
        ),
        ChangeNotifierProvider(create: (_) => BlockProvider()),
        ChangeNotifierProvider(create: (_) => GroupChatProvider()),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, _) {
          return MaterialApp(
            navigatorKey: navigatorKey,
            title: 'Cari Sobat',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeProvider.themeMode,
            initialRoute: '/splash',
            onGenerateRoute: (settings) {
              switch (settings.name) {
                case '/splash':
                  return MaterialPageRoute(builder: (_) => const SplashPage());
                case '/onboarding':
                  return MaterialPageRoute(builder: (_) => const OnboardingPage());
                case '/login':
                  return MaterialPageRoute(builder: (_) => const LoginPage());
                case '/register':
                  return MaterialPageRoute(builder: (_) => const RegisterPage());
                case '/forgot-password':
                  return MaterialPageRoute(
                    builder: (_) => const ForgotPasswordPage(),
                  );
                case '/reset-password':
                  return MaterialPageRoute(
                    builder: (_) => ResetPasswordPage(
                      email: settings.arguments as String? ?? '',
                    ),
                  );
                case '/settings':
                  return MaterialPageRoute(
                    builder: (_) => const SettingsPage(),
                  );
                case '/main':
                  return MaterialPageRoute(builder: (_) => const MainPage());
                case '/friends':
                  return MaterialPageRoute(
                    builder: (_) => FriendsPage(
                      showChat: settings.arguments as bool? ?? true,
                      showBackButton: true,
                    ),
                  );
                case '/partners':
                  return MaterialPageRoute(builder: (_) => const PartnersPage());
                case '/event-detail':
                  return MaterialPageRoute(
                    builder: (_) =>
                        EventDetailPage(eventId: settings.arguments as int),
                  );
                case '/event-create':
                  return MaterialPageRoute(
                    builder: (_) => const EventCreatePage(),
                  );
                case '/event-edit':
                  final args = settings.arguments as Map<String, dynamic>?;
                  final eventId = args?['event_id'] as int?;
                  final initialData =
                      args?['initial_data'] as Map<String, dynamic>?;
                  if (eventId != null && initialData != null) {
                    return MaterialPageRoute(
                      builder: (_) => EventEditPage(
                        eventId: eventId,
                        initialData: initialData,
                      ),
                    );
                  }
                  return MaterialPageRoute(
                    builder: (_) => const SplashPage(),
                  );
                case '/chat':
                  final args = settings.arguments;
                  if (args is UserModel) {
                    return MaterialPageRoute(
                      builder: (_) => ChatDetailPage(otherUser: args),
                    );
                  }
                  if (args is int) {
                    return MaterialPageRoute(
                      builder: (_) => UserProfilePage(userId: args),
                    );
                  }
                  return MaterialPageRoute(
                    builder: (_) => const SplashPage(),
                  );
                case '/user-profile':
                  return MaterialPageRoute(
                    builder: (_) =>
                        UserProfilePage(userId: settings.arguments as int),
                  );
                case '/edit-profile':
                  return MaterialPageRoute(
                    builder: (_) => const EditProfilePage(),
                  );
                case '/chat-detail':
                  final args = settings.arguments as Map<String, dynamic>?;
                  final chatIdValue = args?['chatId'];
                  final otherUser = args?['otherUser'] as UserModel?;
                  final chatId = chatIdValue is String
                      ? chatIdValue
                      : chatIdValue?.toString();

                  if (chatId != null && chatId.isNotEmpty && otherUser != null) {
                    return MaterialPageRoute(
                      builder: (_) =>
                          ChatDetailPage(chatId: chatId, otherUser: otherUser),
                    );
                  }

                  return MaterialPageRoute(
                    builder: (_) => const SplashPage(),
                  );
                case '/place-detail':
                  return MaterialPageRoute(
                    builder: (_) =>
                        PlaceDetailPage(placeId: settings.arguments as int),
                  );
                case '/places':
                  return MaterialPageRoute(builder: (_) => const PlacesPage());
                case '/place-create':
                  return MaterialPageRoute(
                    builder: (_) => const PlaceCreatePage(),
                  );
                case '/partner-create':
                  return MaterialPageRoute(
                    builder: (_) => const PartnerCreatePage(),
                  );
                case '/user-search':
                  return MaterialPageRoute(
                    builder: (_) => const UserSearchPage(),
                  );
                case '/chat-bot':
                  return MaterialPageRoute(builder: (_) => const ChatBotPage());
                case '/events-filtered':
                  return MaterialPageRoute(
                    builder: (_) => EventsPage(
                      initialSport: settings.arguments as String?,
                      showBackButton: true,
                    ),
                  );
                case '/notifications':
                  return MaterialPageRoute(
                    builder: (_) => const NotificationsPage(),
                  );
                case '/group-chats':
                  return MaterialPageRoute(
                    builder: (_) => const GroupChatListPage(),
                  );
                case '/group-chat-detail':
                  final args = settings.arguments as GroupChatModel?;
                  if (args != null) {
                    return MaterialPageRoute(
                      builder: (_) => GroupChatDetailPage(group: args),
                    );
                  }
                  return MaterialPageRoute(builder: (_) => const SplashPage());
                case '/sport/futsal':
                  return MaterialPageRoute(
                    builder: (_) => const FutsalPage(),
                  );
                case '/sport/badminton':
                  return MaterialPageRoute(
                    builder: (_) => const BadmintonPage(),
                  );
                case '/sport/jogging':
                  return MaterialPageRoute(
                    builder: (_) => const JoggingPage(),
                  );
                case '/community':
                  return MaterialPageRoute(
                    builder: (_) => const CommunityPage(),
                  );
                default:
                  return MaterialPageRoute(builder: (_) => const SplashPage());
              }
            },
          );
        },
      ),
    );
  }
}
