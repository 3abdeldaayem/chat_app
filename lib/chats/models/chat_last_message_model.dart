class ChatLastMessageModel {
   final String uid;
   final String image;
  final String name;
  final String lastMessage;
  final String time;
  final bool isread;

  ChatLastMessageModel({
    required this.image, 
    required this.name, 
    required this.lastMessage, 
    required this.time, 
    required this.isread, 
    required this.uid
    });

    factory ChatLastMessageModel.fromJson(Map<String,dynamic>json){
      return ChatLastMessageModel(
        image: json['image']??'', 
        name: json['name']??'', 
        lastMessage: json['lastMessage']??'', 
        time: json['time']??'', 
        isread: json['isread'] ?? false, 
        uid: '', 
        );
    }

    Map<String,dynamic>toJson(){
      return{
      'uid': uid,
      'image': image,
      'name': name,
      'lastMessage': lastMessage,
      'time': time,
      'isread': isread,
      };
    }
}