import 'package:chat_app/chats/models/chat_last_message_model.dart';
import 'package:flutter/material.dart';

class CustomListTile extends StatelessWidget {
  const CustomListTile({
    super.key, required this.onTap, required this.chatLastMessage,
  });
final void Function()? onTap;
final ChatLastMessageModel chatLastMessage;
  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.purple,width: 2)),
      leading: CircleAvatar(
        radius: 35,
        backgroundImage: chatLastMessage.image.startsWith('http')
            ? NetworkImage(chatLastMessage.image)
            : const AssetImage('assets/images/no-Profile.jpg') as ImageProvider,
      ), 
      title: Text(
        chatLastMessage.name.isNotEmpty ? chatLastMessage.name : 'User',
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
      ),
      subtitle: Row(
        children: [
          Icon(chatLastMessage.isread 
          ? Icons.check_circle
          : Icons.check_circle_outline,color:Colors.green),
          const SizedBox(width: 5),
          Expanded(
            child: Text(
              chatLastMessage.lastMessage.isNotEmpty ? chatLastMessage.lastMessage : 'No messages yet',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
      trailing: Text(chatLastMessage.time),
    );
  }
}