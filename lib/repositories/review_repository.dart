import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:mykywa_mobile/models/review_model.dart';
import 'package:mykywa_mobile/services/auth_service.dart';

class ReviewRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference<ReviewModel> get _reviews =>
      _firestore.collection('reviews').withConverter<ReviewModel>(
            fromFirestore: (snapshot, _) =>
                ReviewModel.fromJson(snapshot.data()!..['id'] = snapshot.id),
            toFirestore: (r, _) => r.toJson()..remove('id'),
          );

  Stream<List<ReviewModel>> getReviewsForTarget(String targetId) {
    return _reviews
        .where('targetId', isEqualTo: targetId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((s) => s.docs.map((d) => d.data()).toList());
  }

  Future<double> getAverageRating(String targetId) async {
    final snapshot = await _reviews.where('targetId', isEqualTo: targetId).get();
    if (snapshot.docs.isEmpty) return 0.0;
    final sum = snapshot.docs.map((d) => d.data().rating).reduce((a, b) => a + b);
    return sum / snapshot.docs.length;
  }

  Future<void> addReview(ReviewModel review) async {
    if (AuthService().currentUser == null) throw Exception('Unauthorized');
    await _reviews.add(review);
  }
}
