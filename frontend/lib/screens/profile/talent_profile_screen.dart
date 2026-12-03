import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../../providers/theme_provider.dart';
import '../../utils/app_colors.dart';
import '../../widgets/ui_kit.dart';
import '../applications/application_tracker_screen.dart';
import '../chat/chat_screen.dart';
import 'edit_talent_profile_screen.dart';

class TalentProfileScreen extends StatelessWidget {
  const TalentProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.of(context).padding.top;
    return Scaffold(
      body: Consumer<AuthProvider>(
        builder: (context, authProvider, child) {
          final user = authProvider.user!;
          void push(Widget w) => Navigator.of(context)
              .push(MaterialPageRoute(builder: (_) => w));

          return SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.only(bottom: 120),
            child: Column(
              children: [
                // Header
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.fromLTRB(20, top + 14, 20, 28),
                  decoration: const BoxDecoration(
                    gradient: AppColors.brandGradient,
                    borderRadius:
                        BorderRadius.vertical(bottom: Radius.circular(32)),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          const Expanded(
                            child: Text('Profil',
                                style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 20,
                                    fontWeight: FontWeight.w800)),
                          ),
                          Material(
                            color: Colors.white.withOpacity(.14),
                            borderRadius: BorderRadius.circular(14),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(14),
                              onTap: () => push(const EditTalentProfileScreen()),
                              child: const SizedBox(
                                width: 44,
                                height: 44,
                                child: Icon(Icons.edit_outlined,
                                    color: Colors.white, size: 20),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                              color: Colors.white.withOpacity(.5), width: 2),
                        ),
                        child: CircleAvatar(
                          radius: 44,
                          backgroundColor: Colors.white,
                          child: user.profilePicture != null
                              ? ClipOval(
                                  child: Image.network(
                                    user.profilePicture!,
                                    width: 88,
                                    height: 88,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) => _initial(user.fullName),
                                  ),
                                )
                              : _initial(user.fullName),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(user.fullName,
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -.3)),
                      const SizedBox(height: 4),
                      Text(user.email,
                          style: TextStyle(
                              color: Colors.white.withOpacity(.75),
                              fontSize: 13.5)),
                      if (user.location != null) ...[
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(.14),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.place_outlined,
                                  size: 14, color: Colors.white),
                              const SizedBox(width: 4),
                              Text(user.location!,
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w600)),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 22, 20, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _groupLabel(context, 'Aktivitas'),
                      SoftCard(
                        padding: EdgeInsets.zero,
                        child: Column(
                          children: [
                            _buildProfileOption(
                              icon: Icons.assignment_outlined,
                              title: 'Lamaran saya',
                              color: AppColors.primary,
                              onTap: () =>
                                  push(const ApplicationTrackerScreen()),
                            ),
                            _buildDivider(context),
                            _buildProfileOption(
                              icon: Icons.chat_bubble_outline_rounded,
                              title: 'Chat dengan perekrut',
                              color: AppColors.writerColor,
                              onTap: () => push(const ChatScreen()),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      _groupLabel(context, 'Akun'),
                      SoftCard(
                        padding: EdgeInsets.zero,
                        child: Column(
                          children: [
                            _buildProfileOption(
                              icon: Icons.person_outline_rounded,
                              title: 'Edit profil',
                              color: AppColors.secondary,
                              onTap: () =>
                                  push(const EditTalentProfileScreen()),
                            ),
                            _buildDivider(context),
                            _buildProfileOption(
                              icon: Icons.tune_rounded,
                              title: 'Pengaturan',
                              color: AppColors.textLight,
                              onTap: () => _showSettingsDialog(context),
                            ),
                            _buildDivider(context),
                            _buildProfileOption(
                              icon: Icons.help_outline_rounded,
                              title: 'Bantuan',
                              color: AppColors.financeColor,
                              onTap: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                      content: Text(
                                          'Fitur bantuan akan segera hadir!')),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      SoftCard(
                        padding: EdgeInsets.zero,
                        child: _buildProfileOption(
                          icon: Icons.logout_rounded,
                          title: 'Keluar',
                          color: AppColors.error,
                          textColor: AppColors.error,
                          onTap: () => _showLogoutDialog(context, authProvider),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _initial(String name) => Text(
        name.isNotEmpty ? name[0].toUpperCase() : '?',
        style: const TextStyle(
            fontSize: 34,
            fontWeight: FontWeight.w800,
            color: AppColors.primary),
      );

  Widget _groupLabel(BuildContext context, String t) => Padding(
        padding: const EdgeInsets.only(left: 4, bottom: 8),
        child: Text(t.toUpperCase(),
            style: const TextStyle(
                fontSize: 11.5,
                letterSpacing: 1.1,
                fontWeight: FontWeight.w800,
                color: AppColors.textMuted)),
      );

  Widget _buildProfileOption({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    required Color color,
    Color? textColor,
  }) {
    return Builder(
      builder: (context) => InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: color.withOpacity(.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: textColor ?? AppColors.getTextPrimaryColor(context),
                  ),
                ),
              ),
              const Icon(Icons.chevron_right_rounded,
                  color: AppColors.textMuted, size: 22),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDivider(BuildContext context) {
    return Container(
      height: 1,
      margin: const EdgeInsets.only(left: 68, right: 16),
      color: AppColors.getBorderColor(context),
    );
  }

  void _showSettingsDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => Consumer<ThemeProvider>(
        builder: (context, themeProvider, child) {
          return AlertDialog(
            title: const Text('Pengaturan'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: const Icon(Icons.dark_mode),
                  title: const Text('Mode Gelap'),
                  trailing: Switch(
                    value: themeProvider.isDarkMode,
                    onChanged: (value) async {
                      await themeProvider.toggleTheme();
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              themeProvider.isDarkMode 
                                  ? 'Mode gelap diaktifkan' 
                                  : 'Mode terang diaktifkan'
                            ),
                          ),
                        );
                      }
                    },
                  ),
                ),
            ListTile(
              leading: const Icon(Icons.notifications),
              title: const Text('Notifikasi'),
              trailing: Switch(
                value: true,
                onChanged: (value) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Pengaturan notifikasi akan segera hadir!'),
                    ),
                  );
                  Navigator.pop(context);
                },
              ),
            ),
          ],
        ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Tutup'),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showLogoutDialog(BuildContext context, AuthProvider authProvider) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Konfirmasi'),
          content: const Text('Apakah Anda yakin ingin keluar?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Batal'),
            ),
            TextButton(
              onPressed: () async {
                Navigator.of(context).pop();
                await authProvider.logout();
                if (context.mounted) {
                  Navigator.of(context).pushNamedAndRemoveUntil(
                    '/login',
                    (route) => false,
                  );
                }
              },
              child: const Text(
                'Keluar',
                style: TextStyle(color: AppColors.error),
              ),
            ),
          ],
        );
      },
    );
  }
}
