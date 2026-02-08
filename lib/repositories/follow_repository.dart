import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:mykywa_mobile/models/follow_model.dart';
import 'package:mykywa_mobile/services/auth_service.dart';

class FollowRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference<FollowModel> get _follows =>
      _firestore.collection('follows').withConverter<FollowModel>(
            fromFirestore: (snapshot, _) =>
                FollowModel.fromJson(snapshot.data()!..['id'] = snapshot.id),
            toFirestore: (f, _) => f.toJson()..remove('id'),
          );

  // Check if user A follows user B
  Future<bool> isFollowing(String followerId, String followingId) async {
    final snapshot = await _follows
        .where('followerId', isEqualTo: followerId)
        .where('followingId', isEqualTo: followingId)
        .limit(1)
        .get();
    return snapshot.docs.isNotEmpty;
  }

  // Follow a user
  Future<void> follow(String followingId) async {
    final user = AuthService().currentUser;
    if (user == null) throw Exception('Unauthorized');
    
    final follow = FollowModel(
      id: '',
      followerId: user.uid,
      followingId: followingId,
      createdAt: DateTime.now(),
    );
    await _follows.add(follow);
  }

  // Unfollow a user
  Future<void> unfollow(String followingId) async {
    final user = AuthService().currentUser;
    if (user == null) throw Exception('Unauthorized');
    
    final snapshot = await _follows
        .where('followerId', isEqualTo: user.uid)
        .where('followingId', isEqualTo: followingId)
        .get();
    
    for (final doc in snapshot.docs) {
      await doc.reference.delete();
    }
  }

  // Get followers count
  Future<int> getFollowersCount(String userId) async {
    final snapshot = await _follows.where('followingId', isEqualTo: userId).count().get();
    return snapshot.count ?? 0;
  }

  // Get following count
  Future<int> getFollowingCount(String userId) async {
    final snapshot = await _follows.where('followerId', isEqualTo: userId).count().get();
    return snapshot.count ?? 0;
  }
}
