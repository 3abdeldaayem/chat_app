import 'package:flutter/material.dart';

class ReceivedMessage extends StatelessWidget {
  const ReceivedMessage({
    super.key, required this.text, required this.time,
  });
final String text,time;
  @override
  Widget build(BuildContext context) {
    return Row(mainAxisAlignment: .start,
      children: [
        Column(crossAxisAlignment: .start,
          children: [
            Container(
              padding: EdgeInsets.all(10),
              decoration: BoxDecoration(
                border: Border.all(style: BorderStyle.solid,color: Colors.purple,width: 2),
                borderRadius: BorderRadius.circular(15),
                color: Colors.white
              ),
              child: Text(text,textAlign: TextAlign.start,style: TextStyle(color: Colors.black,fontSize: 18
              ),),
            ),
            SizedBox(height: 10,),
            Container(
              padding: EdgeInsets.symmetric(vertical: 4,horizontal: 18),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                color: const Color.fromARGB(255, 230, 229, 229)
              ),
              child: 
                  Text(time),
            ),
          ],
        ),
      ],
    );
  }
}