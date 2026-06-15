import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../models/prayer_times_model.dart';
import '../../models/location_model.dart';

abstract class FirebaseDataSource {
  Future<void> syncPrayerTimes(PrayerTimesModel times);
  Future<void> syncLocation(LocationModel location);
  Future<void> saveUserPreference(String key, dynamic value);
  Future<Map<String, dynamic>?> loadUserPreferences();
}

class FirebaseDataSourceImpl implements FirebaseDataSource {
  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  FirebaseDataSourceImpl({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  String get _userId => _auth.currentUser?.uid ?? 'anonymous';

  @override
  Future<void> syncPrayerTimes(PrayerTimesModel times) async {
    final user = _auth.currentUser;
    if (user == null) return;
    await _firestore
        .collection('users')
        .doc(user.uid)
        .collection('prayer_times')
        .doc(DateTime.now().toIso8601String().substring(0, 10))
        .set(times.toJson());
  }

  @override
  Future<void> syncLocation(LocationModel location) async {
    final user = _auth.currentUser;
    if (user == null) return;
    await _firestore
        .collection('users')
        .doc(user.uid)
        .update({'last_location': location.toJson()});
  }

  @override
  Future<void> saveUserPreference(String key, dynamic value) async {
    await _firestore
        .collection('users')
        .doc(_userId)
        .collection('preferences')
        .doc(key)
        .set({'value': value});
  }

  @override
  Future<Map<String, dynamic>?> loadUserPreferences() async {
    final snapshot = await _firestore
        .collection('users')
        .doc(_userId)
        .collection('preferences')
        .get();
    if (snapshot.docs.isEmpty) return null;
    return {for (var doc in snapshot.docs) doc.id: doc.data()['value']};
  }
}
