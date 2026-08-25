class UserModel {
  final String email;
  final String password;
  final String name;
  final String? image;
  final String uid;

  UserModel({
    required this.email,
    required this.password,
    required this.name,
    required this.image,
    required this.uid,
  });

  factory UserModel.fromJson(Map<String,dynamic>json){
    return UserModel(
      email: json['email'], 
      password: json['password'], 
      name: json['name'], 
      image: json['image'], 
      uid: json['uid']);
  }
  Map<String,dynamic>toJson(){
    return {
    'email': email,
    'password': password,
    'name': name,
    'image': image ?? '',
    'uid': uid,
    };
  }
}
