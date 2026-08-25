import 'package:chat_app/cubit/auth_cubit.dart';
import 'package:chat_app/features/auth/views/login_view.dart';
import 'package:chat_app/features/auth/widgets/custom_text_form_field.dart';
import 'package:chat_app/widgets/custom_material_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:modal_progress_hud_nsn/modal_progress_hud_nsn.dart';

class SignUpView extends StatefulWidget {
  const SignUpView({super.key});
  static const routeName = 'SignUpView';
  @override
  State<SignUpView> createState() => _SignUpViewState();
}

class _SignUpViewState extends State<SignUpView> {
  TextEditingController? nameController = TextEditingController();
  TextEditingController? emailController = TextEditingController();
  TextEditingController? passwordController = TextEditingController();

  final formKey = GlobalKey<FormState>();
  

  @override
  void dispose(){
    emailController!.dispose();
    nameController!.dispose();
    passwordController!.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state is AuthSuccess) {
          Navigator.pushReplacementNamed(context, LoginView.routeName);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              backgroundColor: Colors.green,
              content: Text(
                'you have Signed up Successfully, please check the verfication email to activate your account!!',
                style: TextStyle(color: Colors.white),
              ),
            ),
          );
        } else if (state is AuthError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              backgroundColor: Colors.red,
              content: Text(
                state.message,
                style: TextStyle(color: Colors.white),
              ),
            ),
          );
        }
      },
      builder: (context, state) {
        return ModalProgressHUD(
          inAsyncCall: state is AuthLoading,
          child: Scaffold(
            body: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Form(
                  key: formKey,
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: .spaceBetween,
                        children: [
                          SizedBox(
                            width: 320,
                            child: Column(
                              crossAxisAlignment: .start,
                              children: [
                                Text(
                                  "Hello,Let's Get Started",
                                  style: TextStyle(
                                    fontWeight: .bold,
                                    fontSize: 25,
                                  ),
                                ),
                                Text(
                                  'Create your account and join us today.',
                                  style: TextStyle(
                                    fontWeight: .w500,
                                    fontSize: 15,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Image.asset('assets/images/avatar.png', height: 140),
                        ],
                      ),
                      CustomTextFormField(
                        label: 'Full Name', 
                        controller: nameController, 
                        keyboardType: TextInputType.name
                        ),
                      SizedBox(height: 60),
                      CustomTextFormField(
                        inputFormatters: [FilteringTextInputFormatter.deny(RegExp(r'\s'))],
                        controller: emailController, 
                        label: 'Email Address', 
                        keyboardType: TextInputType.emailAddress,
                      ),
                      SizedBox(height: 60),
                      CustomTextFormField(
                        inputFormatters: [FilteringTextInputFormatter.deny(RegExp(r'\s'))],
                        label: 'Password', 
                        controller: passwordController, 
                        keyboardType: TextInputType.visiblePassword,
                        suffix:Icon(Icons.visibility_off,
                            color: Colors.purple,)
                        ),
                      SizedBox(height: 35),
                      CustomMaterialButton(buttonName:'Sign Up' ,
                        onPressed: () {
                          if (formKey.currentState!.validate() ) {
                            context
                                .read<AuthCubit>()
                                .registerWithEmailAndPassword(
                                  fullName: nameController!.text,
                                  email: emailController!.text.trim(),
                                  password: passwordController!.text.trim(),
                                );
                          }
                        },
                      ),
                      SizedBox(height: 15),
                      Row(
                        mainAxisAlignment: .center,
                        children: [
                          Text("Already have an account?"),
                          TextButton(
                            onPressed: () {
                              Navigator.pushReplacementNamed(context, LoginView.routeName);
                            },
                            style: TextButton.styleFrom(
                              padding: EdgeInsets.all(0),
                            ),
                            child: Text(
                              'Login',
                              style: TextStyle(color: Colors.purple),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}


