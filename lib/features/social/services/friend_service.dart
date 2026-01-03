import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:sync_wallet/features/auth/models/user_model.dart';
import 'package:uuid/uuid.dart';

class FriendService {
  final FirebaseFirestore _firestore;

  FriendService({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  Future<List<UserModel>> searchUsers(String query, String currentUid) async {
    if (query.isEmpty) return [];

    try {
      // Search by username (lowercase)
      final snapshot = await _firestore
          .collection('users')
          .where('username', isEqualTo: query.toLowerCase())
          .get();

      return snapshot.docs
          .map((doc) => UserModel.fromJson(doc.data()))
          .where((user) => user.uid != currentUid) // Filter out self
          .toList();
    } catch (e) {
      // Index error catch: If index is needed, Firestore throws error.
      // We can propagate it or return empty.
      rethrow;
    }
  }

  Future<void> sendFriendRequest(String currentUid, String toUid) async {
    if (currentUid == toUid) throw Exception("Cannot add yourself");

    // Check if already friends
    final userDoc = await _firestore.collection('users').doc(currentUid).get();
    final friends = List<String>.from(userDoc.data()?['friends'] ?? []);
    if (friends.contains(toUid)) throw Exception("Already friends");

    // Check if request exists
    final query = await _firestore
        .collection('friend_requests')
        .where('fromUid', isEqualTo: currentUid)
        .where('toUid', isEqualTo: toUid)
        .where('status', isEqualTo: 'pending')
        .get();

    if (query.docs.isNotEmpty) throw Exception("Request already sent");

    final id = const Uuid().v4();
    await _firestore.collection('friend_requests').doc(id).set({
      'id': id,
      'fromUid': currentUid,
      'toUid': toUid,
      'status': 'pending',
      'timestamp': FieldValue.serverTimestamp(),
    });
  }

  Stream<List<Map<String, dynamic>>> getIncomingRequests(String currentUid) {
    return _firestore
        .collection('friend_requests')
        .where('toUid', isEqualTo: currentUid)
        .where('status', isEqualTo: 'pending')
        .snapshots()
        .asyncMap((snapshot) async {
          final List<Map<String, dynamic>> requests = [];
          for (var doc in snapshot.docs) {
            final data = doc.data();
            final fromUserDoc = await _firestore
                .collection('users')
                .doc(data['fromUid'])
                .get();
            if (fromUserDoc.exists) {
              final userData = fromUserDoc.data()!;
              requests.add({
                ...data,
                'senderName': userData['displayName'],
                'senderEmail': userData['email'],
              });
            }
          }
          return requests;
        });
  }

  // Custom helper for manual asyncMap since stream transform is tricky in basic dart without rxdart
  // Simplified version: just return the requests, fetch details in UI or separate future
  Stream<QuerySnapshot> getRequestsStream(String currentUid) {
    return _firestore
        .collection('friend_requests')
        .where('toUid', isEqualTo: currentUid)
        .where('status', isEqualTo: 'pending')
        .snapshots();
  }

  Future<UserModel?> getUser(String uid) async {
    final doc = await _firestore.collection('users').doc(uid).get();
    if (doc.exists) return UserModel.fromJson(doc.data()!);
    return null;
  }

  Future<void> acceptRequest(
    String requestId,
    String fromUid,
    String toUid,
  ) async {
    final batch = _firestore.batch();

    // Update request status
    final requestRef = _firestore.collection('friend_requests').doc(requestId);
    batch.update(requestRef, {'status': 'accepted'});

    // Add to friends lists (bidirectional)
    final fromUserRef = _firestore.collection('users').doc(fromUid);
    final toUserRef = _firestore.collection('users').doc(toUid);

    batch.update(fromUserRef, {
      'friends': FieldValue.arrayUnion([toUid]),
    });
    batch.update(toUserRef, {
      'friends': FieldValue.arrayUnion([fromUid]),
    });

    await batch.commit();
  }

  Future<List<UserModel>> getFriends(String currentUid) async {
    final doc = await _firestore.collection('users').doc(currentUid).get();
    if (!doc.exists) return [];

    final friendUids = List<String>.from(doc.data()?['friends'] ?? []);
    if (friendUids.isEmpty) return [];

    // Firestore 'in' query supports up to 10/30 items. For large lists, parallel gets are needed.
    final chunks = <List<String>>[];
    for (var i = 0; i < friendUids.length; i += 10) {
      chunks.add(
        friendUids.sublist(
          i,
          i + 10 > friendUids.length ? friendUids.length : i + 10,
        ),
      );
    }

    // Parallel fetching using Future.wait
    final futures = chunks.map(
      (chunk) => _firestore
          .collection('users')
          .where(FieldPath.documentId, whereIn: chunk)
          .get(),
    );

    final snapshots = await Future.wait(futures);

    final friends = <UserModel>[];
    for (var snapshot in snapshots) {
      friends.addAll(snapshot.docs.map((d) => UserModel.fromJson(d.data())));
    }

    return friends;
  }
}
