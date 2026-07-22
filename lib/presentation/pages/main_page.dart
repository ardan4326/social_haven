import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:social_haven/presentation/pages/home_page.dart';
import 'package:social_haven/presentation/pages/friends_page.dart';
import 'package:social_haven/presentation/pages/events_page.dart';
import 'package:social_haven/presentation/pages/chat_list_page.dart';
import 'package:social_haven/presentation/pages/profile_page.dart';
import 'package:social_haven/presentation/providers/chat_provider.dart';

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => MainPageState();
}

class MainPageState extends State<MainPage> {
  int _currentIndex = 0;

  final List<Widget> _pages = const [
    HomePage(),
    FriendsPage(),
    EventsPage(),
    ChatListPage(),
    ProfilePage(),
  ];

  void switchToTab(int index) {
    if (index >= 0 && index < _pages.length) {
      setState(() => _currentIndex = index);
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final chatProvider = context.read<ChatProvider>();
      chatProvider.loadChatList();
      chatProvider.subscribeChatList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: IndexedStack(index: _currentIndex, children: _pages),
      bottomNavigationBar: Consumer<ChatProvider>(
        builder: (context, chatProvider, _) {
          final unread = chatProvider.totalUnreadCount;
          return NavigationBar(
            selectedIndex: _currentIndex,
            onDestinationSelected: (index) {
              setState(() => _currentIndex = index);
            },
            backgroundColor: Theme.of(context).colorScheme.surface,
            elevation: 0,
            shadowColor: Colors.black.withValues(alpha: 0.06),
            surfaceTintColor: Colors.transparent,
            indicatorColor: Theme.of(context).colorScheme.primaryContainer,
            height: 64,
            labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
            destinations: [
              NavigationDestination(
                icon: const Icon(Icons.home_outlined, size: 24),
                selectedIcon: Icon(Icons.home_rounded, size: 24, color: Theme.of(context).colorScheme.primary),
                label: 'Beranda',
              ),
              NavigationDestination(
                icon: const Icon(Icons.people_outline, size: 24),
                selectedIcon: Icon(Icons.people_rounded, size: 24, color: Theme.of(context).colorScheme.primary),
                label: 'Teman',
              ),
              NavigationDestination(
                icon: const Icon(Icons.event_outlined, size: 24),
                selectedIcon: Icon(Icons.event_rounded, size: 24, color: Theme.of(context).colorScheme.primary),
                label: 'Event',
              ),
              NavigationDestination(
                icon: Badge(
                  isLabelVisible: unread > 0,
                  label: Text(unread > 99 ? '99+' : '$unread'),
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  child: const Icon(Icons.chat_outlined, size: 24),
                ),
                selectedIcon: Badge(
                  isLabelVisible: unread > 0,
                  label: Text(unread > 99 ? '99+' : '$unread'),
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  child: Icon(Icons.chat_rounded, size: 24, color: Theme.of(context).colorScheme.primary),
                ),
                label: 'Chat',
              ),
              NavigationDestination(
                icon: const Icon(Icons.person_outline, size: 24),
                selectedIcon: Icon(Icons.person_rounded, size: 24, color: Theme.of(context).colorScheme.primary),
                label: 'Profil',
              ),
            ],
          );
        },
      ),
    );
  }
}
