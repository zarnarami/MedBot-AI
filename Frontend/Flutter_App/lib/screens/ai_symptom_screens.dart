import 'package:flutter/material.dart';
import '../localization/app_localizations.dart';
import '../models/app_models.dart';
import '../navigation/app_routes.dart';
import '../theme/app_theme.dart';
import '../utils/validators.dart';
import '../widgets/common_widgets.dart';

/// 9. AI Health Assistant
class AiHealthAssistantScreen extends StatefulWidget {
  const AiHealthAssistantScreen({super.key, this.embedded = false});

  final bool embedded;

  @override
  State<AiHealthAssistantScreen> createState() =>
      _AiHealthAssistantScreenState();
}

class _AiHealthAssistantScreenState extends State<AiHealthAssistantScreen> {
  final _inputCtrl = TextEditingController();
  bool _isLoading = false;

  static const _suggestedQuestions = [
    'I have a mild headache for 2 days',
    'What are general tips for seasonal cold?',
    'How to improve sleep quality?',
  ];

  @override
  void dispose() {
    _inputCtrl.dispose();
    super.dispose();
  }

  Future<void> _sendMessage([String? preset]) async {
    final text = (preset ?? _inputCtrl.text).trim();
    if (text.isEmpty || _isLoading) return;

    final state = StateScope.of(context);
    state.addChatMessage(text, isUser: true);
    if (preset == null) _inputCtrl.clear();

    setState(() => _isLoading = true);
    await Future.delayed(const Duration(milliseconds: 600));
    if (!mounted) return;

    state.addChatMessage(
      '[SAMPLE DEMO RESPONSE]\n'
      'Thank you for sharing: "$text".\n'
      '• General wellness tip: Stay hydrated, rest well, and monitor your symptoms.\n'
      '• Note: This is a frontend placeholder response, not real AI or medical advice. Please consult a qualified doctor.',
      isUser: false,
      isDemoLabel: true,
    );
    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    final state = StateScope.of(context);
    final loc = AppLocalizations.of(context, state.language);

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: !widget.embedded,
        title: Text(loc.tr('ai_assistant')),
        actions: [
          IconButton(
            tooltip: loc.tr('clear_chat'),
            onPressed: state.clearChat,
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ),
      body: SafeArea(
        child: ResponsiveContainer(
          child: Column(
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(16, 10, 16, 6),
                child: DemoBanner(
                  text: 'Sample AI responses only. Ready for future API integration.',
                ),
              ),
              SizedBox(
                height: 44,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  scrollDirection: Axis.horizontal,
                  itemCount: _suggestedQuestions.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (_, idx) {
                    final q = _suggestedQuestions[idx];
                    return ActionChip(
                      label: Text(q, style: const TextStyle(fontSize: 12)),
                      backgroundColor: AppTheme.surfaceWhite,
                      onPressed: () => _sendMessage(q),
                    );
                  },
                ),
              ),
              const SizedBox(height: 6),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: state.chatMessages.length,
                  itemBuilder: (_, idx) {
                    final msg = state.chatMessages[idx];
                    return Align(
                      alignment: msg.isUser
                          ? Alignment.centerRight
                          : Alignment.centerLeft,
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(14),
                        constraints: const BoxConstraints(maxWidth: 520),
                        decoration: BoxDecoration(
                          color: msg.isUser
                              ? AppTheme.primaryBlue
                              : AppTheme.surfaceWhite,
                          borderRadius: BorderRadius.circular(14),
                          border: msg.isUser
                              ? null
                              : Border.all(color: AppTheme.borderLight),
                        ),
                        child: Text(
                          msg.text,
                          style: TextStyle(
                            fontSize: 14,
                            color: msg.isUser
                                ? AppTheme.surfaceWhite
                                : AppTheme.textDark,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              if (_isLoading)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                      SizedBox(width: 8),
                      Text(
                        'Generating sample response...',
                        style: TextStyle(fontSize: 12, color: AppTheme.textMuted),
                      ),
                    ],
                  ),
                ),
              Container(
                padding: const EdgeInsets.all(12),
                color: AppTheme.surfaceWhite,
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _inputCtrl,
                        decoration: const InputDecoration(
                          hintText: 'Describe symptoms, duration, severity...',
                        ),
                        onSubmitted: (_) => _sendMessage(),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton.filled(
                      onPressed: () => _sendMessage(),
                      icon: const Icon(Icons.send),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 10. Symptom Checker
class SymptomCheckerScreen extends StatefulWidget {
  const SymptomCheckerScreen({super.key});

  @override
  State<SymptomCheckerScreen> createState() => _SymptomCheckerScreenState();
}

class _SymptomCheckerScreenState extends State<SymptomCheckerScreen> {
  final _formKey = GlobalKey<FormState>();
  String _problem = 'Fever / Cold';
  final _symptomsCtrl = TextEditingController();
  String _duration = '1-2 days';
  String _severity = 'Mild';
  final _additionalCtrl = TextEditingController();

  @override
  void dispose() {
    _symptomsCtrl.dispose();
    _additionalCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState?.validate() ?? false) {
      final state = StateScope.of(context);
      final report = state.addSymptomReport(
        problem: _problem,
        symptoms: _symptomsCtrl.text.trim(),
        duration: _duration,
        severity: _severity,
        additionalInfo: _additionalCtrl.text.trim(),
      );
      Navigator.pushNamed(
        context,
        AppRoutes.symptomDetails,
        arguments: report,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = StateScope.of(context);
    final loc = AppLocalizations.of(context, state.language);

    return Scaffold(
      appBar: AppBar(title: Text(loc.tr('check_symptoms'))),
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
                    text: 'DEMO DATA ONLY: Not a medical diagnosis tool.',
                  ),
                  const SizedBox(height: 18),
                  DropdownButtonFormField<String>(
                    initialValue: _problem,
                    decoration: const InputDecoration(
                      labelText: 'Select Health Problem',
                    ),
                    items: const [
                      'Fever / Cold',
                      'Headache & Fatigue',
                      'Stomach / Digestion',
                      'Skin Rash / Allergy',
                      'Body Pain',
                      'Other',
                    ]
                        .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _problem = v);
                    },
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _symptomsCtrl,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Enter Symptoms',
                      hintText: 'e.g. mild fever, sore throat, tiredness',
                    ),
                    validator: (v) =>
                        Validators.requiredField(v, label: 'Symptoms'),
                  ),
                  const SizedBox(height: 14),
                  DropdownButtonFormField<String>(
                    initialValue: _duration,
                    decoration: const InputDecoration(
                      labelText: 'Symptom Duration',
                    ),
                    items: const [
                      'Less than 24 hours',
                      '1-2 days',
                      '3-5 days',
                      'More than 1 week',
                    ]
                        .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _duration = v);
                    },
                  ),
                  const SizedBox(height: 14),
                  DropdownButtonFormField<String>(
                    initialValue: _severity,
                    decoration: const InputDecoration(labelText: 'Severity'),
                    items: const ['Mild', 'Moderate', 'Severe']
                        .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _severity = v);
                    },
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _additionalCtrl,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'Additional Information (Optional)',
                    ),
                  ),
                  const SizedBox(height: 22),
                  ElevatedButton(
                    onPressed: _submit,
                    child: Text(loc.tr('submit')),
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

/// 11. Symptom Details
class SymptomDetailsScreen extends StatelessWidget {
  const SymptomDetailsScreen({super.key, this.report});

  final SymptomReport? report;

  @override
  Widget build(BuildContext context) {
    final state = StateScope.of(context);
    final item = report ?? state.symptomReports.first;

    return Scaffold(
      appBar: AppBar(title: const Text('Symptom Details')),
      body: SafeArea(
        child: ResponsiveContainer(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const DemoBanner(
                  text: 'DEMO DATA: Review your submitted symptom summary.',
                ),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        InfoRow(label: 'Health Problem', value: item.problem),
                        InfoRow(label: 'Symptoms', value: item.symptoms),
                        InfoRow(label: 'Duration', value: item.duration),
                        InfoRow(label: 'Severity', value: item.severity),
                        InfoRow(
                          label: 'Additional Info',
                          value: item.additionalInfo,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () => Navigator.pushNamed(
                    context,
                    AppRoutes.aiAnalysisResults,
                    arguments: item,
                  ),
                  child: const Text('View Sample AI Analysis (DEMO)'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// 12. AI Analysis Results
class AiAnalysisResultsScreen extends StatelessWidget {
  const AiAnalysisResultsScreen({super.key, this.report});

  final SymptomReport? report;

  @override
  Widget build(BuildContext context) {
    final state = StateScope.of(context);
    final item = report ?? state.symptomReports.first;

    return Scaffold(
      appBar: AppBar(title: const Text('AI Analysis Results (DEMO)')),
      body: SafeArea(
        child: ResponsiveContainer(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const DemoBanner(
                  text: 'DEMO DATA ONLY • Not a real medical diagnosis.',
                ),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Summary for: ${item.problem}',
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Severity: ${item.severity} • Duration: ${item.duration}',
                          style: const TextStyle(color: AppTheme.textMuted),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Sample Frontend Note: Based on your demo input, basic self-care and monitoring are shown below. Always consult a licensed physician for real medical advice.',
                          style: TextStyle(fontSize: 14),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                if (item.severity == 'Severe')
                  Card(
                    color: const Color(0xFFFFEBEE),
                    child: ListTile(
                      leading: const Icon(
                        Icons.warning_amber_rounded,
                        color: AppTheme.emergencyRed,
                      ),
                      title: const Text(
                        'Emergency Warning',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: AppTheme.emergencyRed,
                        ),
                      ),
                      subtitle: const Text(
                        'Severe symptoms require immediate medical attention.',
                      ),
                      trailing: TextButton(
                        onPressed: () => Navigator.pushNamed(
                          context,
                          AppRoutes.emergencyGuidance,
                        ),
                        child: const Text('Guidance'),
                      ),
                    ),
                  ),
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  onPressed: () =>
                      Navigator.pushNamed(context, AppRoutes.homeRemedies),
                  icon: const Icon(Icons.spa_outlined),
                  label: const Text('View Sample Home Remedies'),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: () => Navigator.pushNamed(
                    context,
                    AppRoutes.medicalSuggestions,
                  ),
                  icon: const Icon(Icons.medical_information_outlined),
                  label: const Text('View Medical Suggestions'),
                ),
                const SizedBox(height: 10),
                TextButton.icon(
                  onPressed: () => Navigator.pushNamed(
                    context,
                    AppRoutes.emergencyGuidance,
                  ),
                  icon: const Icon(
                    Icons.emergency_outlined,
                    color: AppTheme.emergencyRed,
                  ),
                  label: const Text(
                    'Emergency Guidance',
                    style: TextStyle(color: AppTheme.emergencyRed),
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

/// 13. Home Remedies
class HomeRemediesScreen extends StatelessWidget {
  const HomeRemediesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const remedies = [
      ('Warm Water & Hydration', 'Drink warm water or herbal tea to stay hydrated.'),
      ('Adequate Rest', 'Get 7-8 hours of sleep to help your body recover.'),
      ('Steam Inhalation', 'May help ease mild nasal congestion (use safely).'),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Home Remedies (Demo)')),
      body: SafeArea(
        child: ResponsiveContainer(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const DemoBanner(
                text: 'General wellness tips for frontend demonstration only.',
              ),
              const SizedBox(height: 14),
              ...remedies.map(
                (r) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Card(
                    child: ListTile(
                      leading: const Icon(
                        Icons.eco_outlined,
                        color: AppTheme.successGreen,
                      ),
                      title: Text(r.$1),
                      subtitle: Text(r.$2),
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

/// 14. Medical Suggestions
class MedicalSuggestionsScreen extends StatelessWidget {
  const MedicalSuggestionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const suggestions = [
      ('Consult a General Physician', 'If symptoms persist beyond 2-3 days.'),
      ('Track Temperature & Vitals', 'Keep a simple log of fever or discomfort.'),
      ('Avoid Self-Medication', 'Do not take prescription medicines without a doctor.'),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Medical Suggestions (Demo)')),
      body: SafeArea(
        child: ResponsiveContainer(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const DemoBanner(
                text: 'Sample guidance only. Always consult a qualified doctor.',
              ),
              const SizedBox(height: 14),
              ...suggestions.map(
                (s) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Card(
                    child: ListTile(
                      leading: const Icon(
                        Icons.local_hospital_outlined,
                        color: AppTheme.primaryBlue,
                      ),
                      title: Text(s.$1),
                      subtitle: Text(s.$2),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () =>
                    Navigator.pushNamed(context, AppRoutes.doctorSearch),
                child: const Text('Find Sample Doctors'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 15. Emergency Guidance
class EmergencyGuidanceScreen extends StatelessWidget {
  const EmergencyGuidanceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Emergency Guidance')),
      body: SafeArea(
        child: ResponsiveContainer(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: const [
              Card(
                color: Color(0xFFFFEBEE),
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.emergency,
                            color: AppTheme.emergencyRed,
                            size: 28,
                          ),
                          SizedBox(width: 10),
                          Text(
                            'When to Seek Immediate Help',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.emergencyRed,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 10),
                      Text(
                        '• Chest pain or difficulty breathing\n'
                        '• Sudden weakness, numbness, or confusion\n'
                        '• Severe bleeding or high persistent fever\n'
                        '• Loss of consciousness',
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 12),
              Card(
                child: ListTile(
                  leading: Icon(Icons.phone_in_talk, color: AppTheme.primaryBlue),
                  title: Text('Emergency Helpline (India: 108 / 112)'),
                  subtitle: Text('Call your local emergency number immediately.'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
