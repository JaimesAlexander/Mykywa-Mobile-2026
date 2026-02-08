import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:mykywa_mobile/models/transaction_model.dart';
import 'package:mykywa_mobile/services/auth_service.dart';

class TransactionRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference<TransactionModel> get _transactions =>
      _firestore.collection('transactions').withConverter<TransactionModel>(
            fromFirestore: (snapshot, _) =>
                TransactionModel.fromJson(snapshot.data()!..['id'] = snapshot.id),
            toFirestore: (t, _) => t.toJson()..remove('id'),
          );

  Stream<List<TransactionModel>> getUserTransactions(String userId) {
    return _transactions
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((s) => s.docs.map((d) => d.data()).toList());
  }

  Future<void> recordTransaction(TransactionModel transaction) async {
    if (AuthService().currentUser == null) throw Exception('Unauthorized');
    
    // Update wallet balance atomically
    final userRef = _firestore.collection('users').doc(transaction.userId);
    await _firestore.runTransaction((txn) async {
      final userDoc = await txn.get(userRef);
      if (!userDoc.exists) throw Exception('User not found');
      
      final currentBalance = (userDoc.data()?['walletBalance'] ?? 0.0) as double;
      final delta = transaction.type == TransactionType.credit 
          ? transaction.amount 
          : -transaction.amount;
      
      txn.update(userRef, {'walletBalance': currentBalance + delta});
      txn.set(_transactions.doc(), transaction);
    });
  }
}
