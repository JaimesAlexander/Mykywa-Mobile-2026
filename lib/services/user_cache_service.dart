import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:mykywa_mobile/models/user_model.dart';

/// In-memory cache for UserModel lookups.
/// Batch-fetches users by UID list to avoid N+1 queries on the feed.
class UserCacheService {
  static final UserCacheService _instance = UserCacheService._();
  factory UserCacheService() => _instance;
  UserCacheService._();

  final Map<String, UserModel> _cache = {};
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Get a cached user, or null if not yet fetched.
  UserModel? get(String uid) => _cache[uid];

  /// Batch-fetch users by UIDs. Only fetches those not already cached.
  /// Firestore `whereIn` supports max 30 items per query.
  Future<void> fetchUsers(List<String> uids) async {
    final missing = uids.where((uid) => !_cache.containsKey(uid)).toSet().toList();
    if (missing.isEmpty) return;

    // Firestore whereIn limit is 30
    for (var i = 0; i < missing.length; i += 30) {
      final batch = missing.sublist(i, (i + 30).clamp(0, missing.length));
      final snapshot = await _firestore
          .collection('users')
          .where(FieldPath.documentId, whereIn: batch)
          .get();

      for (final doc in snapshot.docs) {
        final data = doc.data();
        data['uid'] = doc.id;
        _cache[doc.id] = UserModel.fromJson(data);
      }
    }
  }

  /// Clear the cache (e.g. on sign out).
  void clear() => _cache.clear();
}
