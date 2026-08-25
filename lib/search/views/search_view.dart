import 'package:chat_app/chats/models/chat_last_message_model.dart';
import 'package:chat_app/chats/views/chat_messeges.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class SearchView extends StatefulWidget {
  const SearchView({super.key});
  static const routeName = 'SearchView';

  @override
  State<SearchView> createState() => _SearchViewState();
}

class _SearchViewState extends State<SearchView> {
  final TextEditingController searchController = TextEditingController();
  String searchQuery = '';

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final String currentUserId = FirebaseAuth.instance.currentUser?.uid ?? '';

    return Scaffold(
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance.collection('users').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: Colors.purple),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Text('Error loading users: ${snapshot.error}'),
            );
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text(
                'No users registered yet!',
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            );
          }

          // Filter out current logged in user and apply search query
          final allUsers = snapshot.data!.docs.where((doc) {
            final data = doc.data();
            final uid = data['uid'] ?? doc.id;
            final name = (data['name'] ?? '').toString().toLowerCase();
            final email = (data['email'] ?? '').toString().toLowerCase();

            final matchesSearch = searchQuery.isEmpty ||
                name.contains(searchQuery.toLowerCase()) ||
                email.contains(searchQuery.toLowerCase());

            return uid != currentUserId && matchesSearch;
          }).toList();

          if (allUsers.isEmpty) {
            return const Center(
              child: Text(
                'No matching friends found!',
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemCount: allUsers.length,
            separatorBuilder: (context, index) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final userDoc = allUsers[index];
              final userData = userDoc.data();

              final String uid = userData['uid'] ?? userDoc.id;
              final String name = (userData['name'] != null && userData['name'].toString().isNotEmpty)
                  ? userData['name']
                  : 'User';
              final String email = userData['email'] ?? '';
              final String? imageUrl = userData['image'];

              final ImageProvider avatarImage =
                  (imageUrl != null && imageUrl.isNotEmpty && imageUrl.startsWith('http'))
                      ? NetworkImage(imageUrl)
                      : const AssetImage('assets/images/no-Profile.jpg') as ImageProvider;

              return ListTile(
                leading: CircleAvatar(
                  radius: 25,
                  backgroundImage: avatarImage,
                ),
                title: Text(
                  name,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                subtitle: Text(
                  email,
                  style: TextStyle(color: Colors.grey.shade600),
                ),
                trailing: const Icon(Icons.chat_bubble_outline, color: Colors.purple),
                onTap: () {
                  Navigator.pushNamed(
                    context,
                    ChatMesseges.routeName,
                    arguments: ChatLastMessageModel(
                      uid: uid,
                      name: name,
                      image: imageUrl ?? '',
                      lastMessage: '',
                      time: '',
                      isread: true,
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}