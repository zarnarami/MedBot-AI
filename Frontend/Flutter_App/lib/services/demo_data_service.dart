import 'package:flutter/material.dart';
import '../localization/app_localizations.dart';
import '../models/app_models.dart';
import 'backend_api_service.dart';

/// Application state service with live FastAPI backend integration
/// and clearly labelled local demo fallback when backend/credentials are offline.
class DemoDataService extends ChangeNotifier {
  final BackendApiService api = BackendApiService();
  bool isBackendConnected = false;
  String? lastSyncError;
  AppLanguage _language = AppLanguage.english;
  AppLanguage get language => _language;

  bool _notificationsEnabled = true;
  bool get notificationsEnabled => _notificationsEnabled;

  bool _shareHealthSummary = false;
  bool get shareHealthSummary => _shareHealthSummary;

  UserProfile userProfile = UserProfile(
    fullName: 'Aarav Patel',
    email: 'aarav.patel@example.com',
    mobile: '+91 98765 43210',
    dob: '1996-05-14',
    age: 29,
    gender: 'Male',
  );

  late HealthProfile healthProfile = HealthProfile(
    fullName: userProfile.fullName,
    age: userProfile.age,
    gender: userProfile.gender,
    heightCm: '174',
    weightKg: '70',
    bloodGroup: 'O+',
    existingConditions: 'None reported',
    allergies: 'Dust, Pollen (mild)',
    currentMedications: 'Vitamin D3 (weekly)',
    previousHistory: 'Appendectomy (2018)',
  );

  final List<ChatMessage> chatMessages = [
    ChatMessage(
      id: 'm1',
      text:
          'Hello! I am MedBot-AI (Frontend Demo). Ask me a general health question or describe your symptoms, duration, and severity. Note: Responses are sample demo messages only.',
      isUser: false,
      timestamp: DateTime.now().subtract(const Duration(minutes: 5)),
      isDemoLabel: true,
    ),
  ];

  final List<Doctor> sampleDoctors = const [
    Doctor(
      id: 'd1',
      name: 'Dr. Meera Sharma (SAMPLE)',
      specialization: 'General Physician',
      location: 'Ahmedabad',
      experienceYears: 12,
      qualification: 'MBBS, MD (General Medicine)',
      consultationFee: '₹500 (Demo)',
      availability: 'Mon - Sat, 10:00 AM - 5:00 PM',
      about:
          'Sample doctor profile for frontend demonstration. Specializes in primary care, fever, and preventive health.',
    ),
    Doctor(
      id: 'd2',
      name: 'Dr. Rohan Desai (SAMPLE)',
      specialization: 'Cardiologist',
      location: 'Surat',
      experienceYears: 15,
      qualification: 'MBBS, DM (Cardiology)',
      consultationFee: '₹800 (Demo)',
      availability: 'Tue - Sat, 11:00 AM - 4:00 PM',
      about:
          'Sample doctor profile for frontend demonstration. Focuses on heart health, blood pressure, and ECG reviews.',
    ),
    Doctor(
      id: 'd3',
      name: 'Dr. Priya Nair (SAMPLE)',
      specialization: 'Dermatologist',
      location: 'Vadodara',
      experienceYears: 9,
      qualification: 'MBBS, MD (Dermatology)',
      consultationFee: '₹600 (Demo)',
      availability: 'Mon - Fri, 9:30 AM - 3:30 PM',
      about:
          'Sample doctor profile for frontend demonstration. Covers skin allergies, rashes, and routine skin care.',
    ),
    Doctor(
      id: 'd4',
      name: 'Dr. Kabir Verma (SAMPLE)',
      specialization: 'Pediatrician',
      location: 'Mumbai',
      experienceYears: 11,
      qualification: 'MBBS, DCH, MD (Pediatrics)',
      consultationFee: '₹650 (Demo)',
      availability: 'Mon - Sat, 10:00 AM - 6:00 PM',
      about:
          'Sample doctor profile for frontend demonstration. Provides child wellness and immunization guidance.',
    ),
  ];

  final List<SymptomReport> symptomReports = [
    SymptomReport(
      id: 'sr1',
      problem: 'Headache & Fatigue',
      symptoms: 'Mild throbbing headache, tiredness',
      duration: '2 days',
      severity: 'Mild',
      additionalInfo: 'Screen time was high this week.',
      createdAt: DateTime.now().subtract(const Duration(days: 3)),
    ),
  ];

