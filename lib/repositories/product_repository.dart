import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:mykywa_mobile/models/product_model.dart';
import 'package:mykywa_mobile/services/auth_service.dart';

class ProductRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference<ProductModel> get _products =>
      _firestore.collection('products').withConverter<ProductModel>(
            fromFirestore: (snapshot, _) =>
                ProductModel.fromJson(snapshot.data()!..['id'] = snapshot.id),
            toFirestore: (product, _) => product.toJson()..remove('id'),
          );

  // Get global marketplace feed
  Stream<List<ProductModel>> getGlobalFeed() {
    return _products
        .orderBy('createdAt', descending: true)
        .limit(50)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => doc.data()).toList());
  }

  // Get products by a specific user (for User Page)
  Stream<List<ProductModel>> getUserProducts(String userId) {
    return _products
        .where('sellerId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => doc.data()).toList());
  }

  // Create a product listing
  Future<void> createProduct(ProductModel product) async {
    final user = AuthService().currentUser;
    if (user == null) throw Exception("Must be logged in to sell");
    
    // Safety check: ensure the sellerId matches current user
    if (product.sellerId != user.uid) throw Exception("Identity mismatch");

    await _products.add(product);
  }
}
