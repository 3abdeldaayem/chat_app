import 'package:flutter/material.dart';

class CustomProfileListTile extends StatelessWidget {
  const CustomProfileListTile({
    super.key, required this.text,required this.trailing, required this.onTap,
  });
final String text;
final Widget? trailing;
final void Function()? onTap;
  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap:onTap ,
      child: ListTile(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12),
          side:BorderSide(color: Colors.purple,width: 2,) ),
        title: Text(text),
        trailing: trailing,
        iconColor: Colors.purple,
      ),
    );
  }
}