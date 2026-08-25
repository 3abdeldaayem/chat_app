import 'package:chat_app/features/auth/views/login_view.dart';
import 'package:chat_app/intro/widgets/header_text_widget.dart';
import 'package:chat_app/intro/widgets/sub_text_widget.dart';
import 'package:chat_app/utils/screen_size.dart';
import 'package:chat_app/widgets/custom_material_button.dart';
import 'package:flutter/material.dart';

class IntroView extends StatelessWidget {
  const IntroView({super.key});
  static const routeName = "IntroView";
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SingleChildScrollView(
        child: Column(
          children: [
            HeaderTextWidget(),
            SubTextWidget(),
            Image.asset("assets/images/intro.png"),
            SizedBox(height: ScreenSize.height / 10),
            CustomMaterialButton(
              onPressed: () {
                Navigator.pushReplacementNamed(context, LoginView.routeName);
              },
              
               buttonName: 'Get Started',
              
            ),
          ],
        ),
      ),
    );
  }
}
