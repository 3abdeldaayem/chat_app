import 'package:flutter/material.dart';

class UserInfoColumnWidget extends StatelessWidget {
  const UserInfoColumnWidget({
    super.key, required this.name, required this.email,
  });
final String name,email;
  @override
  Widget build(BuildContext context) {
    return Column(mainAxisAlignment: .center,
      children: [
        Container(
          padding: EdgeInsets.all(8),
          decoration: BoxDecoration(
            border: Border.all(style: BorderStyle.solid,color: Colors.purple,width: 2),
            borderRadius: BorderRadius.circular(12)
          ),
          child: Text(name),
        ),
        SizedBox(height: 15,),
        Text(email)
      ],
    );
  }
}