import 'package:chat_app/chats/models/chat_last_message_model.dart';
import 'package:chat_app/chats/widgets/received_message.dart';
import 'package:chat_app/chats/widgets/sent_message.dart';
import 'package:chat_app/chats/widgets/text_field_container.dart';
import 'package:chat_app/repositories/chat_repo/chat_repository.dart';
import 'package:chat_app/utils/screen_size.dart';
import 'package:chat_app/widgets/custom_divider_row.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class ChatMesseges extends StatefulWidget {
 const  ChatMesseges({super.key});
static const routeName = 'ChatMesseges';


  @override
  State<ChatMesseges> createState() => _ChatMessegesState();
}

class _ChatMessegesState extends State<ChatMesseges> {
TextEditingController controller = TextEditingController();
final FirebaseAuth auth = FirebaseAuth.instance;

  @override
  void dispose(){
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final chatLastMessage = ModalRoute.of(context)!.settings.arguments! as ChatLastMessageModel;
    final String currentUserId = auth.currentUser?.uid ?? '';

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.only(bottomLeft: Radius.circular(20),bottomRight: Radius.circular(20))),
        toolbarHeight: 100,
        actionsPadding: EdgeInsets.all(20),
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        shadowColor: Colors.black,
        elevation: 4,
        title:Row(
        children: [
         CircleAvatar(
          radius: ScreenSize.width / 15,
         backgroundImage:chatLastMessage.image.startsWith('http')? NetworkImage(chatLastMessage.image):AssetImage('assets/images/no-Profile.jpg') as ImageProvider),
         SizedBox(width:ScreenSize.width / 20),
         Column(crossAxisAlignment: .start,
          children: [
          Text(chatLastMessage.name,style: Theme.of(context).textTheme.headlineSmall),
          Text('online',style: Theme.of(context).textTheme.bodyMedium),
           ],),
           ],
           ),
           actions: [Icon(Icons.videocam_outlined,size: 40),
           SizedBox(width: ScreenSize.width*.018),
           Icon(Icons.phone_outlined,size: 35)]        

      ),
      body: StreamBuilder<QuerySnapshot<Map<String,dynamic>>>(
        stream: FirebaseFirestore.instance.collection('chats').doc(chatLastMessage.uid).collection('messages').orderBy('createdAt',descending: true).snapshots(),
        builder: (context, snapshot){
          if(snapshot.connectionState == ConnectionState.waiting){
            return Center(child: CircularProgressIndicator());
          }
          if(!snapshot.hasData || snapshot.data!.docs.isEmpty){
            return Center(child: Text('No messages yet!!'));
          }
          final List<QueryDocumentSnapshot<Map<String,dynamic>>> messageDocs = snapshot.data!.docs;
          return ListView.builder(
            reverse: true,
            padding: EdgeInsets.all(12),
            itemCount: messageDocs.length,
            itemBuilder: ((context, index) {
              final Map<String,dynamic> data = messageDocs[index].data();
              final bool isMe = data['senderId'] == currentUserId;

              if(index == messageDocs.length - 1){
                final dynamic rawTimestamp = data['createdAt'];

          return Column(crossAxisAlignment: .stretch,
          children: [
            CustomDividerRow(text: formatChatDividerDate(rawTimestamp)),
            SizedBox(height: 40),
            isMe ? SentMessage(text: data['text'], time: data['time']) : ReceivedMessage(text: data['text'], time: data['time'])
          ]
          );
              }
            return Padding(
             padding: const EdgeInsets.symmetric(vertical: 5),
             child: isMe ?  SentMessage(text: data['text'], time: data['time']) :  ReceivedMessage(text: data['text'], time: data['time']),
             );    
            })
            );
        }
        ),

     bottomNavigationBar: TextFieldContainer(controller: controller,send: () async {
      final String typedText = controller.text.trim();

      if(typedText.isEmpty)return;

       controller.clear();

      try {

        await ChatRepository.sendMessage(
          chatRoomId: chatLastMessage.uid, 
          senderId: currentUserId, 
          text: typedText,
          receiverName: chatLastMessage.name,
          receiverImage: chatLastMessage.image,
        );

      }catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Message failed to deliver: ${e.toString()}')));
      }
     },)
    );
  }
}



String formatChatDividerDate(dynamic timestamp) {
  if (timestamp == null) return 'Today';
  
  // Convert Firestore Timestamp safely to a local Dart DateTime object
  DateTime messageDate;
  if (timestamp is Timestamp) {
    messageDate = timestamp.toDate();
  } else {
    return 'Today';
  }

  final DateTime now = DateTime.now();
  final DateTime today = DateTime(now.year, now.month, now.day);
  final DateTime yesterday = today.subtract(const Duration(days: 1));
  final DateTime checkDate = DateTime(messageDate.year, messageDate.month, messageDate.day);

  if (checkDate == today) {
    return 'Today';
  } else if (checkDate == yesterday) {
    return 'Yesterday';
  } else {
    // Returns clean numeric calendar layouts for older months (e.g., "24/08/2026")
    return '${messageDate.day}/${messageDate.month}/${messageDate.year}';
    }
    }