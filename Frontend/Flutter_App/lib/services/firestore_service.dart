import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Reusable Cloud Firestore service scoped to the authenticated user's UID.
class FirestoreService {
  FirestoreService({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  String get _requireUid {
    final uid = _auth.currentUser?.uid;
    if (uid == null || uid.isEmpty) {
      throw StateError('User must be authenticated to access Firestore.');
    }
    return uid;
  }

  // --- Users ---
  Future<void> saveUserProfile({
    required String name,
    required String email,
    required int age,
    required String gender,
    String? height,
    String? weight,
  }) async {
    final uid = _requireUid;
    await _firestore.collection('users').doc(uid).set({
      'userId': uid,
      'name': name,
      'email': email,
      'age': age,
      'gender': gender,
      if (height != null) 'height': height,
      if (weight != null) 'weight': weight,
      'updatedAt': FieldValue.serverTimestamp(),
      'createdAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<Map<String, dynamic>?> getUserProfile() async {
    final uid = _requireUid;
    final doc = await _firestore.collection('users').doc(uid).get();
    return doc.data();
  }

  Future<void> updateUserProfile(Map<String, dynamic> updates) async {
    final uid = _requireUid;
    await _firestore.collection('users').doc(uid).set({
      ...updates,
      'userId': uid,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  // --- Symptoms ---
  Future<String> addSymptom({
    required String symptomName,
    required String duration,
    required String severity,
    required String description,
  }) async {
    final uid = _requireUid;
    final ref = _firestore.collection('symptoms').doc();
    await ref.set({
      'symptomId': ref.id,
      'userId': uid,
      'symptomName': symptomName,
      'duration': duration,
      'severity': severity,
      'description': description,
      'createdAt': FieldValue.serverTimestamp(),
    });
    return ref.id;
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> watchUserSymptoms() {
    final uid = _requireUid;
    return _firestore
        .collection('symptoms')
        .where('userId', isEqualTo: uid)
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  // --- Consultations ---
  Future<String> addConsultation({
    required String symptoms,
    required String aiRecommendations,
    String status = 'completed',
  }) async {
    final uid = _requireUid;
    final ref = _firestore.collection('consultations').doc();
    await ref.set({
      'consultationId': ref.id,
      'userId': uid,
      'symptoms': symptoms,
      'AIRecommendations': aiRecommendations,
      'consultationDate': FieldValue.serverTimestamp(),
      'status': status,
    });
    return ref.id;
  }

  // --- Appointments ---
  Future<String> bookAppointment({
    required String doctorId,
    required String appointmentDate,
    required String appointmentTime,
    String status = 'confirmed',
  }) async {
    final uid = _requireUid;
    final ref = _firestore.collection('appointments').doc();
    await ref.set({
      'appointmentId': ref.id,
      'userId': uid,
      'doctorId': doctorId,
      'appointmentDate': appointmentDate,
      'appointmentTime': appointmentTime,
      'status': status,
      'createdAt': FieldValue.serverTimestamp(),
    });
    return ref.id;
  }

  // --- FCM Tokens ---
  Future<void> saveFcmToken(String token) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null || uid.isEmpty || token.isEmpty) return;
    await _firestore
        .collection('users')
        .doc(uid)
        .collection('fcm_tokens')
        .doc(token)
        .set({
      'token': token,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }
}
