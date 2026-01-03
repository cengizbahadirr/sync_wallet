import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sync_wallet/features/auth/models/user_model.dart';
import 'package:sync_wallet/features/core/constants/app_strings.dart';
import 'package:sync_wallet/features/social/services/friend_service.dart';
import 'package:sync_wallet/features/social/views/friend_detail_view.dart';

class FriendsView extends StatefulWidget {
  const FriendsView({super.key});

  @override
  State<FriendsView> createState() => _FriendsViewState();
}

class _FriendsViewState extends State<FriendsView>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  List<UserModel> _searchResults = [];
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _search() async {
    if (_searchController.text.isEmpty) {
      return;
    }
    setState(() => _isSearching = true);
    final myUid = FirebaseAuth.instance.currentUser!.uid;
    try {
      final results = await context.read<FriendService>().searchUsers(
        _searchController.text,
        myUid,
      );
      if (!mounted) return;
      setState(() => _searchResults = results);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${AppStrings.errorOccurred}: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _isSearching = false);
      }
    }
  }

  void _sendRequest(String toUid) async {
    try {
      final myUid = FirebaseAuth.instance.currentUser!.uid;
      await context.read<FriendService>().sendFriendRequest(myUid, toUid);
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text(AppStrings.requestSent)));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${AppStrings.errorOccurred}: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final myUid = FirebaseAuth.instance.currentUser!.uid;
    final friendService = context.read<FriendService>();

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.friends),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: AppStrings.myFriends),
            Tab(text: AppStrings.friendRequests),
            Tab(text: AppStrings.search),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // 1. Arkadaşlarım
          FutureBuilder<List<UserModel>>(
            future: friendService.getFriends(myUid),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return Center(
                  child: Text('${AppStrings.errorOccurred}: ${snapshot.error}'),
                );
              }
              final friends = snapshot.data ?? [];
              if (friends.isEmpty) {
                return Center(child: Text(AppStrings.noFriendsSubtitle));
              }

              return ListView.builder(
                itemCount: friends.length,
                itemBuilder: (context, index) {
                  final friend = friends[index];
                  return ListTile(
                    leading: CircleAvatar(child: Text(friend.displayName[0])),
                    title: Text(friend.displayName),
                    subtitle: Text(friend.email),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => FriendDetailView(friend: friend),
                      ),
                    ),
                  );
                },
              );
            },
          ),

          // 2. Arkadaşlık İstekleri
          StreamBuilder<QuerySnapshot>(
            stream: friendService.getRequestsStream(myUid),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              final docs = snapshot.data!.docs;
              if (docs.isEmpty) {
                return Center(child: Text(AppStrings.noRequestsSubtitle));
              }

              return ListView.builder(
                itemCount: docs.length,
                itemBuilder: (context, index) {
                  final req = docs[index].data() as Map<String, dynamic>;
                  final reqId = docs[index].id;
                  final fromUid = req['fromUid'];

                  return FutureBuilder<UserModel?>(
                    future: friendService.getUser(fromUid),
                    builder: (context, userSnap) {
                      if (!userSnap.hasData) {
                        return ListTile(title: Text(AppStrings.loading));
                      }
                      final user = userSnap.data!;
                      return ListTile(
                        title: Text(
                          '${user.displayName} ${AppStrings.wantsToBeFriends}',
                        ),
                        subtitle: Text(user.email),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(
                                Icons.check,
                                color: Colors.green,
                              ),
                              onPressed: () => friendService.acceptRequest(
                                reqId,
                                fromUid,
                                myUid,
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.close, color: Colors.red),
                              onPressed: () {
                                /* Reddetme mantığı */
                              },
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
              );
            },
          ),

          // 3. Arama
          Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _searchController,
                        decoration: const InputDecoration(
                          hintText: AppStrings.searchByUsername,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.search),
                      onPressed: _search,
                    ),
                  ],
                ),
              ),
              if (_isSearching) const LinearProgressIndicator(),
              Expanded(
                child: ListView.builder(
                  itemCount: _searchResults.length,
                  itemBuilder: (context, index) {
                    final user = _searchResults[index];
                    return ListTile(
                      title: Text(user.displayName),
                      subtitle: Text(user.email),
                      trailing: IconButton(
                        icon: const Icon(Icons.person_add),
                        onPressed: () => _sendRequest(user.uid),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
