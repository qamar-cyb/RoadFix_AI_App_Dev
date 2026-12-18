import 'package:cloud_firestore/cloud_firestore.dart';

class ReportModel {
  final String id;
  final String userId;
  final String userName;
  final String imageUrl;
  final String hazardType;
  final String severity;
  final String description;
  final double latitude;
  final double longitude;
  final String? address;
  final String status;
  final String? adminRemarks;
  final String? aiDetectedClass;
  final double? aiConfidence;
  final DateTime createdAt;
  final DateTime updatedAt;

  const ReportModel({
    required this.id,
    required this.userId,
    required this.userName,
    required this.imageUrl,
    required this.hazardType,
    required this.severity,
    required this.description,
    required this.latitude,
    required this.longitude,
    this.address,
    this.status = 'Pending',
    this.adminRemarks,
    this.aiDetectedClass,
    this.aiConfidence,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'userName': userName,
      'imageUrl': imageUrl,
      'hazardType': hazardType,
      'severity': severity,
      'description': description,
      'latitude': latitude,
      'longitude': longitude,
      'address': address,
      'status': status,
      'adminRemarks': adminRemarks,
      'aiDetectedClass': aiDetectedClass,
      'aiConfidence': aiConfidence,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  factory ReportModel.fromMap(Map<String, dynamic> map, String docId) {
    DateTime parseDate(dynamic value) {
      if (value is Timestamp) return value.toDate();
      if (value is DateTime) return value;
      return DateTime.now();
    }

    return ReportModel(
      id: docId,
      userId: map['userId'] ?? '',
      userName: map['userName'] ?? 'Citizen',
      imageUrl: map['imageUrl'] ?? '',
      hazardType: map['hazardType'] ?? 'Pothole',
      severity: map['severity'] ?? 'Medium',
      description: map['description'] ?? '',
      latitude: (map['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (map['longitude'] as num?)?.toDouble() ?? 0.0,
      address: map['address'],
      status: map['status'] ?? 'Pending',
      adminRemarks: map['adminRemarks'],
      aiDetectedClass: map['aiDetectedClass'],
      aiConfidence: (map['aiConfidence'] as num?)?.toDouble(),
      createdAt: parseDate(map['createdAt']),
      updatedAt: parseDate(map['updatedAt']),
    );
  }
}
