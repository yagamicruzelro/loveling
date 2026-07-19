import 'dart:ui';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:home_widget/home_widget.dart';
import 'package:loveling/theme/colors.dart';
import 'package:loveling/models/loveling_models.dart';
import 'package:loveling/screens/map_screen.dart';
import 'package:loveling/screens/chat_screen.dart';
import 'package:loveling/screens/moments_screen.dart';
import 'package:loveling/screens/profile_screen.dart';
import 'package:loveling/screens/onboarding_screen.dart';
import 'package:loveling/screens/naughty_hub_screen.dart';
import 'package:loveling/services/update_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const LovelingApp());
}

class LovelingApp extends StatelessWidget {
  const LovelingApp({super.key});

  @override
  Widget build(BuildContext context) {
    final state = LovelingState();

    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        if (!state.isInitialized) {
          return const MaterialApp(
            debugShowCheckedModeBanner: false,
            home: Scaffold(
              body: Center(
                child: CircularProgressIndicator(
                  color: LovelingColors.bluePrimary,
                ),
              ),
            ),
          );
        }

        final role = state.currentRole;
        final primaryColor = LovelingColors.getPrimary(role);
        final bgColor = LovelingColors.getBackground(role);
        final textPrimaryColor = LovelingColors.getTextPrimary(role);

        return MaterialApp(
          title: 'Loveling',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            scaffoldBackgroundColor: bgColor,
            colorScheme: ColorScheme.fromSeed(
              seedColor: primaryColor,
              primary: primaryColor,
              surface: bgColor,
            ),
            useMaterial3: true,
            fontFamily: 'Inter',
            textTheme: TextTheme(
              displayLarge: TextStyle(fontFamily: 'Georgia', color: textPrimaryColor, fontWeight: FontWeight.bold),
              titleLarge: TextStyle(fontFamily: 'Georgia', color: textPrimaryColor, fontWeight: FontWeight.bold),
              bodyLarge: TextStyle(color: textPrimaryColor),
              bodyMedium: TextStyle(color: textPrimaryColor),
            ),
          ),
          onGenerateRoute: (settings) {
            return MaterialPageRoute(
              builder: (context) => state.hasSelectedRole
                  ? const MainNavigationShell()
                  : const OnboardingScreen(),
            );
          },
          home: state.hasSelectedRole
              ? const MainNavigationShell()
              : const OnboardingScreen(),
        );
      },
    );
  }
}

class MainNavigationShell extends StatefulWidget {
  const MainNavigationShell({super.key});

  @override
  State<MainNavigationShell> createState() => _MainNavigationShellState();
}

class _MainNavigationShellState extends State<MainNavigationShell> {
  final LovelingState _state = LovelingState();

  @override
  void initState() {
    super.initState();
    // Handle deep links when app starts
    HomeWidget.initiallyLaunchedFromHomeWidget().then(_handleDeepLink);
    // Listen to deep links when app is running
    HomeWidget.widgetClicked.listen(_handleDeepLink);

    // Check for updates on startup
    WidgetsBinding.instance.addPostFrameCallback((_) {
      UpdateService.checkForUpdates(context, _state.currentRole);
    });
  }

  void _handleDeepLink(Uri? uri) {
    if (uri != null && uri.scheme == 'loveling') {
      if (uri.host == 'send') {
        final action = uri.queryParameters['action'];
        _state.setselectedTabIndex(1); // Go to Chat tab
        if (action == 'camera_shortcut') {
          _state.setTriggerCameraShortcut(true);
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _state,
      builder: (context, _) {
        final role = _state.currentRole;
        final primaryColor = LovelingColors.getPrimary(role);
        final cardBgColor = LovelingColors.getCardBg(role);
        final textMutedColor = LovelingColors.getTextMuted(role);
        final borderColor = LovelingColors.getBorder(role);
        final activeNotification = _state.activeNotification;
        final activeIndex = _state.selectedTabIndex;
        final bgColor = LovelingColors.getBackground(role);

        // Build screens dynamically to support conditional naughty tab
        final List<Widget> screens = [
          const MapScreen(),
          const ChatScreen(),
          const MomentsScreen(),
          const ProfileScreen(),
          if (_state.naughtyModeEnabled) const NaughtyHubScreen(),
        ];

        // Ensure activeIndex is within bounds in case Naughty mode was disabled
        final safeIndex = activeIndex.clamp(0, screens.length - 1);
        if (safeIndex != activeIndex) {
          Future.microtask(() => _state.setselectedTabIndex(safeIndex));
        }

        return Scaffold(
          backgroundColor: bgColor,
          body: SafeArea(
            child: Stack(
              children: [
                // Screen Shell
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: screens[safeIndex],
                ),

                // Floating Premium Notification Banner
                AnimatedPositioned(
                  duration: const Duration(milliseconds: 400),
                  curve: Curves.fastOutSlowIn,
                  top: activeNotification != null ? 16 : -100,
                  left: 16,
                  right: 16,
                  child: activeNotification != null
                      ? Container(
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(color: borderColor, width: 2),
                            boxShadow: [
                              BoxShadow(
                                color: primaryColor.withOpacity(0.15),
                                blurRadius: 20,
                                offset: const Offset(0, 10),
                              )
                            ],
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: primaryColor.withOpacity(0.1),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(Icons.favorite, color: primaryColor, size: 20),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Text(
                                      'Aktivitas Baru',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 12,
                                        color: Colors.grey,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      activeNotification,
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color: Color(0xFF1E293B),
                                      ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        )
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          ),
          bottomNavigationBar: Container(
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(color: borderColor, width: 1.5),
              ),
            ),
            child: BottomNavigationBar(
              currentIndex: safeIndex,
              onTap: (index) {
                _state.setselectedTabIndex(index);
              },
              backgroundColor: cardBgColor,
              selectedItemColor: _state.naughtyModeEnabled && safeIndex == 4 ? LovelingColors.intimatePrimary : primaryColor,
              unselectedItemColor: textMutedColor.withOpacity(0.6),
              selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
              unselectedLabelStyle: const TextStyle(fontSize: 12),
              type: BottomNavigationBarType.fixed,
              elevation: 0,
              items: [
                const BottomNavigationBarItem(
                  icon: Icon(Icons.map_outlined),
                  activeIcon: Icon(Icons.map),
                  label: 'Peta',
                ),
                const BottomNavigationBarItem(
                  icon: Icon(Icons.chat_bubble_outline),
                  activeIcon: Icon(Icons.chat_bubble),
                  label: 'Obrolan',
                ),
                const BottomNavigationBarItem(
                  icon: Icon(Icons.auto_stories_outlined),
                  activeIcon: Icon(Icons.auto_stories),
                  label: 'Jurnal',
                ),
                const BottomNavigationBarItem(
                  icon: Icon(Icons.person_outline),
                  activeIcon: Icon(Icons.person),
                  label: 'Profil',
                ),
                if (_state.naughtyModeEnabled)
                  const BottomNavigationBarItem(
                    icon: Icon(Icons.whatshot_outlined),
                    activeIcon: Icon(Icons.whatshot),
                    label: 'Naughty',
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
