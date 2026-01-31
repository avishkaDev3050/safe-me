import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/diary_model.dart';

class DiaryController {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  String get _uid {
    final user = _auth.currentUser;
    if (user == null) throw Exception("User not logged in");
    return user.uid;
  }

  CollectionReference<Map<String, dynamic>> get _diaryRef {
    return _firestore.collection('users').doc(_uid).collection('diaries');
  }

  // ===================== CREATE =====================
  Future<String> addDiary(DiaryModel diary) async {
    try {
      final doc = await _diaryRef.add(diary.toJson());
      return doc.id;
    } catch (e) {
      throw Exception("Failed to add diary: $e");
    }
  }

  // ===================== READ (STREAM ALL) =====================
  Stream<List<DiaryModel>> streamDiaries() {
    return _diaryRef.orderBy('date', descending: true).snapshots().map((
      snapshot,
    ) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        return DiaryModel.fromJson(data).copyWith(
          diaryId: doc.id,
          title: data['title'] ?? '',
          description: data['description'] ?? '',
        );
      }).toList();
    });
  }

  // ===================== READ (ONCE) =====================
  Future<List<DiaryModel>> fetchDiaries() async {
    try {
      final snap = await _diaryRef.orderBy('date', descending: true).get();
      return snap.docs.map((doc) {
        final data = doc.data();
        return DiaryModel.fromJson(data).copyWith(
          diaryId: doc.id,
          title: data['title'] ?? '',
          description: data['description'] ?? '',
        );
      }).toList();
    } catch (e) {
      throw Exception("Failed to fetch diaries: $e");
    }
  }

  // ===================== UPDATE =====================
  Future<void> updateDiary({
    required String diaryId,
    required DiaryModel diary,
  }) async {
    try {
      await _diaryRef.doc(diaryId).update(diary.toJson());
    } catch (e) {
      throw Exception("Failed to update diary: $e");
    }
  }

  // ===================== DELETE =====================
  Future<void> deleteDiary(String diaryId) async {
    try {
      await _diaryRef.doc(diaryId).delete();
    } catch (e) {
      throw Exception("Failed to delete diary: $e");
    }
  }

  // ===================== GET ONE DIARY =====================
  Future<DiaryModel?> getDiaryById(String diaryId) async {
    try {
      final doc = await _diaryRef.doc(diaryId).get();
      if (!doc.exists) return null;
      final data = doc.data()!;
      return DiaryModel.fromJson(data).copyWith(
        diaryId: doc.id,
        title: data['title'] ?? '',
        description: data['description'] ?? '',
      );
    } catch (e) {
      throw Exception("Failed to get diary: $e");
    }
  }

  // ===================== PIN CHECK =====================
  bool verifyDiaryPinWithModel({
    required DiaryModel diary,
    required String enteredPin,
  }) {
    return diary.pin == enteredPin;
  }
}
