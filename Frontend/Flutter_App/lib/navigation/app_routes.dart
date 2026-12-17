import 'package:flutter/material.dart';
import '../services/demo_data_service.dart';

/// InheritedNotifier providing [DemoDataService] across the widget tree.
class StateScope extends InheritedNotifier<DemoDataService> {
  const StateScope({
    super.key,
    required DemoDataService notifier,
    required super.child,
  }) : super(notifier: notifier);

  static DemoDataService of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<StateScope>();
    assert(scope != null, 'StateScope not found in widget tree');
    return scope!.notifier!;
  }
}

/// Centralized route names for all 25 MedBot-AI screens.
class AppRoutes {
  static const String splash = '/';
  static const String welcome = '/welcome';
  static const String login = '/login';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';
  static const String mainShell = '/main';
  static const String home = '/home';
  static const String userProfile = '/user-profile';
  static const String healthInfoForm = '/health-info-form';
  static const String aiAssistant = '/ai-assistant';
  static const String symptomChecker = '/symptom-checker';
  static const String symptomDetails = '/symptom-details';
  static const String aiAnalysisResults = '/ai-analysis-results';
  static const String homeRemedies = '/home-remedies';
  static const String medicalSuggestions = '/medical-suggestions';
  static const String emergencyGuidance = '/emergency-guidance';
  static const String doctorSearch = '/doctor-search';
  static const String doctorProfile = '/doctor-profile';
  static const String appointmentBooking = '/appointment-booking';
  static const String appointmentConfirmation = '/appointment-confirmation';
  static const String medicalHistory = '/medical-history';
  static const String healthRecords = '/health-records';
  static const String notifications = '/notifications';
  static const String languageSettings = '/language-settings';
  static const String appSettings = '/app-settings';
  static const String profileManagement = '/profile-management';
}
