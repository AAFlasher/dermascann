import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../theme/app_theme.dart';
import '../../routing/app_router.dart';
import '../../providers/settings_provider.dart';
import '../../l10n/app_localizations.dart';
import '../../services/export_service.dart';
import '../../models/lesion.dart';

import 'education_page.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;

  // Profile state
  String _name = 'Ahmed Al-Rashid';
  String _email = 'ahmed@example.com';
  String? _profileImagePath;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  Future<void> _launchURL() async {
    final Uri url = Uri.parse('https://hamzamamdouh298.github.io/DermaScannAI/');
    if (!await launchUrl(url)) {
      throw Exception('Could not launch $url');
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      body: NestedScrollView(
        headerSliverBuilder: (_, __) => [_buildHeader(l10n)],
        body: Column(
          children: [
            _buildTabBar(l10n),
            Expanded(
              child: TabBarView(
                controller: _tabCtrl,
                children: [
                  _buildProfileTab(l10n),
                  _buildSettingsTab(l10n),
                  const EducationPage(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(AppLocalizations l10n) {
    return SliverAppBar(
      expandedHeight: 180,
      pinned: true,
      backgroundColor: AppColors.primary,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
        onPressed: () => Navigator.pop(context),
      ),
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: const BoxDecoration(gradient: AppColors.headerGradient),
          child: SafeArea(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(height: 20),
                CircleAvatar(
                  radius: 40,
                  backgroundColor: Colors.white.withOpacity(0.20),
                  backgroundImage: _profileImagePath != null ? FileImage(File(_profileImagePath!)) : null,
                  child: _profileImagePath == null
                      ? const Icon(Icons.person_rounded, color: Colors.white, size: 40)
                      : null,
                ),
                const SizedBox(height: 12),
                Text(
                  _name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  _email,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.8),
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTabBar(AppLocalizations l10n) {
    return Container(
      color: Theme.of(context).cardColor,
      child: TabBar(
        controller: _tabCtrl,
        labelColor: Theme.of(context).primaryColor,
        unselectedLabelColor: AppColors.textMuted,
        indicatorColor: Theme.of(context).primaryColor,
        indicatorWeight: 3,
        tabs: [
          Tab(text: l10n.translate('profile')),
          Tab(text: l10n.translate('settings')),
          Tab(text: l10n.translate('education')),
        ],
      ),
    );
  }

  Widget _buildProfileTab(AppLocalizations l10n) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        _section(
          title: l10n.translate('personal_info'),
          icon: Icons.badge_rounded,
          child: Column(
            children: [
              _infoRow(Icons.person_outline_rounded, 'Full Name', _name),
              const Divider(height: 24),
              _infoRow(Icons.email_outlined, 'Email Address', _email),
              const Divider(height: 24),
              _infoRow(Icons.verified_user_outlined, 'Status', 'Verified Patient'),
            ],
          ),
        ),
        const SizedBox(height: 20),
        ElevatedButton.icon(
          onPressed: () async {
            final result = await Navigator.pushNamed(
              context,
              AppRoutes.editProfile,
              arguments: {
                'name': _name,
                'email': _email,
                'imagePath': _profileImagePath,
              },
            );
            if (result != null && result is Map) {
              setState(() {
                _name = result['name'];
                _email = result['email'];
                _profileImagePath = result['imagePath'];
              });
            }
          },
          icon: const Icon(Icons.edit_rounded, size: 20),
          label: const Text('Edit Profile Information'),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 16),
          ),
        ),
        const SizedBox(height: 12),
        _actionTile(
          l10n.translate('change_password'),
          Icons.lock_reset_rounded,
          AppColors.secondary,
          () => Navigator.pushNamed(context, AppRoutes.editProfile, arguments: {'name': _name, 'email': _email}),
        ),
        const SizedBox(height: 12),
        _actionTile(
          l10n.translate('delete_account'),
          Icons.delete_forever_rounded,
          AppColors.danger,
          _confirmDelete,
          textColor: AppColors.danger,
        ),
      ],
    );
  }

  Widget _buildSettingsTab(AppLocalizations l10n) {
    final settings = context.watch<SettingsProvider>();

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        _section(
          title: l10n.translate('preferences'),
          icon: Icons.tune_rounded,
          child: Column(
            children: [
              _switchTile(
                l10n.translate('dark_mode'),
                Icons.dark_mode_rounded,
                settings.isDarkMode,
                (v) => settings.toggleTheme(v),
              ),
              const Divider(height: 1),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: _iconBox(Icons.language_rounded, AppColors.secondary),
                title: Text(l10n.translate('language')),
                subtitle: Text(settings.locale.languageCode == 'en' ? 'English' : 'العربية'),
                trailing: SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(value: 'en', label: Text('EN')),
                    ButtonSegment(value: 'ar', label: Text('AR')),
                  ],
                  selected: {settings.locale.languageCode},
                  onSelectionChanged: (set) => settings.setLocale(set.first),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _actionTile(
          l10n.translate('export_data'),
          Icons.picture_as_pdf_rounded,
          AppColors.accent,
          () async {
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Generating report...')));
            await ExportService.exportLesionsToPdf(LesionStore.lesions);
          },
        ),
        const SizedBox(height: 12),
        _actionTile(
          l10n.translate('logout'),
          Icons.logout_rounded,
          AppColors.danger,
          () => Navigator.pushReplacementNamed(context, AppRoutes.auth),
          textColor: AppColors.danger,
        ),
      ],
    );
  }

  void _confirmDelete() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete Account?'),
        content: const Text('All your scan history will be permanently removed.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () => Navigator.pushReplacementNamed(context, AppRoutes.auth),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.danger),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  Widget _section({required String title, required IconData icon, required Widget child}) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: AppColors.primary, size: 20),
                const SizedBox(width: 8),
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              ],
            ),
            const SizedBox(height: 16),
            child,
          ],
        ),
      ),
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, color: AppColors.textSecondary, size: 20),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: AppTextStyles.caption.copyWith(color: AppColors.textMuted)),
            Text(value, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
          ],
        ),
      ],
    );
  }

  Widget _iconBox(IconData icon, Color color) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, color: color, size: 22),
    );
  }

  Widget _actionTile(String label, IconData icon, Color color, VoidCallback onTap, {Color? textColor}) {
    return ListTile(
      onTap: onTap,
      tileColor: Theme.of(context).cardColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: Theme.of(context).dividerColor)),
      leading: _iconBox(icon, color),
      title: Text(label, style: TextStyle(fontWeight: FontWeight.w600, color: textColor)),
      trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
    );
  }

  Widget _switchTile(String label, IconData icon, bool value, ValueChanged<bool> onChanged) {
    return SwitchListTile(
      contentPadding: EdgeInsets.zero,
      secondary: _iconBox(icon, AppColors.primary),
      title: Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
      value: value,
      onChanged: onChanged,
      activeColor: AppColors.primary,
    );
  }
}

