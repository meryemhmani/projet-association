import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:radioweb/services/NotificationService.dart';
import 'package:radioweb/services/RadioService.dart';
import 'package:salomon_bottom_bar/salomon_bottom_bar.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

import '../pages/Cours/Cours.dart';
import '../pages/Culture/Culture.dart';
import '../pages/Podcast/podcastCategory.dart';
import '../pages/Radio/Radio.dart';
import '../pages/Youtube/home_screen.dart';
import '../services/LessonService.dart';
import 'Profile.dart';
import 'Recherche.dart'; // ✅ importe bien ta page de recherche

class MenuPage extends StatefulWidget {
  const MenuPage({super.key});

  @override
  State<MenuPage> createState() => _MenuBottomBarPageState();
}

class _MenuBottomBarPageState extends State<MenuPage> {
  int _selectedIndex = 0;
  bool _showProfile = false;
  bool _showNotifications = false;
  final stt.SpeechToText _speech = stt.SpeechToText();
  String _searchText = '';
  int _countUnread = 0;
  late NotificationService _notificationService;
  final SubscriptionService subscriptionService = SubscriptionService(FlutterSecureStorage());
  final List<GlobalKey<NavigatorState>> _navigatorKeys = List.generate(
    5,
        (index) => GlobalKey<NavigatorState>(),
  );

  final List<Widget> _pages = [
    const RadioCarouselPage(key: PageStorageKey('radio')),
    const HomeScreen(key: PageStorageKey('youtube')),
    const PodcastCategoryPage(key: PageStorageKey('podcast')),
    CulturePage(key: PageStorageKey('culture')),
    SubscriptionListPage(key: const PageStorageKey('cours')),
  ];

  @override
  void initState() {
    super.initState();
    _notificationService = NotificationService(const FlutterSecureStorage());
    _loadUnreadCount();
  }

  Future<void> _loadUnreadCount() async {
    try {
      final notifications = await _notificationService.searchNotifications();
      setState(() {
        _countUnread = notifications.where((n) => n['read'] == false).length;
      });
    } catch (_) {}
  }

  void _selectTab(int index) {
    setState(() {
      _showProfile = false;
      _showNotifications = false;
      _selectedIndex = index;
    });
  }

  void _toggleNotifications() {
    setState(() {
      _showNotifications = !_showNotifications;
      _showProfile = false;
      if (_showNotifications) _countUnread = 0;
    });
  }

  void _toggleProfile() {
    setState(() {
      _showProfile = !_showProfile;
      _showNotifications = false;
    });
  }

  void _closeOverlays() {
    setState(() {
      _showProfile = false;
      _showNotifications = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = [
      const Color(0xFF6A86B3),
      const Color(0xFFB0C4DE),
      const Color(0xFF98A6D3),
      const Color(0xFF8BA6C9),
      const Color(0xFF6A86B3),
    ];

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFFE8F1F2),
        title: Row(
          children: [
            Image.asset('images/logo.png', height: 40),
            const SizedBox(width: 10),
            // 🔎 Barre de recherche cliquable
            Expanded(
              child: InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const SearchScreen()),
                  );
                },
                child: Container(
                  height: 40,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.search, color: Colors.grey),
                      const SizedBox(width: 8),
                      Text(
                        _searchText.isEmpty ? 'Rechercher...' : _searchText,
                        style: const TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            // 🔔 Notifications
            IconButton(
              icon: Stack(
                clipBehavior: Clip.none,
                children: [
                  const Icon(Icons.notifications, color: Colors.grey, size: 30),
                  if (_countUnread > 0)
                    Positioned(
                      right: -2,
                      top: -2,
                      child: Container(
                        padding: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        constraints: const BoxConstraints(
                          minWidth: 16,
                          minHeight: 16,
                        ),
                        child: Text(
                          '$_countUnread',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                ],
              ),
              onPressed: _toggleNotifications,
            ),
            const SizedBox(width: 10),
            // 👤 Profil
            GestureDetector(
              onTap: _toggleProfile,
              child: const CircleAvatar(
                radius: 18,
                backgroundImage: AssetImage("images/profile.jpg"),
              ),
            ),
          ],
        ),
      ),
      body: Stack(
        children: [
          // Pages principales
          IndexedStack(
            index: _selectedIndex,
            children: List.generate(_pages.length, (index) {
              return Navigator(
                key: _navigatorKeys[index],
                onGenerateRoute: (settings) =>
                    MaterialPageRoute(builder: (_) => _pages[index]),
              );
            }),
          ),

          // Fond semi-transparent quand overlay ouvert
          if (_showProfile || _showNotifications)
            GestureDetector(
              onTap: _closeOverlays,
              child: Container(
                color: Colors.black54,
                width: double.infinity,
                height: double.infinity,
              ),
            ),

          // Overlay Profil
          if (_showProfile)
            Positioned(
              top: 50,
              left: 20,
              right: 20,
              bottom: 50,
              child: Material(
                borderRadius: BorderRadius.circular(16),
                elevation: 8,
                child: const ProfilePage(),
              ),
            ),

          // Overlay Notifications
          if (_showNotifications)
            Positioned(
              top: 50,
              left: 20,
              right: 20,
              bottom: 50,
              child: Material(
                borderRadius: BorderRadius.circular(16),
                elevation: 8,
              ),
            ),
        ],
      ),
      bottomNavigationBar: SalomonBottomBar(
        currentIndex: _selectedIndex,
        selectedItemColor: colors[_selectedIndex % colors.length],
        unselectedItemColor: Colors.grey[400],
        onTap: _selectTab,
        items: [
          SalomonBottomBarItem(
            icon: const Icon(Icons.radio),
            title: const Text('Radio'),
            selectedColor: const Color(0xFF6A86B3),
          ),
          SalomonBottomBarItem(
            icon: const Icon(Icons.youtube_searched_for_outlined),
            title: const Text('Youtube'),
            selectedColor: const Color(0xFF6A86B3),
          ),
          SalomonBottomBarItem(
            icon: const Icon(Icons.podcasts),
            title: const Text('Podcast'),
            selectedColor: const Color(0xFFB0C4DE),
          ),
          SalomonBottomBarItem(
            icon: const Icon(Icons.theater_comedy),
            title: const Text('Culture'),
            selectedColor: const Color(0xFF98A6D3),
          ),
          SalomonBottomBarItem(
            icon: const Icon(Icons.menu_book),
            title: const Text('Cours'),
            selectedColor: const Color(0xFF8BA6C9),
          ),
        ],
      ),
    );
  }
}
