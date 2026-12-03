import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../utils/app_colors.dart';
import 'applications/application_tracker_screen.dart';
import 'chat/chat_screen.dart';
import 'company/company_applications_screen.dart';
import 'company/company_chat_screen.dart';
import 'company/company_dashboard.dart';
import 'company/company_jobs_screen.dart';
import 'company/company_profile_screen.dart';
import 'profile/profile_screen.dart';
import 'talent/talent_dashboard.dart';

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        if (authProvider.user == null) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        List<Widget> screens;
        List<BottomNavigationBarItem> bottomNavItems;

        if (authProvider.user!.role == 'talent') {
          screens = [
            const TalentDashboard(),
            const ApplicationTrackerScreen(),
            const ChatScreen(), // Chat Screen
            const ProfileScreen(),
          ];
          bottomNavItems = const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.assignment_outlined),
              activeIcon: Icon(Icons.assignment),
              label: 'Lamaran',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.chat_bubble_outline),
              activeIcon: Icon(Icons.chat_bubble),
              label: 'Chats',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_outline),
              activeIcon: Icon(Icons.person),
              label: 'Profile',
            ),
          ];
        } else {
          // Company screens (5 menus)
          screens = [
            const CompanyDashboard(),
            const CompanyJobsScreen(),
            const CompanyApplicationsScreen(),
            const CompanyChatScreen(), // Chat with applicants
            const CompanyProfileScreen(),
          ];
          bottomNavItems = const [
            BottomNavigationBarItem(
              icon: Icon(Icons.dashboard_outlined),
              activeIcon: Icon(Icons.dashboard),
              label: 'Dashboard',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.work_outline),
              activeIcon: Icon(Icons.work),
              label: 'Jobs',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.people_outline),
              activeIcon: Icon(Icons.people),
              label: 'Applications',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.chat_bubble_outline),
              activeIcon: Icon(Icons.chat_bubble),
              label: 'Chat',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_outline),
              activeIcon: Icon(Icons.person),
              label: 'Profile',
            ),
          ];
        }

        final bottom = MediaQuery.of(context).padding.bottom;
        return Scaffold(
          extendBody: true,
          body: IndexedStack(
            index: _currentIndex,
            children: screens,
          ),
          // Floating pill navigation: the active tab grows into a labelled capsule
          bottomNavigationBar: Padding(
            padding: EdgeInsets.fromLTRB(16, 0, 16, bottom + 12),
            child: Container(
              height: 66,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              decoration: BoxDecoration(
                color: AppColors.ink,
                borderRadius: BorderRadius.circular(24),
                boxShadow: const [
                  BoxShadow(
                      color: Color(0x401E1B4B),
                      blurRadius: 30,
                      offset: Offset(0, 12)),
                ],
              ),
              child: Row(
                children: [
                  for (var i = 0; i < bottomNavItems.length; i++)
                    Expanded(
                      flex: i == _currentIndex ? 5 : 3,
                      child: _NavItem(
                        item: bottomNavItems[i],
                        selected: i == _currentIndex,
                        onTap: () => setState(() => _currentIndex = i),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _NavItem extends StatelessWidget {
  final BottomNavigationBarItem item;
  final bool selected;
  final VoidCallback onTap;

  const _NavItem({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Center(
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutCubic,
          height: 46,
          padding: EdgeInsets.symmetric(horizontal: selected ? 14 : 0),
          decoration: BoxDecoration(
            color: selected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              IconTheme(
                data: IconThemeData(
                  size: 22,
                  color: selected ? AppColors.ink : Colors.white.withOpacity(.6),
                ),
                child: selected ? item.activeIcon : item.icon,
              ),
              if (selected) ...[
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    item.label ?? '',
                    maxLines: 1,
                    overflow: TextOverflow.fade,
                    softWrap: false,
                    style: const TextStyle(
                      color: AppColors.ink,
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
