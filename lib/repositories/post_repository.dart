import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:mykywa_mobile/models/post_model.dart';
import 'package:mykywa_mobile/services/auth_service.dart';

class PostRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference<PostModel> get _posts =>
      _firestore.collection('posts').withConverter<PostModel>(
            fromFirestore: (snapshot, _) =>
                PostModel.fromJson(snapshot.data()!..['id'] = snapshot.id),
            toFirestore: (post, _) => post.toJson()..remove('id'),
          );

  // Get all posts (Global Feed)
  Stream<List<PostModel>> getGlobalFeed() {
    return _posts
        .orderBy('createdAt', descending: true)
        .limit(20)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => doc.data()).toList());
  }

  // Get posts for a specific topic
  Stream<List<PostModel>> getTopicFeed(String topicId) {
    return _posts
        .where('topicId', isEqualTo: topicId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => doc.data()).toList());
  }

  // Add a new post
  Future<void> addPost(PostModel post) async {
    if (AuthService().currentUser == null) throw Exception("Unauthorized");
    await _posts.add(post);
  }

  // Like a post (Transaction)
  Future<void> likePost(String postId) async {
    final user = AuthService().currentUser;
    if (user == null) return;

    final postRef = _posts.doc(postId);
    
    await _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(postRef);
      if (!snapshot.exists) return;

      // Simplistic like increment (In prod, keep a subcollection of 'likes' to prevent double liking)
      final newLikes = (snapshot.data()!.likes) + 1;
      transaction.update(postRef, {'likes': newLikes});
    });
  }
}
