import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:mykywa_mobile/models/user_model.dart';

class UserRepository {
  final FirebaseFirestore _firestore;

  UserRepository({FirebaseFirestore? firestore}) 
      : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<UserModel> get _usersRef => 
      _firestore.collection('users').withConverter<UserModel>(
        fromFirestore: (snapshot, _) => UserModel.fromJson(snapshot.data()!..['uid'] = snapshot.id),
        toFirestore: (user, _) => user.toJson()..remove('uid'),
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

  // Get all experts
  Stream<List<UserModel>> getExperts() {
    return _usersRef
        .where('role', isEqualTo: 'expert')
        .snapshots()
        .map((s) => s.docs.map((d) => d.data()).toList());
  }

  // Get wallet balance for a user
  Future<double> getWalletBalance(String uid) async {
    final doc = await _usersRef.doc(uid).get();
    return doc.data()?.walletBalance ?? 0.0;
  }
}
