import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:mykywa_mobile/models/user_model.dart';
import 'package:mykywa_mobile/models/post_model.dart';
import 'package:mykywa_mobile/models/product_model.dart';
import 'package:mykywa_mobile/services/auth_service.dart';

class ProfileRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference<UserModel> get _users =>
      _firestore.collection('users').withConverter<UserModel>(
            fromFirestore: (snapshot, _) =>
                UserModel.fromJson(snapshot.data()!..['uid'] = snapshot.id),
            toFirestore: (user, _) => user.toJson()..remove('uid'),
          );

  CollectionReference<PostModel> get _posts =>
      _firestore.collection('posts').withConverter<PostModel>(
            fromFirestore: (snapshot, _) =>
                PostModel.fromJson(snapshot.data()!..['id'] = snapshot.id),
            toFirestore: (post, _) => post.toJson()..remove('id'),
          );

  CollectionReference<ProductModel> get _products =>
      _firestore.collection('products').withConverter<ProductModel>(
            fromFirestore: (snapshot, _) =>
                ProductModel.fromJson(snapshot.data()!..['id'] = snapshot.id),
            toFirestore: (product, _) => product.toJson()..remove('id'),
          );

  // Real-time user profile stream
  Stream<UserModel?> getUserStream(String uid) {
    return _users.doc(uid).snapshots().map((doc) => doc.data());
  }

  // Real-time posts by user
  Stream<List<PostModel>> getUserPosts(String uid) {
    return _posts
        .where('authorId', isEqualTo: uid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((s) => s.docs.map((d) => d.data()).toList());
  }

  // Real-time products by user
  Stream<List<ProductModel>> getUserProducts(String uid) {
    return _products
        .where('sellerId', isEqualTo: uid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((s) => s.docs.map((d) => d.data()).toList());
  }

  // Post count stream
  Stream<int> getUserPostCount(String uid) {
    return _posts
        .where('authorId', isEqualTo: uid)
        .snapshots()
        .map((s) => s.docs.length);
  }

  // Product count stream
  Stream<int> getUserProductCount(String uid) {
    return _products
        .where('sellerId', isEqualTo: uid)
        .snapshots()
        .map((s) => s.docs.length);
  }

  // Followers count stream
  Stream<int> getFollowersCount(String uid) {
    return _firestore
        .collection('follows')
        .where('followingId', isEqualTo: uid)
        .snapshots()
        .map((s) => s.docs.length);
  }

  // Following count stream
  Stream<int> getFollowingCount(String uid) {
    return _firestore
        .collection('follows')
        .where('followerId', isEqualTo: uid)
        .snapshots()
        .map((s) => s.docs.length);
  }

  // Check if current user follows target
  Stream<bool> isFollowing(String targetUid) {
    final currentUid = AuthService().currentUser?.uid;
    if (currentUid == null) return Stream.value(false);
    return _firestore
        .collection('follows')
        .where('followerId', isEqualTo: currentUid)
        .where('followingId', isEqualTo: targetUid)
        .snapshots()
        .map((s) => s.docs.isNotEmpty);
  }

  // Update profile fields
  Future<void> updateProfile(String uid, Map<String, dynamic> data) async {
    await _firestore.collection('users').doc(uid).update(data);
  }

  // Update profile photo URL
  Future<void> updatePhotoURL(String uid, String url) async {
    await _firestore.collection('users').doc(uid).update({'photoURL': url});
  }

  // Update cover photo URL
  Future<void> updateCoverURL(String uid, String url) async {
    await _firestore.collection('users').doc(uid).update({'coverURL': url});
  }
}
