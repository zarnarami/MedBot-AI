import 'package:flutter/material.dart';
import '../localization/app_localizations.dart';
import '../models/app_models.dart';
import '../navigation/app_routes.dart';
import '../theme/app_theme.dart';
import '../utils/validators.dart';
import '../widgets/common_widgets.dart';

/// 7. User Profile
class UserProfileScreen extends StatelessWidget {
  const UserProfileScreen({super.key, this.embedded = false});

  final bool embedded;

  @override
  Widget build(BuildContext context) {
    final state = StateScope.of(context);
    final loc = AppLocalizations.of(context, state.language);
    final user = state.userProfile;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: !embedded,
        title: Text(loc.tr('nav_profile')),
        actions: [
          IconButton(
            tooltip: loc.tr('app_settings'),
            onPressed: () =>
                Navigator.pushNamed(context, AppRoutes.appSettings),
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: SafeArea(
        child: ResponsiveContainer(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Row(
                      children: [
                        const CircleAvatar(
                          radius: 30,
                          backgroundColor: AppTheme.softBlueCard,
                          child: Icon(
                            Icons.person,
                            size: 34,
                            color: AppTheme.primaryBlue,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                user.fullName,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                user.email,
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: AppTheme.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Card(
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(Icons.manage_accounts_outlined),
                        title: Text(loc.tr('profile_management')),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => Navigator.pushNamed(
                          context,
                          AppRoutes.profileManagement,
                        ),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.health_and_safety_outlined),
                        title: Text(loc.tr('health_info')),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => Navigator.pushNamed(
                          context,
                          AppRoutes.healthInfoForm,
                        ),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.language_outlined),
                        title: Text(loc.tr('language_settings')),
                        subtitle: Text(state.language.nativeName),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => Navigator.pushNamed(
                          context,
                          AppRoutes.languageSettings,
                        ),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.settings_outlined),
                        title: Text(loc.tr('app_settings')),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => Navigator.pushNamed(
                          context,
                          AppRoutes.appSettings,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                OutlinedButton.icon(
                  onPressed: () => Navigator.pushNamedAndRemoveUntil(
                    context,
                    AppRoutes.welcome,
                    (route) => false,
                  ),
                  icon: const Icon(Icons.logout),
                  label: Text(loc.tr('logout')),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// 8. Health Information Form
class HealthInformationFormScreen extends StatefulWidget {
  const HealthInformationFormScreen({super.key});

  @override
  State<HealthInformationFormScreen> createState() =>
      _HealthInformationFormScreenState();
}

class _HealthInformationFormScreenState
    extends State<HealthInformationFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _ageCtrl;
  late final TextEditingController _heightCtrl;
  late final TextEditingController _weightCtrl;
  late final TextEditingController _bloodCtrl;
  late final TextEditingController _conditionsCtrl;
  late final TextEditingController _allergiesCtrl;
  late final TextEditingController _medsCtrl;
  late final TextEditingController _historyCtrl;
  late String _gender;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      final hp = StateScope.of(context).healthProfile;
      _nameCtrl = TextEditingController(text: hp.fullName);
      _ageCtrl = TextEditingController(text: hp.age.toString());
      _heightCtrl = TextEditingController(text: hp.heightCm);
      _weightCtrl = TextEditingController(text: hp.weightKg);
      _bloodCtrl = TextEditingController(text: hp.bloodGroup);
      _conditionsCtrl = TextEditingController(text: hp.existingConditions);
      _allergiesCtrl = TextEditingController(text: hp.allergies);
      _medsCtrl = TextEditingController(text: hp.currentMedications);
      _historyCtrl = TextEditingController(text: hp.previousHistory);
      _gender = hp.gender;
      _initialized = true;
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _ageCtrl.dispose();
    _heightCtrl.dispose();
    _weightCtrl.dispose();
    _bloodCtrl.dispose();
    _conditionsCtrl.dispose();
    _allergiesCtrl.dispose();
    _medsCtrl.dispose();
    _historyCtrl.dispose();
    super.dispose();
  }

  void _save() {
    if (_formKey.currentState?.validate() ?? false) {
      StateScope.of(context).updateHealthProfile(
        HealthProfile(
          fullName: _nameCtrl.text.trim(),
          age: int.tryParse(_ageCtrl.text.trim()) ?? 25,
          gender: _gender,
          heightCm: _heightCtrl.text.trim(),
          weightKg: _weightCtrl.text.trim(),
          bloodGroup: _bloodCtrl.text.trim(),
          existingConditions: _conditionsCtrl.text.trim(),
          allergies: _allergiesCtrl.text.trim(),
          currentMedications: _medsCtrl.text.trim(),
          previousHistory: _historyCtrl.text.trim(),
        ),
      );
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Health information updated (Demo).')),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = StateScope.of(context);
    final loc = AppLocalizations.of(context, state.language);

    return Scaffold(
      appBar: AppBar(title: Text(loc.tr('health_info'))),
      body: SafeArea(
        child: ResponsiveContainer(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const DemoBanner(
                    text: 'Local temporary health profile for demonstration.',
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _nameCtrl,
                    decoration: InputDecoration(labelText: loc.tr('full_name')),
                    validator: (v) =>
                        Validators.requiredField(v, label: 'Full Name'),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _ageCtrl,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(labelText: loc.tr('age')),
                          validator: Validators.age,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: _gender,
                          decoration: InputDecoration(labelText: loc.tr('gender')),
                          items: const ['Male', 'Female', 'Other']
                              .map((g) =>
                                  DropdownMenuItem(value: g, child: Text(g)))
                              .toList(),
                          onChanged: (v) {
                            if (v != null) setState(() => _gender = v);
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _heightCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Height (cm)',
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: _weightCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Weight (kg)',
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _bloodCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Blood Group (Optional)',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _conditionsCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Existing Medical Conditions',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _allergiesCtrl,
                    decoration: const InputDecoration(labelText: 'Allergies'),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _medsCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Current Medications',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _historyCtrl,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'Previous Medical History',
                    ),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: _save,
                    child: Text(loc.tr('save')),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 23. Language Settings
class LanguageSettingsScreen extends StatelessWidget {
  const LanguageSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = StateScope.of(context);
    final loc = AppLocalizations.of(context, state.language);

    return Scaffold(
      appBar: AppBar(title: Text(loc.tr('language_settings'))),
      body: SafeArea(
        child: ResponsiveContainer(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: AppLanguage.values.map((lang) {
              final selected = state.language == lang;
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Card(
                  color: selected ? AppTheme.softBlueCard : AppTheme.surfaceWhite,
                  child: ListTile(
                    title: Text(
                      lang.nativeName,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(lang.englishName),
                    trailing: selected
                        ? const Icon(Icons.check_circle, color: AppTheme.primaryBlue)
                        : const Icon(Icons.circle_outlined),
                    onTap: () {
                      state.setLanguage(lang);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            AppLocalizations(lang).tr('language_updated'),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}

/// 24. Application Settings
class ApplicationSettingsScreen extends StatelessWidget {
  const ApplicationSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = StateScope.of(context);
    final loc = AppLocalizations.of(context, state.language);

    return Scaffold(
      appBar: AppBar(title: Text(loc.tr('app_settings'))),
      body: SafeArea(
        child: ResponsiveContainer(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.person_outline),
                      title: Text(loc.tr('edit_profile')),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => Navigator.pushNamed(
                        context,
                        AppRoutes.profileManagement,
                      ),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.health_and_safety_outlined),
                      title: Text(loc.tr('health_info')),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => Navigator.pushNamed(
                        context,
                        AppRoutes.healthInfoForm,
                      ),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.language_outlined),
                      title: Text(loc.tr('language_settings')),
                      subtitle: Text(state.language.nativeName),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => Navigator.pushNamed(
                        context,
                        AppRoutes.languageSettings,
                      ),
                    ),
                    const Divider(height: 1),
                    SwitchListTile(
                      secondary: const Icon(Icons.notifications_outlined),
                      title: Text(loc.tr('notification_settings')),
                      value: state.notificationsEnabled,
                      onChanged: state.setNotificationsEnabled,
                    ),
                    const Divider(height: 1),
                    SwitchListTile(
                      secondary: const Icon(Icons.privacy_tip_outlined),
                      title: Text(loc.tr('privacy_settings')),
                      subtitle: const Text('Share summary with demo doctors'),
                      value: state.shareHealthSummary,
                      onChanged: state.setShareHealthSummary,
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.info_outline),
                      title: Text(loc.tr('about_app')),
                      subtitle: const Text('Version 1.0.0 • Phase 1 Frontend'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              OutlinedButton.icon(
                onPressed: () => Navigator.pushNamedAndRemoveUntil(
                  context,
                  AppRoutes.welcome,
                  (route) => false,
                ),
                icon: const Icon(Icons.logout),
                label: Text(loc.tr('logout')),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 25. Profile Management
class ProfileManagementScreen extends StatefulWidget {
  const ProfileManagementScreen({super.key});

  @override
  State<ProfileManagementScreen> createState() =>
      _ProfileManagementScreenState();
}

class _ProfileManagementScreenState extends State<ProfileManagementScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _mobileCtrl;
  late final TextEditingController _dobCtrl;
  late final TextEditingController _ageCtrl;
  late String _gender;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      final u = StateScope.of(context).userProfile;
      _nameCtrl = TextEditingController(text: u.fullName);
      _emailCtrl = TextEditingController(text: u.email);
      _mobileCtrl = TextEditingController(text: u.mobile);
      _dobCtrl = TextEditingController(text: u.dob);
      _ageCtrl = TextEditingController(text: u.age.toString());
      _gender = u.gender;
      _initialized = true;
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _mobileCtrl.dispose();
    _dobCtrl.dispose();
    _ageCtrl.dispose();
    super.dispose();
  }

  void _save() {
    if (_formKey.currentState?.validate() ?? false) {
      StateScope.of(context).updateUserProfile(
        UserProfile(
          fullName: _nameCtrl.text.trim(),
          email: _emailCtrl.text.trim(),
          mobile: _mobileCtrl.text.trim(),
          dob: _dobCtrl.text.trim(),
          age: int.tryParse(_ageCtrl.text.trim()) ?? 25,
          gender: _gender,
        ),
      );
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile updated (Demo).')),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = StateScope.of(context);
    final loc = AppLocalizations.of(context, state.language);

    return Scaffold(
      appBar: AppBar(title: Text(loc.tr('profile_management'))),
      body: SafeArea(
        child: ResponsiveContainer(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextFormField(
                    controller: _nameCtrl,
                    decoration: InputDecoration(labelText: loc.tr('full_name')),
                    validator: (v) =>
                        Validators.requiredField(v, label: 'Full Name'),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _emailCtrl,
                    decoration: InputDecoration(labelText: loc.tr('email')),
                    validator: Validators.email,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _mobileCtrl,
                    decoration: InputDecoration(labelText: loc.tr('mobile')),
                    validator: Validators.mobile,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: TextFormField(
                          controller: _dobCtrl,
                          decoration: InputDecoration(labelText: loc.tr('dob')),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: _ageCtrl,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(labelText: loc.tr('age')),
                          validator: Validators.age,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: _gender,
                    decoration: InputDecoration(labelText: loc.tr('gender')),
                    items: const ['Male', 'Female', 'Other']
                        .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _gender = v);
                    },
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: _save,
                    child: Text(loc.tr('save')),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
