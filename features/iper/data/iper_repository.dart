import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:sst_management/features/iper/data/iper_model.dart';

class IPERRepository {
  final _firestore = FirebaseFirestore.instance;

  Future<void> saveIper(IPER iper) async {
    await _firestore.collection('iper').add(iper.toMap());
  }

  Future<List<IPER>> getIperList(String empresaId) async {
    final snapshot = await _firestore
        .collection('iper')
        .where('empresa', isEqualTo: empresaId)
        .get();
    return snapshot.docs.map((d) => IPER.fromMap(d.data())).toList();
  }
}
