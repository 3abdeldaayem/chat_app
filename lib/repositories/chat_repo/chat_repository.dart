import 'package:cloud_firestore/cloud_firestore.dart';

class ChatRepository {
  static Future<void> sendMessage({
    required String chatRoomId,
    required String senderId,
    required String text,
    String? receiverName,
    String? receiverImage,
  }) async {
    final DateTime now = DateTime.now();
    final String formattedTime =
        "${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}";

    final Map<String, dynamic> messagePayload = {
      'text': text.trim(),
      'senderId': senderId,
      'time': formattedTime,
      'createdAt': FieldValue.serverTimestamp(),
    };
    final DocumentReference chatRoomRef =
        FirebaseFirestore.instance.collection('chats').doc(chatRoomId);

    await chatRoomRef.collection('messages').add(messagePayload);

    final Map<String, dynamic> chatData = {
      'uid': chatRoomId,
      'lastMessage': text.trim(),
      'time': formattedTime,
      'isread': false,
      'updatedAt': FieldValue.serverTimestamp(),
    };

    if (receiverName != null && receiverName.isNotEmpty) {
      chatData['name'] = receiverName;
    }
    if (receiverImage != null && receiverImage.isNotEmpty) {
      chatData['image'] = receiverImage;
    }

    await chatRoomRef.set(chatData, SetOptions(merge: true));
  }
}