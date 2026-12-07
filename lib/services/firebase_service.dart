import 'package:firebase_database/firebase_database.dart';

class FirebaseService {
  final DatabaseReference _database = FirebaseDatabase.instance.ref();

  Future<void> themDuLieu({
    required String bang,
    required String ma,
    required Map<String, dynamic> duLieu,
  }) async {
    await _database.child(bang).child(ma).set(duLieu);
  }

  Future<Map<dynamic, dynamic>?> layDuLieu({
    required String bang,
    required String ma,
  }) async {
    final snapshot = await _database.child(bang).child(ma).get();
    if (!snapshot.exists || snapshot.value is! Map) return null;
    return Map<dynamic, dynamic>.from(snapshot.value as Map);
  }

  Future<Map<dynamic, dynamic>?> layTatCaDuLieu(String bang) async {
    final snapshot = await _database.child(bang).get();
    if (!snapshot.exists || snapshot.value is! Map) return null;
    return Map<dynamic, dynamic>.from(snapshot.value as Map);
  }

  Future<void> capNhatDuLieu({
    required String bang,
    required String ma,
    required Map<String, dynamic> duLieu,
  }) async {
    await _database.child(bang).child(ma).update(duLieu);
  }

  Future<void> xoaDuLieu({
    required String bang,
    required String ma,
  }) async {
    await _database.child(bang).child(ma).remove();
  }

  Stream<DatabaseEvent> theoDoiDuLieu({
    required String bang,
    required String ma,
  }) {
    return _database.child(bang).child(ma).onValue;
  }

  Stream<DatabaseEvent> theoDoiBang(String bang) {
    return _database.child(bang).onValue;
  }
}
