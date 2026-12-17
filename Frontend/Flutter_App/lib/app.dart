import 'package:flutter/material.dart';
import 'models/app_models.dart';
import 'navigation/app_routes.dart';
import 'screens/ai_symptom_screens.dart';
import 'screens/auth_screens.dart';
import 'screens/dashboard_shell.dart';
import 'screens/doctor_appointment_screens.dart';
import 'screens/history_records_screens.dart';
import 'screens/profile_settings_screens.dart';
import 'services/demo_data_service.dart';
import 'theme/app_theme.dart';

class MedBotApp extends StatefulWidget {
  const MedBotApp({super.key, this.initialRoute = AppRoutes.splash});

  final String initialRoute;

  @override
  State<MedBotApp> createState() => _MedBotAppState();
}

class _MedBotAppState extends State<MedBotApp> {
  final DemoDataService _demoService = DemoDataService();

  @override
  void dispose() {
    _demoService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return StateScope(
      notifier: _demoService,
      child: AnimatedBuilder(
        animation: _demoService,
        builder: (context, _) {
          return MaterialApp(
            title: 'MedBot-AI',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            initialRoute: widget.initialRoute,
            onGenerateRoute: (settings) {
              switch (settings.name) {
                case AppRoutes.splash:
                  return MaterialPageRoute(builder: (_) => const SplashScreen());
                case AppRoutes.welcome:
                  return MaterialPageRoute(builder: (_) => const WelcomeScreen());
                case AppRoutes.login:
                  return MaterialPageRoute(builder: (_) => const LoginScreen());
                case AppRoutes.register:
                  return MaterialPageRoute(
                    builder: (_) => const RegistrationScreen(),
                  );
                case AppRoutes.forgotPassword:
                  return MaterialPageRoute(
                    builder: (_) => const ForgotPasswordScreen(),
                  );
                case AppRoutes.mainShell:
                case AppRoutes.home:
                  return MaterialPageRoute(
                    builder: (_) => const MainShellScreen(),
                  );
                case AppRoutes.userProfile:
                  return MaterialPageRoute(
                    builder: (_) => const UserProfileScreen(),
                  );
                case AppRoutes.healthInfoForm:
                  return MaterialPageRoute(
                    builder: (_) => const HealthInformationFormScreen(),
                  );
                case AppRoutes.aiAssistant:
                  return MaterialPageRoute(
                    builder: (_) => const AiHealthAssistantScreen(),
                  );
                case AppRoutes.symptomChecker:
                  return MaterialPageRoute(
                    builder: (_) => const SymptomCheckerScreen(),
                  );
                case AppRoutes.symptomDetails:
                  return MaterialPageRoute(
                    builder: (_) => SymptomDetailsScreen(
                      report: settings.arguments as SymptomReport?,
                    ),
                  );
                case AppRoutes.aiAnalysisResults:
                  return MaterialPageRoute(
                    builder: (_) => AiAnalysisResultsScreen(
                      report: settings.arguments as SymptomReport?,
                    ),
                  );
                case AppRoutes.homeRemedies:
                  return MaterialPageRoute(
                    builder: (_) => const HomeRemediesScreen(),
                  );
                case AppRoutes.medicalSuggestions:
                  return MaterialPageRoute(
                    builder: (_) => const MedicalSuggestionsScreen(),
                  );
                case AppRoutes.emergencyGuidance:
                  return MaterialPageRoute(
                    builder: (_) => const EmergencyGuidanceScreen(),
                  );
                case AppRoutes.doctorSearch:
                  return MaterialPageRoute(
                    builder: (_) => const DoctorSearchScreen(),
                  );
                case AppRoutes.doctorProfile:
                  return MaterialPageRoute(
                    builder: (_) => DoctorProfileScreen(
                      doctor: settings.arguments as Doctor?,
                    ),
                  );
                case AppRoutes.appointmentBooking:
                  return MaterialPageRoute(
                    builder: (_) => AppointmentBookingScreen(
                      doctor: settings.arguments as Doctor?,
                    ),
                  );
                case AppRoutes.appointmentConfirmation:
                  return MaterialPageRoute(
                    builder: (_) => AppointmentConfirmationScreen(
                      appointment: settings.arguments as Appointment?,
                    ),
                  );
                case AppRoutes.medicalHistory:
                  return MaterialPageRoute(
                    builder: (_) => const MedicalHistoryScreen(),
                  );
                case AppRoutes.healthRecords:
                  return MaterialPageRoute(
                    builder: (_) => const HealthRecordsScreen(),
                  );
                case AppRoutes.notifications:
                  return MaterialPageRoute(
                    builder: (_) => const NotificationsScreen(),
                  );
                case AppRoutes.languageSettings:
                  return MaterialPageRoute(
                    builder: (_) => const LanguageSettingsScreen(),
                  );
                case AppRoutes.appSettings:
                  return MaterialPageRoute(
                    builder: (_) => const ApplicationSettingsScreen(),
                  );
                case AppRoutes.profileManagement:
                  return MaterialPageRoute(
                    builder: (_) => const ProfileManagementScreen(),
                  );
                default:
                  return MaterialPageRoute(
                    builder: (_) => const WelcomeScreen(),
                  );
              }
            },
          );
        },
      ),
    );
  }
}
