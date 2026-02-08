import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:mykywa_mobile/models/user_model.dart';

class UserRepository {
  final FirebaseFirestore _firestore;

  UserRepository({FirebaseFirestore? firestore}) 
      : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<UserModel> get _usersRef => 
      _firestore.collection('users').withConverter<UserModel>(
        fromFirestore: (snapshot, _) => UserModel.fromJson(snapshot.data()!),
        toFirestore: (user, _) => user.toJson(),
      );

  Future<void> createUser(UserModel user) async {
    await _usersRef.doc(user.uid).set(user);
  }

  Future<UserModel?> getUser(String uid) async {
    final doc = await _usersRef.doc(uid).get();
    return doc.data();
  }

  Future<void> updateUser(UserModel user) async {
    await _usersRef.doc(user.uid).set(user, SetOptions(merge: true));
  }
}
