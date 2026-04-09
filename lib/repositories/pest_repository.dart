import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:mykywa_mobile/models/pest_model.dart';
import 'package:mykywa_mobile/services/auth_service.dart';

class PestRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference<PestModel> get _pests =>
      _firestore.collection('pests').withConverter<PestModel>(
            fromFirestore: (snapshot, _) =>
                PestModel.fromJson(snapshot.data()!..['id'] = snapshot.id),
            toFirestore: (pest, _) => pest.toJson()..remove('id'),
          );

  // Get all pests
  Stream<List<PestModel>> getAllPests() {
    return _pests.orderBy('name').snapshots().map(
        (snapshot) => snapshot.docs.map((doc) => doc.data()).toList());
  }

  // Get pests for a specific crop
  Stream<List<PestModel>> getPestsForCrop(String cropId) {
    return _pests
        .where('associatedCropId', isEqualTo: cropId)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => doc.data()).toList());
  }

  // Get a single pest
  Future<PestModel?> getPest(String id) async {
    final doc = await _pests.doc(id).get();
    return doc.data();
  }

  // Add a new pest
  Future<DocumentReference<PestModel>> addPest(PestModel pest) async {
    if (AuthService().currentUser == null) throw Exception("Unauthorized");
    return await _pests.add(pest);
  }

  // Clone a pest to another crop
  Future<void> clonePestToCrop(String originalPestId, String targetCropId) async {
    final doc = await _pests.doc(originalPestId).get();
    if (!doc.exists) throw Exception("Original pest not found");

    final original = doc.data()!;
    final newPest = PestModel(
      id: '',
      name: original.name,
      scientificName: original.scientificName,
      description: original.description,
      imageUrl: original.imageUrl,
      associatedCropId: targetCropId,
      cloneFromId: originalPestId,
      symptoms: original.symptoms,
      treatment: original.treatment,
      prevention: original.prevention,
    );

    await addPest(newPest);
  }
}
