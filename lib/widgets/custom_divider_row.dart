import 'package:flutter/material.dart';

class CustomDividerRow extends StatelessWidget {
  const CustomDividerRow({
    super.key, required this.text,
  });
final String text;
  @override
  Widget build(BuildContext context) {
    return Row(mainAxisAlignment: .center,
      children: [
        SizedBox(width: 100,
          child: Divider(indent: 8,endIndent: 8,
            thickness: 1,color: Colors.black),
        ),
        Text(text,style: TextStyle(fontSize: 16),),
        SizedBox(width: 100,
          child: Divider(indent: 8,endIndent: 8,
            thickness: 1,color: Colors.black),
        ),
      ],
    );
  }
}