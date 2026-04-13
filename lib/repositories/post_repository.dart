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

  // ── Feeds ──────────────────────────────────────────────────

  Stream<List<PostModel>> getGlobalFeed() {
    return _posts
        .orderBy('createdAt', descending: true)
        .limit(50)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => doc.data()).toList());
  }

  Stream<List<PostModel>> getTopicFeed(String topicId) {
    return _posts
        .where('topicId', isEqualTo: topicId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => doc.data()).toList());
  }

  // ── Create ─────────────────────────────────────────────────

  Future<void> addPost(PostModel post) async {
    if (AuthService().currentUser == null) throw Exception('Unauthorized');
    await _posts.add(post);
  }

  // ── Likes (subcollection pattern) ──────────────────────────

  /// Toggle like: if already liked, unlike. If not liked, like.
  Future<void> toggleLike(String postId) async {
    final user = AuthService().currentUser;
    if (user == null) return;

    final likeRef = _firestore
        .collection('posts')
        .doc(postId)
        .collection('likes')
        .doc(user.uid);

    final postRef = _firestore.collection('posts').doc(postId);

    await _firestore.runTransaction((tx) async {
      final likeSnap = await tx.get(likeRef);
      final postSnap = await tx.get(postRef);
      if (!postSnap.exists) return;

      final currentLikes = (postSnap.data()?['likes'] as int?) ?? 0;

      if (likeSnap.exists) {
        // Unlike
        tx.delete(likeRef);
        tx.update(postRef, {'likes': (currentLikes - 1).clamp(0, 999999)});
      } else {
        // Like
        tx.set(likeRef, {'createdAt': FieldValue.serverTimestamp()});
        tx.update(postRef, {'likes': currentLikes + 1});
      }
    });
  }

  /// Stream whether current user has liked a post.
  Stream<bool> hasLiked(String postId) {
    final user = AuthService().currentUser;
    if (user == null) return Stream.value(false);

    return _firestore
        .collection('posts')
        .doc(postId)
        .collection('likes')
        .doc(user.uid)
        .snapshots()
        .map((snap) => snap.exists);
  }

  // ── Reactions (subcollection pattern) ──────────────────────

  /// Available reaction types.
  static const reactionTypes = ['fire', 'heart', 'thumbsUp', 'laughing'];

  /// Toggle a specific reaction type on a post.
  Future<void> toggleReaction(String postId, String reactionType) async {
    final user = AuthService().currentUser;
    if (user == null) return;

    final reactionRef = _firestore
        .collection('posts')
        .doc(postId)
        .collection('reactions')
        .doc('${user.uid}_$reactionType');

    final postRef = _firestore.collection('posts').doc(postId);

    await _firestore.runTransaction((tx) async {
      final reactionSnap = await tx.get(reactionRef);
      final postSnap = await tx.get(postRef);
      if (!postSnap.exists) return;

      final reactions =
          Map<String, dynamic>.from(postSnap.data()?['reactions'] ?? {});
      final current = (reactions[reactionType] as int?) ?? 0;

      if (reactionSnap.exists) {
        tx.delete(reactionRef);
        reactions[reactionType] = (current - 1).clamp(0, 999999);
      } else {
        tx.set(reactionRef, {
          'type': reactionType,
          'userId': user.uid,
          'createdAt': FieldValue.serverTimestamp(),
        });
        reactions[reactionType] = current + 1;
      }
      tx.update(postRef, {'reactions': reactions});
    });
  }

  /// Stream whether current user has a specific reaction on a post.
  Stream<String?> activeReaction(String postId) {
    final user = AuthService().currentUser;
    if (user == null) return Stream.value(null);

    return _firestore
        .collection('posts')
        .doc(postId)
        .collection('reactions')
        .where('userId', isEqualTo: user.uid)
        .limit(1)
        .snapshots()
        .map((snap) {
      if (snap.docs.isEmpty) return null;
      return snap.docs.first.data()['type'] as String?;
    });
  }

  // ── Comments ───────────────────────────────────────────────

  /// Increment comment count atomically.
  Future<void> incrementCommentCount(String postId) async {
    await _firestore
        .collection('posts')
        .doc(postId)
        .update({'commentCount': FieldValue.increment(1)});
  }

  // ── Share / Repost ─────────────────────────────────────────

  /// Create a repost and increment the original post's shareCount.
  Future<void> sharePost(String originalPostId, String content) async {
    final user = AuthService().currentUser;
    if (user == null) throw Exception('Unauthorized');

    final repost = PostModel(
      id: '',
      authorId: user.uid,
      content: content,
      sharedPostId: originalPostId,
      createdAt: DateTime.now(),
    );

    final batch = _firestore.batch();

    // Create repost
    final newDocRef = _posts.doc();
    batch.set(newDocRef, repost);

    // Increment original share count
    final originalRef = _firestore.collection('posts').doc(originalPostId);
    batch.update(originalRef, {'shareCount': FieldValue.increment(1)});

    await batch.commit();
  }

  // ── Single post ────────────────────────────────────────────

  Stream<PostModel?> getPost(String postId) {
    return _posts.doc(postId).snapshots().map((snap) => snap.data());
  }

  // ── Delete ─────────────────────────────────────────────────

  Future<void> deletePost(String postId) async {
    final user = AuthService().currentUser;
    if (user == null) throw Exception('Unauthorized');
    await _posts.doc(postId).delete();
  }
}