  late final List<Appointment> appointments = [
    Appointment(
      id: 'ap1',
      doctor: sampleDoctors.first,
      date: '2026-12-18',
      timeSlot: '10:30 AM',
      patientName: userProfile.fullName,
      notes: 'Routine wellness checkup (Demo)',
      status: 'Demo Confirmed',
    ),
  ];

  final List<MedicalRecord> medicalRecords = const [
    MedicalRecord(
      id: 'mr1',
      title: 'Annual Blood Panel (Sample)',
      category: 'Lab Report',
      date: '2026-11-10',
      summary: 'Hemoglobin, CBC, and Vitamin D within sample normal range.',
    ),
    MedicalRecord(
      id: 'mr2',
      title: 'General Consultation Note (Sample)',
      category: 'Prescription',
      date: '2026-10-04',
      summary: 'Advised hydration, rest, and balanced nutrition.',
    ),
  ];

  final List<AppNotification> notifications = [
    AppNotification(
      id: 'n1',
      title: 'Demo Appointment Reminder',
      body: 'Sample appointment with Dr. Meera Sharma (SAMPLE) on 2026-12-18 at 10:30 AM.',
      timeLabel: '2h ago',
    ),
    AppNotification(
      id: 'n2',
      title: 'Daily Health Tip',
      body: 'Drink at least 7-8 glasses of water today and take short screen breaks.',
      timeLabel: '1d ago',
      isRead: true,
    ),
  ];

  void setLanguage(AppLanguage lang) {
    _language = lang;
    notifyListeners();
  }

  void setNotificationsEnabled(bool value) {
    _notificationsEnabled = value;
    notifyListeners();
  }

  void setShareHealthSummary(bool value) {
    _shareHealthSummary = value;
    notifyListeners();
  }

  void updateUserProfile(UserProfile updated) {
    userProfile = updated;
    healthProfile.fullName = updated.fullName;
    healthProfile.age = updated.age;
    healthProfile.gender = updated.gender;
    notifyListeners();
  }

  void updateHealthProfile(HealthProfile updated) {
    healthProfile = updated;
    notifyListeners();
  }

  void addChatMessage(String text, {required bool isUser, bool isDemoLabel = false}) {
    chatMessages.add(
      ChatMessage(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        text: text,
        isUser: isUser,
        timestamp: DateTime.now(),
        isDemoLabel: isDemoLabel,
      ),
    );
    notifyListeners();
  }

  void clearChat() {
    chatMessages.clear();
    chatMessages.add(
      ChatMessage(
        id: 'm_reset',
        text:
            'Conversation cleared. Ask a health question to see a sample demo response.',
        isUser: false,
        timestamp: DateTime.now(),
        isDemoLabel: true,
      ),
    );
    notifyListeners();
  }

  SymptomReport addSymptomReport({
    required String problem,
    required String symptoms,
    required String duration,
    required String severity,
    required String additionalInfo,
  }) {
    final report = SymptomReport(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      problem: problem,
      symptoms: symptoms,
      duration: duration,
      severity: severity,
      additionalInfo: additionalInfo,
      createdAt: DateTime.now(),
    );
    symptomReports.insert(0, report);
    notifyListeners();
    return report;
  }

  Appointment addAppointment({
    required Doctor doctor,
    required String date,
    required String timeSlot,
    required String patientName,
    required String notes,
  }) {
    final appt = Appointment(
      id: 'DEMO-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}',
      doctor: doctor,
      date: date,
      timeSlot: timeSlot,
      patientName: patientName,
      notes: notes,
      status: 'Demo Confirmed',
    );
    appointments.insert(0, appt);
    notifyListeners();
    return appt;
  }

  void markAllNotificationsRead() {
    for (final n in notifications) {
      n.isRead = true;
    }
    notifyListeners();
  }

  /// Attempts live sync with FastAPI backend; keeps demo fallback if offline.
  Future<void> syncFromBackend() async {
    try {
      final health = await api.getHealth();
      isBackendConnected = health['status'] == 'ok';
      lastSyncError = null;
      notifyListeners();
    } catch (e) {
      isBackendConnected = false;
      lastSyncError = e.toString();
      notifyListeners();
    }
  }

  /// Sends AI chat to FastAPI `/api/v1/ai/chat`, falling back clearly if offline.
  Future<String> sendAiChatLive(String message) async {
    try {
      final res = await api.aiChat(message, language: _language.code);
      return (res['reply'] as String?) ?? 'No response received.';
    } catch (e) {
      return '[DEMO FALLBACK — Backend/Gemini not configured]\n'
          'Received: "$message".\n'
          'General wellness tip: Stay hydrated, rest, and consult a doctor.';
    }
  }
}
