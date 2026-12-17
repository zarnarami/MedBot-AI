import 'package:flutter/material.dart';
import '../localization/app_localizations.dart';
import '../navigation/app_routes.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

/// 20. Medical History
class MedicalHistoryScreen extends StatelessWidget {
  const MedicalHistoryScreen({super.key, this.embedded = false});

  final bool embedded;

  @override
  Widget build(BuildContext context) {
    final state = StateScope.of(context);
    final loc = AppLocalizations.of(context, state.language);

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: !embedded,
        title: Text(loc.tr('medical_history')),
        actions: [
          TextButton(
            onPressed: () =>
                Navigator.pushNamed(context, AppRoutes.healthRecords),
            child: const Text('Records'),
          ),
        ],
      ),
      body: SafeArea(
        child: ResponsiveContainer(
          child: DefaultTabController(
            length: 3,
            child: Column(
              children: [
                const Padding(
                  padding: EdgeInsets.fromLTRB(16, 10, 16, 4),
                  child: DemoBanner(
                    text: 'Temporary frontend demonstration history data.',
                  ),
                ),
                const TabBar(
                  labelColor: AppTheme.primaryBlue,
                  unselectedLabelColor: AppTheme.textMuted,
                  tabs: [
                    Tab(text: 'Symptoms'),
                    Tab(text: 'AI Chats'),
                    Tab(text: 'Appointments'),
                  ],
                ),
                Expanded(
                  child: TabBarView(
                    children: [
                      ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: state.symptomReports.length,
                        itemBuilder: (_, i) {
                          final r = state.symptomReports[i];
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Card(
                              child: ListTile(
                                leading: const Icon(
                                  Icons.fact_check_outlined,
                                  color: AppTheme.primaryBlue,
                                ),
                                title: Text(r.problem),
                                subtitle: Text('${r.symptoms} • ${r.severity}'),
                                onTap: () => Navigator.pushNamed(
                                  context,
                                  AppRoutes.symptomDetails,
                                  arguments: r,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                      ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: state.chatMessages.length,
                        itemBuilder: (_, i) {
                          final m = state.chatMessages[i];
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Card(
                              child: ListTile(
                                leading: Icon(
                                  m.isUser
                                      ? Icons.person_outline
                                      : Icons.smart_toy_outlined,
                                  color: AppTheme.primaryBlue,
                                ),
                                title: Text(m.isUser ? 'You' : 'MedBot-AI (Demo)'),
                                subtitle: Text(
                                  m.text,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                      ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: state.appointments.length,
                        itemBuilder: (_, i) {
                          final a = state.appointments[i];
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Card(
                              child: ListTile(
                                leading: const Icon(
                                  Icons.calendar_today,
                                  color: AppTheme.primaryBlue,
                                ),
                                title: Text(a.doctor.name),
                                subtitle: Text('${a.date} • ${a.timeSlot}'),
                                trailing: Text(
                                  a.status,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppTheme.primaryBlue,
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// 21. Health Records
class HealthRecordsScreen extends StatelessWidget {
  const HealthRecordsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = StateScope.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Health Records (Demo)')),
      body: SafeArea(
        child: ResponsiveContainer(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const DemoBanner(
                text: 'Sample medical records for frontend demonstration.',
              ),
              const SizedBox(height: 12),
              ...state.medicalRecords.map(
                (rec) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Card(
                    child: ListTile(
                      leading: const Icon(
                        Icons.description_outlined,
                        color: AppTheme.primaryBlue,
                      ),
                      title: Text(rec.title),
                      subtitle: Text('${rec.category} • ${rec.date}\n${rec.summary}'),
                      isThreeLine: true,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 22. Notifications
class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = StateScope.of(context);
    final loc = AppLocalizations.of(context, state.language);

    return Scaffold(
      appBar: AppBar(
        title: Text(loc.tr('notifications')),
        actions: [
          TextButton(
            onPressed: state.markAllNotificationsRead,
            child: const Text('Mark all read'),
          ),
        ],
      ),
      body: SafeArea(
        child: ResponsiveContainer(
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: state.notifications.length,
            itemBuilder: (_, i) {
              final n = state.notifications[i];
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Card(
                  color: n.isRead ? AppTheme.surfaceWhite : AppTheme.softBlueCard,
                  child: ListTile(
                    leading: Icon(
                      n.isRead
                          ? Icons.notifications_none
                          : Icons.notifications_active,
                      color: AppTheme.primaryBlue,
                    ),
                    title: Text(n.title),
                    subtitle: Text('${n.body}\n${n.timeLabel}'),
                    isThreeLine: true,
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
