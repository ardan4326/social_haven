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
import 'package:social_haven/data/models/event_model.dart';
import 'package:social_haven/presentation/pages/chat_detail_page.dart';
import 'package:social_haven/presentation/pages/place_create_page.dart';
import 'package:social_haven/presentation/pages/partner_create_page.dart';
import 'package:social_haven/presentation/pages/user_search_page.dart';
import 'package:social_haven/presentation/pages/chat_bot_page.dart';
import 'package:social_haven/presentation/pages/events_page.dart';
import 'package:social_haven/presentation/pages/place_map_page.dart';
import 'package:social_haven/presentation/pages/place_map_picker_page.dart';
import 'package:social_haven/presentation/pages/sport/sport_category_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id', null);
  runApp(const SportMateApp());
}

class SportMateApp extends StatefulWidget {
  const SportMateApp({super.key});

  @override
  State<SportMateApp> createState() => _SportMateAppState();
}

class _SportMateAppState extends State<SportMateApp> {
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
      ],
      child: MaterialApp(
        title: 'SportMate',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.light,
        initialRoute: '/splash',
        onGenerateRoute: (settings) {
          switch (settings.name) {
            case '/splash':
              return MaterialPageRoute(builder: (_) => const SplashPage());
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
            case '/main':
              return MaterialPageRoute(builder: (_) => const MainPage());
            case '/event-detail':
              return MaterialPageRoute(
                builder: (_) =>
                    EventDetailPage(eventId: settings.arguments as int),
              );
            case '/event-create':
              final initialEvent = settings.arguments as EventModel?;
              return MaterialPageRoute(
                builder: (_) => EventCreatePage(initialEvent: initialEvent),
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
              return MaterialPageRoute(builder: (_) => const SplashPage());
            case '/user-profile':
              return MaterialPageRoute(
                builder: (_) =>
                    UserProfilePage(userId: settings.arguments as int),
              );
            case '/edit-profile':
              return MaterialPageRoute(builder: (_) => const EditProfilePage());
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

              return MaterialPageRoute(builder: (_) => const SplashPage());
            case '/place-create':
              return MaterialPageRoute(builder: (_) => const PlaceCreatePage());
            case '/place-map':
              return MaterialPageRoute(builder: (_) => const PlaceMapPage());
            case '/place-map-picker':
              final args = settings.arguments as Map<String, dynamic>?;
              return MaterialPageRoute(
                builder: (_) => PlaceMapPickerPage(
                  initialLat: args?['latitude'] as double?,
                  initialLng: args?['longitude'] as double?,
                ),
              );
            case '/partner-create':
              return MaterialPageRoute(
                builder: (_) => const PartnerCreatePage(),
              );
            case '/user-search':
              return MaterialPageRoute(builder: (_) => const UserSearchPage());
            case '/chat-bot':
              return MaterialPageRoute(builder: (_) => const ChatBotPage());
            case '/events':
              return MaterialPageRoute(builder: (_) => const EventsPage());
            case '/sport-category':
              final sportName = settings.arguments as String;
              return MaterialPageRoute(
                builder: (_) => SportCategoryPage(
                  sportType: sportName,
                  title: sportName,
                ),
              );
            default:
              return MaterialPageRoute(builder: (_) => const SplashPage());
          }
        },
      ),
    );
  }
}
