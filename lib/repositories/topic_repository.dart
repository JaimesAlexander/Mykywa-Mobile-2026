import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:mykywa_mobile/models/topic_model.dart';

class TopicRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference<TopicModel> get _topics =>
      _firestore.collection('topics').withConverter<TopicModel>(
            fromFirestore: (snapshot, _) =>
                TopicModel.fromJson(snapshot.data()!..['id'] = snapshot.id),
            toFirestore: (topic, _) => topic.toJson()..remove('id'),
          );

  // Get all topics
  Stream<List<TopicModel>> getTopics() {
    return _topics.snapshots().map((snapshot) =>
        snapshot.docs.map((doc) => doc.data()).toList());
  }
  
  // Basic CRUD...
}
