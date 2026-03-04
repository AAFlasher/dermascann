import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../theme/app_theme.dart';
import '../../routing/app_router.dart';
import '../../providers/settings_provider.dart';
import '../../l10n/app_localizations.dart';
import '../../services/export_service.dart';
import '../../models/lesion.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;

  // Profile state
  String _name = 'Ahmed Al-Rashid';
  String _email = 'ahmed@example.com';
  bool _editingProfile = false;
  late TextEditingController _nameCtrl;
  late TextEditingController _emailCtrl;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 3, vsync: this);
    _nameCtrl = TextEditingController(text: _name);
    _emailCtrl = TextEditingController(text: _email);
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isRtl = Directionality.of(context) == TextDirection.rtl;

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
                  _buildEducationTab(l10n),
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
      expandedHeight: 160,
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
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.20),
                    shape: BoxShape.circle,
                    border: Border.all(
                        color: Colors.white.withOpacity(0.60), width: 2),
                  ),
                  child: const Icon(Icons.person_rounded,
                      color: Colors.white, size: 38),
                ),
                const SizedBox(height: 10),
                Text(
                  _name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  _email,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.75),
                    fontSize: 13,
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
        labelStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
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
        if (_editingProfile) ...[
          _section(
            title: l10n.translate('edit_profile'),
            icon: Icons.edit_rounded,
            child: Column(
              children: [
                TextFormField(
                  controller: _nameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Full Name',
                    prefixIcon: Icon(Icons.person_outline_rounded),
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'Email',
                    prefixIcon: Icon(Icons.email_outlined),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => setState(() => _editingProfile = false),
                        child: const Text('Cancel'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => setState(() {
                          _name = _nameCtrl.text.trim().isEmpty
                              ? _name
                              : _nameCtrl.text.trim();
                          _email = _emailCtrl.text.trim().isEmpty
                              ? _email
                              : _emailCtrl.text.trim();
                          _editingProfile = false;
                        }),
                        child: const Text('Save'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ] else ...[
          _section(
            title: l10n.translate('personal_info'),
            icon: Icons.person_rounded,
            child: Column(
              children: [
                _infoRow(Icons.person_outline, 'Full Name', _name),
                const Divider(height: 20),
                _infoRow(Icons.email_outlined, 'Email', _email),
              ],
            ),
          ),
          const SizedBox(height: 4),
          _actionTile(
            l10n.translate('edit_profile'),
            Icons.edit_rounded,
            AppColors.accent,
            () => setState(() => _editingProfile = true),
          ),
        ],
        const SizedBox(height: 12),
        _actionTile(
          l10n.translate('change_password'),
          Icons.lock_reset_rounded,
          AppColors.secondary,
          () => _showStub('Password change coming soon!'),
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
              _switchTile(
                l10n.translate('notifications'),
                Icons.notifications_rounded,
                true,
                (v) {},
              ),
              const Divider(height: 1),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: AppColors.secondary.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(Icons.language_rounded,
                      color: AppColors.secondary, size: 18),
                ),
                title: Text(l10n.translate('language')),
                subtitle: Text(settings.locale.languageCode == 'en' ? 'English' : 'العربية',
                    style: const TextStyle(color: AppColors.textMuted)),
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
        const SizedBox(height: 12),
        _actionTile(
          l10n.translate('export_data'),
          Icons.picture_as_pdf_rounded,
          AppColors.accent,
          () async {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Generating medical report...')),
            );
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

  Widget _buildEducationTab(AppLocalizations l10n) {
    final articles = [
      _Article(
        icon: Icons.local_hospital_rounded,
        color: AppColors.danger,
        title: 'What is Melanoma?',
        description:
            'Learn the key characteristics of melanoma, the most serious type of skin cancer.',
      ),
      _Article(
        icon: Icons.wb_sunny_rounded,
        color: AppColors.warning,
        title: 'Prevention Tips',
        description:
            'Practical steps to reduce UV exposure: sunscreen, protective clothing, and regular checks.',
      ),
      _Article(
        icon: Icons.medical_services_rounded,
        color: AppColors.secondary,
        title: 'When to Visit a Doctor?',
        description:
            'Identify warning signs that require an immediate dermatologist visit.',
      ),
    ];

    return ListView(
      padding: const EdgeInsets.all(20),
      children: articles.map((a) => _articleCard(a)).toList(),
    );
  }

  Widget _articleCard(_Article article) {
    return GestureDetector(
      onTap: () => _showStub('Article detail coming soon!'),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Theme.of(context).dividerColor),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: article.color.withOpacity(0.12),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(article.icon, color: article.color, size: 24),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    article.title,
                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    article.description,
                    style: AppTextStyles.small.copyWith(height: 1.4),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted, size: 20),
          ],
        ),
      ),
    );
  }

  Widget _section({
    required String title,
    required IconData icon,
    required Widget child,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: Theme.of(context).primaryColor, size: 18),
              const SizedBox(width: 8),
              Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, color: AppColors.textMuted, size: 18),
        const SizedBox(width: 10),
        Text(label, style: AppTextStyles.caption),
        const Spacer(),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
      ],
    );
  }

  Widget _actionTile(
    String label,
    IconData icon,
    Color color,
    VoidCallback onTap, {
    Color? textColor,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Theme.of(context).dividerColor),
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 18),
            ),
            const SizedBox(width: 14),
            Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: textColor,
                fontSize: 15,
              ),
            ),
            const Spacer(),
            const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted, size: 20),
          ],
        ),
      ),
    );
  }

  Widget _switchTile(
    String label,
    IconData icon,
    bool value,
    ValueChanged<bool> onChanged,
  ) {
    return SwitchListTile(
      contentPadding: EdgeInsets.zero,
      secondary: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: Theme.of(context).primaryColor.withOpacity(0.10),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: Theme.of(context).primaryColor, size: 18),
      ),
      title: Text(label, style: const TextStyle(fontSize: 15)),
      value: value,
      onChanged: onChanged,
      activeColor: Theme.of(context).primaryColor,
    );
  }

  void _confirmDelete() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Delete Account?'),
        content: const Text(
          'This action is irreversible. All your data and scan history will be permanently deleted.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pushReplacementNamed(context, AppRoutes.auth);
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.danger),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _showStub(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }
}

class _Article {
  final IconData icon;
  final Color color;
  final String title;
  final String description;
  _Article({
    required this.icon,
    required this.color,
    required this.title,
    required this.description,
  });
}
