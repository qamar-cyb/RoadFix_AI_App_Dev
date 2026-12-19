import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../core/constants/app_constants.dart';
import '../../models/report_model.dart';

class ReportService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<void> createReport({
    required String imageUrl,
    required String hazardType,
    required String severity,
    required String description,
    required double latitude,
    required double longitude,
    String? address,
    String? aiDetectedClass,
    double? aiConfidence,
  }) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw Exception('You must be logged in to submit a report.');
    }

    final docRef = _firestore.collection(AppConstants.reportsCollection).doc();
    final now = DateTime.now();

    final report = ReportModel(
      id: docRef.id,
      userId: user.uid,
      userName: user.displayName?.trim().isNotEmpty == true
          ? user.displayName!.trim()
          : 'Citizen',
      imageUrl: imageUrl,
      hazardType: hazardType,
      severity: severity,
      description: description.trim(),
      latitude: latitude,
      longitude: longitude,
      address: address,
      status: 'Pending',
      aiDetectedClass: aiDetectedClass,
      aiConfidence: aiConfidence,
      createdAt: now,
      updatedAt: now,
    );

    await docRef.set(report.toMap());
  }

  Stream<List<ReportModel>> streamMyReports() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      return Stream.value([]);
    }

    return _firestore
        .collection(AppConstants.reportsCollection)
        .where('userId', isEqualTo: uid)
        .snapshots()
        .map((snap) {
          final list = snap.docs
              .map((doc) => ReportModel.fromMap(doc.data(), doc.id))
              .toList();
          list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
          return list;
        });
  }

  Stream<List<ReportModel>> streamAllReports() {
    return _firestore
        .collection(AppConstants.reportsCollection)
        .snapshots()
        .map((snap) {
          final list = snap.docs
              .map((doc) => ReportModel.fromMap(doc.data(), doc.id))
              .toList();
          list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
          return list;
        });
  }
}
