import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:mykywa_mobile/models/crop_model.dart';
import 'package:mykywa_mobile/services/auth_service.dart';

class CropRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference<CropModel> get _crops =>
      _firestore.collection('crops').withConverter<CropModel>(
            fromFirestore: (snapshot, _) =>
                CropModel.fromJson(snapshot.data()!..['id'] = snapshot.id),
            toFirestore: (crop, _) => crop.toJson()..remove('id'),
          );

  // Get all crops
  Stream<List<CropModel>> getCrops() {
    return _crops.orderBy('name').snapshots().map(
        (snapshot) => snapshot.docs.map((doc) => doc.data()).toList());
  }

  // Get crops by category
  Stream<List<CropModel>> getCropsByCategory(String category) {
    return _crops
        .where('category', isEqualTo: category)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => doc.data()).toList());
  }

  // Get all distinct categories
  Future<List<String>> getCategories() async {
    final snapshot = await _crops.get();
    final categories = snapshot.docs
        .map((doc) => doc.data().category)
        .where((c) => c.isNotEmpty)
        .toSet()
        .toList();
    categories.sort();
    return categories;
  }

  // Get a single crop
  Future<CropModel?> getCrop(String id) async {
    final doc = await _crops.doc(id).get();
    return doc.data();
  }

  // Add a new crop
  Future<DocumentReference<CropModel>> addCrop(CropModel crop) async {
    if (AuthService().currentUser == null) throw Exception("Unauthorized");
    return await _crops.add(crop);
  }

  // Update a crop
  Future<void> updateCrop(String id, Map<String, dynamic> data) async {
    if (AuthService().currentUser == null) throw Exception("Unauthorized");
    await _firestore.collection('crops').doc(id).update(data);
  }

  // Search crops by name
  Stream<List<CropModel>> searchCrops(String query) {
    final lower = query.toLowerCase();
    return getCrops().map((crops) => crops
        .where((c) =>
            c.name.toLowerCase().contains(lower) ||
            c.scientificName.toLowerCase().contains(lower) ||
            c.commonNames.any((n) => n.toLowerCase().contains(lower)))
        .toList());
  }
}
