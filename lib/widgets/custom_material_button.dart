import 'package:flutter/material.dart';

class CustomMaterialButton extends StatelessWidget {
  const CustomMaterialButton({
    super.key, required this.buttonName,required this.onPressed
  });
final String buttonName;
final void Function()? onPressed;
  @override
  Widget build(BuildContext context) {
    return MaterialButton(
    onPressed: onPressed,
    padding: EdgeInsets.all(15),
    minWidth: 360,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(15)
    ),
    color: Colors.deepPurple,
    textColor: Colors.white,
    child: Text(buttonName,style: TextStyle(fontSize: 20),),
    );
  }
}