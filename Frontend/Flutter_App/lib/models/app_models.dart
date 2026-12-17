class UserProfile {
  UserProfile({
    required this.fullName,
    required this.email,
    required this.mobile,
    required this.dob,
    required this.age,
    required this.gender,
  });

  String fullName;
  String email;
  String mobile;
  String dob;
  int age;
  String gender;
}

class HealthProfile {
  HealthProfile({
    required this.fullName,
    required this.age,
    required this.gender,
    required this.heightCm,
    required this.weightKg,
    this.bloodGroup = '',
    this.existingConditions = '',
    this.allergies = '',
    this.currentMedications = '',
    this.previousHistory = '',
  });

  String fullName;
  int age;
  String gender;
  String heightCm;
  String weightKg;
  String bloodGroup;
  String existingConditions;
  String allergies;
  String currentMedications;
  String previousHistory;
}

class ChatMessage {
  ChatMessage({
    required this.id,
    required this.text,
    required this.isUser,
    required this.timestamp,
    this.isDemoLabel = false,
  });

  final String id;
  final String text;
  final bool isUser;
  final DateTime timestamp;
  final bool isDemoLabel;
}

class SymptomReport {
  SymptomReport({
    required this.id,
    required this.problem,
    required this.symptoms,
    required this.duration,
    required this.severity,
    required this.additionalInfo,
    required this.createdAt,
  });

  final String id;
  final String problem;
  final String symptoms;
  final String duration;
  final String severity;
  final String additionalInfo;
  final DateTime createdAt;
}

class Doctor {
  const Doctor({
    required this.id,
    required this.name,
    required this.specialization,
    required this.location,
    required this.experienceYears,
    required this.qualification,
    required this.consultationFee,
    required this.availability,
    required this.about,
  });

  final String id;
  final String name;
  final String specialization;
  final String location;
  final int experienceYears;
  final String qualification;
  final String consultationFee;
  final String availability;
  final String about;
}

class Appointment {
  Appointment({
    required this.id,
    required this.doctor,
    required this.date,
    required this.timeSlot,
    required this.patientName,
    required this.notes,
    required this.status,
  });

  final String id;
  final Doctor doctor;
  final String date;
  final String timeSlot;
  final String patientName;
  final String notes;
  final String status;
}

class MedicalRecord {
  const MedicalRecord({
    required this.id,
    required this.title,
    required this.category,
    required this.date,
    required this.summary,
  });

  final String id;
  final String title;
  final String category;
  final String date;
  final String summary;
}

class AppNotification {
  AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.timeLabel,
    this.isRead = false,
  });

  final String id;
  final String title;
  final String body;
  final String timeLabel;
  bool isRead;
}
