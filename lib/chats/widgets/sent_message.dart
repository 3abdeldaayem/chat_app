import 'package:flutter/material.dart';

class SentMessage extends StatelessWidget {
  const SentMessage({
    super.key, required this.text, required this.time,
  });
final String text,time;
  @override
  Widget build(BuildContext context) {
    return Row(mainAxisAlignment: .end,
      children: [
        Column(crossAxisAlignment: .end,
          children: [
            Container(
              width: 200,
              padding: EdgeInsets.all(10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(15),
                color: Colors.purple
              ),
              child: Text(text,textAlign: TextAlign.start,style: TextStyle(color: Colors.white,fontSize: 18
              ),),
            ),
            SizedBox(height: 10,),
            Container(
              padding: EdgeInsets.all(4),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                color: const Color.fromARGB(255, 230, 229, 229)
              ),
              child: Row(mainAxisSize: .min,
                children: [
                  Text(time),
                  SizedBox(width: 5),
                  Icon(Icons.check_circle_outline_outlined,color: Colors.green,size: 20,)
                ],
              ),
            )
          ],
        ),
      ],
    );
  }
}