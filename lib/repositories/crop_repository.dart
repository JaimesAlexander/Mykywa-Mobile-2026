import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:mykywa_mobile/models/crop_model.dart';
import 'package:mykywa_mobile/services/auth_service.dart';

class CropRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Collection Reference with Converter
  CollectionReference<CropModel> get _crops =>
      _firestore.collection('crops').withConverter<CropModel>(
            fromFirestore: (snapshot, _) =>
                CropModel.fromJson(snapshot.data()!..['id'] = snapshot.id),
            toFirestore: (crop, _) => crop.toJson()..remove('id'),
          );

  // Get all crops (for the "All Crops" view)
  Stream<List<CropModel>> getCrops() {
    return _crops.snapshots().map((snapshot) =>
        snapshot.docs.map((doc) => doc.data()).toList());
  }

  // Get a single crop
  Future<CropModel?> getCrop(String id) async {
    final doc = await _crops.doc(id).get();
    return doc.data();
  }

  // Add a new crop (Admin or specific implementation)
  Future<void> addCrop(CropModel crop) async {
    // Basic auth check
    if (AuthService().currentUser == null) throw Exception("Unauthorized");
    await _crops.add(crop);
  }
}
