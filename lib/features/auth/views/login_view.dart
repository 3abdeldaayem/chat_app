import 'package:chat_app/cubit/auth_cubit.dart';
import 'package:chat_app/features/auth/views/signup_view.dart';
import 'package:chat_app/home/views/home_view.dart';
import 'package:chat_app/widgets/custom_divider_row.dart';
import 'package:chat_app/widgets/custom_material_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key});
  static const routeName = 'LoginView';
  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: BlocConsumer<AuthCubit, AuthState>(
          listener: (context, state) {
            if(state is AuthLoading){
              showDialog(
                context: context, 
                barrierDismissible: false,
                builder: (context)=>Center(child: CircularProgressIndicator(color:Colors.purple))
                );
                }

            if(state is AuthError){
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
              content: Text(state.message),
              backgroundColor: Colors.red,));
            }

            if(state is AuthSuccess){
              Navigator.pop(context); 
              Navigator.pushNamedAndRemoveUntil(context, HomeView.routeName,(route)=>false);
            }
            
          },
          builder: (context, state) {
            return SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Form(
                  key: formKey,
                  child: Column(
                    crossAxisAlignment: .start,
                    children: [
                      IconButton(
                        onPressed: () {},
                        style: IconButton.styleFrom(side: BorderSide(width: 2)),
                        icon: Icon(Icons.arrow_back, color: Colors.black, size: 30),
                      ),
                      Row(
                        mainAxisAlignment: .spaceBetween,
                        children: [
                          SizedBox(
                            width: 260,
                            child: Column(
                              crossAxisAlignment: .start,
                              children: [
                                Text(
                                  'Hello,Welcome Back',
                                  style: TextStyle(fontWeight: .bold, fontSize: 25),
                                ),
                                Text(
                                  'Happy to see you again,to use your account please login first.',
                                  style: TextStyle(fontWeight: .w500, fontSize: 15),
                                ),
                              ],
                            ),
                          ),
                          Image.asset('assets/images/avatar.png', height: 140),
                        ],
                      ),
                      TextFormField(
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter your email address';
                          }
                          return null;
                        },
                        inputFormatters: [FilteringTextInputFormatter.deny(RegExp(r'\s'))],
                        controller: emailController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: InputDecoration(
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                          labelText: 'Email Address',
                        ),
                      ),
                  
                      SizedBox(height: 60),
                      TextFormField(
                        validator:(value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter your password';
                          }
                          return null;
                        },
                        obscureText: true,
                        inputFormatters: [FilteringTextInputFormatter.deny(RegExp(r'\s'))],
                        controller: passwordController,
                        keyboardType: TextInputType.visiblePassword,
                        decoration: InputDecoration(
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                          labelText: 'Password',
                          suffixIcon: Icon(
                            Icons.visibility_off,
                            color: Colors.purple,
                          ),
                        ),
                      ),
                      SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: .end,
                        children: [
                          TextButton(
                            onPressed: () {},
                            child: Text(
                              'Forgot Password',
                              style: TextStyle(
                                color: const Color.fromARGB(255, 92, 8, 2),
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 15),
                      Row(
                        mainAxisAlignment: .center,
                        children: [
                          CustomMaterialButton(
                            buttonName: 'Login',
                            onPressed: () {
                              if(formKey.currentState!.validate()){
                                BlocProvider.of<AuthCubit>(context).loginWithEmailAndPassword(
                                  email: emailController.text.trim(), password: passwordController.text.trim());
              
                              }
                            },
                          ),
                        ],
                      ),
                      SizedBox(height: 55),
                      CustomDividerRow(text: 'or Login with'),
                      Row(
                        mainAxisAlignment: .center,
                        children: [
                          IconButton(
                            onPressed: () {
                              BlocProvider.of<AuthCubit>(context).loginWithGoogle();
                            },
                            icon: Image.asset(
                              'assets/images/google.png',
                              height: 33,
                            ),
                          ),
                          SizedBox(width: 10),
                          IconButton(
                            onPressed: () {},
                            icon: Image.asset(
                              'assets/images/Vector.png',
                              height: 37,
                            ),
                          ),
                          SizedBox(width: 10),
                          IconButton(
                            onPressed: () {
                              BlocProvider.of<AuthCubit>(context).authRepository.loginWithFacebook();
                            },
                            icon: Image.asset(
                              'assets/images/facebook.png',
                              height: 45,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 15),
                      Row(
                        mainAxisAlignment: .center,
                        children: [
                          Text("Don't have an account?"),
                          TextButton(
                            onPressed: () {
                              Navigator.pushReplacementNamed(context, SignUpView.routeName);
                            },
                            style: TextButton.styleFrom(padding: EdgeInsets.all(0)),
                            child: Text(
                              'Sign Up',
                              style: TextStyle(color: Colors.purple),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
