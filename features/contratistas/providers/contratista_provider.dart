// ===============================================================
// 💾 REPOSITORIO DE CONTRATISTAS (Firestore CRUD)
// ===============================================================

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/contratista_model.dart';

final firestoreProvider = Provider((_) => FirebaseFirestore.instance);

final contratistasProvider = StreamProvider<List<Contratista>>((ref) {
  final firestore = ref.watch(firestoreProvider);
  return firestore.collection('contratistas').snapshots().map(
        (snapshot) => snapshot.docs
        .map((doc) => Contratista.fromMap(doc.id, doc.data()))
        .toList(),
  );
});

final contratistaRepositoryProvider =
Provider((ref) => ContratistaRepository(ref.watch(firestoreProvider)));

class ContratistaRepository {
  final FirebaseFirestore firestore;

  ContratistaRepository(this.firestore);

  Future<void> agregarContratista(Contratista c) async {
    await firestore.collection('contratistas').add(c.toMap());
  }

  Future<void> actualizarContratista(Contratista c) async {
    await firestore.collection('contratistas').doc(c.id).update(c.toMap());
  }
}
