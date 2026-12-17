import 'package:flutter/material.dart';
import '../localization/app_localizations.dart';
import '../navigation/app_routes.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import 'ai_symptom_screens.dart';
import 'doctor_appointment_screens.dart';
import 'history_records_screens.dart';
import 'profile_settings_screens.dart';

/// Main Bottom Navigation Shell (Home, AI Assistant, Doctors, History, Profile).
class MainShellScreen extends StatefulWidget {
  const MainShellScreen({super.key, this.initialIndex = 0});

  final int initialIndex;

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  late int _currentIndex = widget.initialIndex;

  @override
  Widget build(BuildContext context) {
    final state = StateScope.of(context);
    final loc = AppLocalizations.of(context, state.language);

    final pages = [
      HomeDashboardScreen(
        onSwitchTab: (idx) => setState(() => _currentIndex = idx),
      ),
      const AiHealthAssistantScreen(embedded: true),
      const DoctorSearchScreen(embedded: true),
      const MedicalHistoryScreen(embedded: true),
      const UserProfileScreen(embedded: true),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: pages,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (idx) => setState(() => _currentIndex = idx),
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.home_outlined),
            activeIcon: const Icon(Icons.home),
            label: loc.tr('nav_home'),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.smart_toy_outlined),
            activeIcon: const Icon(Icons.smart_toy),
            label: loc.tr('nav_ai'),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.medical_information_outlined),
            activeIcon: const Icon(Icons.medical_information),
            label: loc.tr('nav_doctors'),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.history_outlined),
            activeIcon: const Icon(Icons.history),
            label: loc.tr('nav_history'),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.person_outline),
            activeIcon: const Icon(Icons.person),
            label: loc.tr('nav_profile'),
          ),
        ],
      ),
    );
  }
}

/// 6. Home Dashboard
class HomeDashboardScreen extends StatelessWidget {
  const HomeDashboardScreen({super.key, required this.onSwitchTab});

  final ValueChanged<int> onSwitchTab;

  @override
  Widget build(BuildContext context) {
    final state = StateScope.of(context);
    final loc = AppLocalizations.of(context, state.language);
    final unreadCount = state.notifications.where((n) => !n.isRead).length;

    return Scaffold(
      appBar: AppBar(
        title: Text(loc.tr('app_name')),
        actions: [
          IconButton(
            tooltip: loc.tr('notifications'),
            onPressed: () =>
                Navigator.pushNamed(context, AppRoutes.notifications),
            icon: Badge(
              isLabelVisible: unreadCount > 0,
              label: Text('$unreadCount'),
              child: const Icon(Icons.notifications_outlined),
            ),
          ),
          IconButton(
            tooltip: loc.tr('nav_profile'),
            onPressed: () => onSwitchTab(4),
            icon: const CircleAvatar(
              radius: 15,
              backgroundColor: AppTheme.softBlueCard,
              child: Icon(Icons.person, size: 18, color: AppTheme.primaryBlue),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: ResponsiveContainer(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DemoBanner(text: loc.tr('demo_banner')),
                const SizedBox(height: 16),
                Card(
                  color: AppTheme.primaryBlue,
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${loc.tr('welcome')}, ${state.userProfile.fullName}',
                                style: const TextStyle(
                                  fontSize: 19,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.surfaceWhite,
                                ),
                              ),
                              const SizedBox(height: 6),
                              const Text(
                                'How are you feeling today?',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: Color(0xFFD6E4F0),
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: () => onSwitchTab(4),
                          icon: const Icon(
                            Icons.arrow_forward_ios,
                            color: AppTheme.surfaceWhite,
                            size: 18,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 1.08,
                  children: [
                    ActionTileCard(
                      icon: Icons.smart_toy_outlined,
                      title: loc.tr('ai_assistant'),
                      subtitle: 'Ask health questions (Demo)',
                      onTap: () => onSwitchTab(1),
                    ),
                    ActionTileCard(
                      icon: Icons.fact_check_outlined,
                      title: loc.tr('check_symptoms'),
                      subtitle: 'Submit symptoms form',
                      onTap: () => Navigator.pushNamed(
                        context,
                        AppRoutes.symptomChecker,
                      ),
                    ),
                    ActionTileCard(
                      icon: Icons.local_hospital_outlined,
                      title: loc.tr('find_doctors'),
                      subtitle: 'Browse sample doctors',
                      onTap: () => onSwitchTab(2),
                    ),
                    ActionTileCard(
                      icon: Icons.history_edu_outlined,
                      title: loc.tr('medical_history'),
                      subtitle: 'Reports & records',
                      onTap: () => onSwitchTab(3),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                SectionHeader(
                  title: loc.tr('upcoming_appointments'),
                  actionLabel: 'View All',
                  onAction: () => onSwitchTab(3),
                ),
                const SizedBox(height: 8),
                if (state.appointments.isEmpty)
                  const Card(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Text('No upcoming demo appointments.'),
                    ),
                  )
                else
                  Card(
                    child: ListTile(
                      leading: const CircleAvatar(
                        backgroundColor: AppTheme.softBlueCard,
                        child: Icon(
                          Icons.calendar_today,
                          color: AppTheme.primaryBlue,
                          size: 20,
                        ),
                      ),
                      title: Text(state.appointments.first.doctor.name),
                      subtitle: Text(
                        '${state.appointments.first.date} • ${state.appointments.first.timeSlot}',
                      ),
                      trailing: Chip(
                        label: Text(
                          state.appointments.first.status,
                          style: const TextStyle(fontSize: 11),
                        ),
                        backgroundColor: AppTheme.softBlueCard,
                      ),
                    ),
                  ),
                const SizedBox(height: 20),
                SectionHeader(title: loc.tr('health_tips')),
                const SizedBox(height: 8),
                const Card(
                  child: ListTile(
                    leading: Icon(
                      Icons.water_drop_outlined,
                      color: AppTheme.primaryBlue,
                    ),
                    title: Text('Stay Hydrated & Rested'),
                    subtitle: Text(
                      'Drink 7-8 glasses of water daily and take short breaks from screens.',
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.emergencyRed,
                  ),
                  onPressed: () => Navigator.pushNamed(
                    context,
                    AppRoutes.emergencyGuidance,
                  ),
                  icon: const Icon(Icons.emergency_outlined),
                  label: Text(loc.tr('emergency_help')),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
