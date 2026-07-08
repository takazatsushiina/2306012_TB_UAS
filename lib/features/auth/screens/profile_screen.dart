import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/routing/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/theme_provider.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../widgets/profile_form.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profil Saya')),
      body: Consumer<AuthProvider>(
        builder: (context, auth, _) {
          final user = auth.user;
          if (user == null) {
            return const Center(child: Text('Tidak ada data profil'));
          }
          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                // Avatar
                CircleAvatar(
                  radius: 48,
                  backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                  child: Text(
                    user.fullName.isNotEmpty ? user.fullName[0].toUpperCase() : '?',
                    style: const TextStyle(fontSize: 36, fontWeight: FontWeight.bold, color: AppColors.primary),
                  ),
                ),
                const SizedBox(height: 12),
                Text(user.fullName, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                Text(user.email, style: TextStyle(color: Theme.of(context).brightness == Brightness.dark ? AppColors.textSecondaryDark : AppColors.textSecondary)),
                if (user.isAdmin) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
                    child: const Text('Admin', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600, fontSize: 12)),
                  ),
                ],
                const SizedBox(height: 32),
                // Edit form
                const ProfileForm(),
                const SizedBox(height: 24),
                const Divider(),
                const SizedBox(height: 16),
                // Dark mode toggle
                Consumer<ThemeProvider>(
                  builder: (_, theme, __) => SwitchListTile(
                    title: const Text('Mode Gelap'),
                    subtitle: const Text('Aktifkan tampilan gelap'),
                    secondary: Icon(theme.isDarkMode ? Icons.dark_mode : Icons.light_mode),
                    value: theme.isDarkMode,
                    onChanged: (_) => theme.toggleTheme(),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                const SizedBox(height: 8),
                // Admin dashboard
                if (user.isAdmin)
                  ListTile(
                    leading: const Icon(Icons.dashboard_rounded, color: AppColors.primary),
                    title: const Text('Admin Dashboard'),
                    trailing: const Icon(Icons.chevron_right),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    onTap: () => Navigator.of(context).pushNamed(AppRouter.adminDashboard),
                  ),
                // Wishlist
                ListTile(
                  leading: const Icon(Icons.favorite_rounded, color: AppColors.error),
                  title: const Text('Wishlist'),
                  trailing: const Icon(Icons.chevron_right),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  onTap: () => Navigator.of(context).pushNamed(AppRouter.wishlist),
                ),
                const SizedBox(height: 16),
                // Logout
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      final confirm = await ConfirmDialog.show(context, title: 'Logout', message: 'Yakin ingin keluar?', confirmText: 'Logout', confirmColor: AppColors.error);
                      if (confirm == true && context.mounted) {
                        await context.read<AuthProvider>().logout();
                        if (context.mounted) {
                          Navigator.of(context).pushNamedAndRemoveUntil(AppRouter.login, (_) => false);
                        }
                      }
                    },
                    icon: const Icon(Icons.logout_rounded, color: AppColors.error),
                    label: const Text('Logout', style: TextStyle(color: AppColors.error)),
                    style: OutlinedButton.styleFrom(side: const BorderSide(color: AppColors.error)),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
