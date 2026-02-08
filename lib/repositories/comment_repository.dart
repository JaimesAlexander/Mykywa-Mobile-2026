import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:mykywa_mobile/models/comment_model.dart';
import 'package:mykywa_mobile/services/auth_service.dart';

class CommentRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference<CommentModel> get _comments =>
      _firestore.collection('comments').withConverter<CommentModel>(
            fromFirestore: (snapshot, _) =>
                CommentModel.fromJson(snapshot.data()!..['id'] = snapshot.id),
            toFirestore: (comment, _) => comment.toJson()..remove('id'),
          );

  Stream<List<CommentModel>> getCommentsForPost(String postId) {
    return _comments
        .where('postId', isEqualTo: postId)
        .orderBy('createdAt', descending: false)
        .snapshots()
        .map((s) => s.docs.map((d) => d.data()).toList());
  }

  Future<void> addComment(CommentModel comment) async {
    if (AuthService().currentUser == null) throw Exception('Unauthorized');
    await _comments.add(comment);
  }

  Future<void> deleteComment(String commentId) async {
    await _comments.doc(commentId).delete();
  }
}
