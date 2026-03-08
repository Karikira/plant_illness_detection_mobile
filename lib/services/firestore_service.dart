import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';
import '../models/detection_model.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ==================== USER OPERATIONS ====================

  // Create new user
  Future<void> createUser(UserModel user) async {
    await _firestore.collection('users').doc(user.userId).set(user.toMap());
  }

  // Get user by ID
  Future<UserModel?> getUser(String userId) async {
    try {
      DocumentSnapshot doc = await _firestore.collection('users').doc(userId).get();
      if (doc.exists) {
        return UserModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  // Update user
  Future<void> updateUser(String userId, Map<String, dynamic> data) async {
    await _firestore.collection('users').doc(userId).update(data);
  }

  // ==================== DETECTION OPERATIONS ====================

  // Create new detection
  Future<String> createDetection(DetectionModel detection) async {
    DocumentReference docRef = await _firestore
        .collection('detections')
        .add(detection.toMap());
    return docRef.id;
  }

  // Get detection by ID
  Future<DetectionModel?> getDetection(String detectionId) async {
    try {
      DocumentSnapshot doc = await _firestore
          .collection('detections')
          .doc(detectionId)
          .get();
      
      if (doc.exists) {
        return DetectionModel.fromMap(
          doc.data() as Map<String, dynamic>,
          doc.id,
        );
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  // Get all detections for a user
  Future<List<DetectionModel>> getUserDetections(String userId) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection('detections')
          .where('userId', isEqualTo: userId)
          .orderBy('createdAt', descending: true)
          .get();

      return snapshot.docs
          .map((doc) => DetectionModel.fromMap(
                doc.data() as Map<String, dynamic>,
                doc.id,
              ))
          .toList();
    } catch (e) {
      return [];
    }
  }

  // Get recent detections for a user (limit)
  Future<List<DetectionModel>> getRecentDetections(String userId, int limit) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection('detections')
          .where('userId', isEqualTo: userId)
          .orderBy('createdAt', descending: true)
          .limit(limit)
          .get();

      return snapshot.docs
          .map((doc) => DetectionModel.fromMap(
                doc.data() as Map<String, dynamic>,
                doc.id,
              ))
          .toList();
    } catch (e) {
      return [];
    }
  }

  // Update detection
  Future<void> updateDetection(String detectionId, Map<String, dynamic> data) async {
    await _firestore.collection('detections').doc(detectionId).update(data);
  }

  // Delete detection
  Future<void> deleteDetection(String detectionId) async {
    await _firestore.collection('detections').doc(detectionId).delete();
  }

  // Get detection count for user
  Future<int> getUserDetectionCount(String userId) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection('detections')
          .where('userId', isEqualTo: userId)
          .get();
      return snapshot.docs.length;
    } catch (e) {
      return 0;
    }
  }

  // Stream of user detections (real-time updates)
  Stream<List<DetectionModel>> streamUserDetections(String userId) {
    return _firestore
        .collection('detections')
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => DetectionModel.fromMap(
                  doc.data(),
                  doc.id,
                ))
            .toList());
  }

  // ==================== ACTIVITY LOG OPERATIONS ====================

  // Create activity log (for admin tracking)
  Future<void> createActivityLog({
    required String adminId,
    required String action,
    required String targetTable,
  }) async {
    await _firestore.collection('activityLogs').add({
      'adminId': adminId,
      'action': action,
      'targetTable': targetTable,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }
}
