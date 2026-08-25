import 'package:chat_app/chats/cubit/presence_cubit.dart';
import 'package:chat_app/chats/models/chat_last_message_model.dart';
import 'package:chat_app/chats/views/chat_messeges.dart';
import 'package:chat_app/chats/widgets/custom_list_tile.dart';
import 'package:chat_app/utils/screen_size.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ChatsView extends StatefulWidget {
  const ChatsView({super.key,  this.searchQuery = ''});
  static const routeName = 'ChatsView';
  final String searchQuery;

  @override
  State<ChatsView> createState() => _ChatsViewState();
}

class _ChatsViewState extends State<ChatsView> with AutomaticKeepAliveClientMixin{
  
  @override
  bool get wantKeepAlive => true;
  
  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.only(
            left: ScreenSize.width * .005,
            right: ScreenSize.width * .005,
          ),
          child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: FirebaseFirestore.instance.collection('chats').snapshots(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(
                  child: CircularProgressIndicator(color: Colors.purple),
                );
              }

              if (snapshot.hasError) {
                return Center(
                  child: Text('Error loading chats: ${snapshot.error}'),
                );
              }

              if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                return const Center(
                  child: Text(
                    'No chats yet!!',
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                );
              }

              final List<QueryDocumentSnapshot<Map<String, dynamic>>> chatDocs =
                  snapshot.data!.docs;
               
              final filteredDocs = chatDocs.where((doc){
                final Map<String, dynamic> data = doc.data();
                final String chatName = (data['name'] ?? '').toString().toLowerCase();
                return chatName.contains(widget.searchQuery.toLowerCase());
              }).toList();   

              final List<String> realUserIds = filteredDocs.map((doc) => doc.id).toList();
              context.read<PresenceCubit>().monitorUsers(realUserIds);

              if(filteredDocs.isEmpty){
                return Center(child: Text('No chat results found!!'));
              }
              return ListView.separated(
                separatorBuilder: (context, index) =>
                    SizedBox(height: ScreenSize.height * .005),
                itemCount: filteredDocs.length,
                itemBuilder: (context, index) {
                  final Map<String, dynamic> data = filteredDocs[index].data();
                  final ChatLastMessageModel chatLastMessage =
                      ChatLastMessageModel(
                    uid: data['uid'] ?? filteredDocs[index].id,
                    name: data['name'] ?? '',
                    image: data['image'] ?? '',
                    lastMessage: data['lastMessage'] ?? '',
                    time: data['time'] ?? '',
                    isread: data['isread'] ?? false,
                  );

                  return CustomListTile(
                    chatLastMessage: chatLastMessage,
                    onTap: () {
                      Navigator.pushNamed(
                        context,
                        ChatMesseges.routeName,
                        arguments: chatLastMessage,
                      );
                    },
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}
