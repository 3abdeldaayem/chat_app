import 'package:chat_app/core/cubit/theme_cubit.dart';
import 'package:chat_app/core/service/cache_helper.dart';
import 'package:chat_app/cubit/auth_cubit.dart';
import 'package:chat_app/features/auth/views/login_view.dart';
import 'package:chat_app/models/user_model.dart';
import 'package:chat_app/profile/views/update_profile.dart';
import 'package:chat_app/profile/widgets/custom_profile_list_tile.dart';
import 'package:chat_app/profile/widgets/user_info_column.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ProfileView extends StatefulWidget {
  const ProfileView({super.key});
  static const routeName = 'ProfileView';

  @override
  State<ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<ProfileView> {
  UserModel? userModel;
  bool isLoading = true;

  Future<void> getMyUserModel() async {
    final User? currentUser = FirebaseAuth.instance.currentUser;
    
    // First load from cache if available for instant display
    final cachedUser = CacheHelper.getUserModelData(userKey: 'user');
    if (cachedUser != null) {
      userModel = cachedUser;
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }

    if (currentUser != null) {
      try {
        final doc = await FirebaseFirestore.instance
            .collection('users')
            .doc(currentUser.uid)
            .get();

        String? imageUrl;

        if (doc.exists && doc.data() != null) {
          final data = doc.data()!;
          imageUrl = data['image'];

          // If Firestore doesn't have an image but Firebase Auth does (e.g. Google Sign-In)
          if ((imageUrl == null || imageUrl.isEmpty) &&
              currentUser.photoURL != null &&
              currentUser.photoURL!.isNotEmpty) {
            imageUrl = currentUser.photoURL;
            await FirebaseFirestore.instance
                .collection('users')
                .doc(currentUser.uid)
                .update({'image': imageUrl});
          }

          userModel = UserModel(
            email: data['email'] ?? currentUser.email ?? '',
            password: data['password'] ?? '',
            name: data['name'] ?? currentUser.displayName ?? 'User',
            image: imageUrl,
            uid: currentUser.uid,
          );
        } else {
          imageUrl = currentUser.photoURL;
          userModel = UserModel(
            email: currentUser.email ?? '',
            password: '',
            name: currentUser.displayName ?? 'User',
            image: imageUrl,
            uid: currentUser.uid,
          );
        }

        await CacheHelper.saveUserModelData(
          userModel: userModel!,
          userKey: 'user',
        );
      } catch (_) {
        userModel ??= UserModel(
          email: currentUser.email ?? '',
          password: '',
          name: currentUser.displayName ?? 'User',
          image: currentUser.photoURL,
          uid: currentUser.uid,
        );
      }
    }

    if (mounted) {
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    getMyUserModel();
  }

  @override
  Widget build(BuildContext context) {
    bool isDark = context.select(
      (ThemeCubit cubit) => cubit.state == ThemeMode.dark,
    );
    if (isLoading && userModel == null) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(color: Colors.purple),
        ),
      );
    }

    final String displayName = userModel?.name.isNotEmpty == true
        ? userModel!.name
        : (FirebaseAuth.instance.currentUser?.displayName ?? 'User');
    final String displayEmail = userModel?.email.isNotEmpty == true
        ? userModel!.email
        : (FirebaseAuth.instance.currentUser?.email ?? '');
    final String? imageUrl = (userModel?.image != null && userModel!.image!.isNotEmpty)
        ? userModel!.image
        : FirebaseAuth.instance.currentUser?.photoURL;

    final ImageProvider avatarImage =
        (imageUrl != null && imageUrl.isNotEmpty && imageUrl.startsWith('http'))
            ? NetworkImage(imageUrl)
            : const AssetImage('assets/images/no-Profile.jpg') as ImageProvider;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  CircleAvatar(radius: 70, backgroundImage: avatarImage),
                  UserInfoColumnWidget(
                    name: displayName,
                    email: displayEmail,
                  ),
                ],
              ),
              const SizedBox(height: 35),
              CustomProfileListTile(
                text: 'Edit Your Profile',
                trailing: const Icon(Icons.edit_road),
                onTap: () {
                  if (userModel != null) {
                    Navigator.pushNamed(
                      context,
                      UpdateProfile.routeName,
                      arguments: userModel,
                    ).then((_) => getMyUserModel());
                  }
                },
              ),
              const SizedBox(height: 35),
              CustomProfileListTile(
                text: 'Change Your Password',
                trailing: const Icon(Icons.password),
                onTap: () {},
              ),
              const SizedBox(height: 35),
              CustomProfileListTile(
                text: 'Theme Mode',
                trailing: isDark? Icon(Icons.light_mode_outlined):Icon(Icons.dark_mode_outlined),
                onTap: () {
                  context.read<ThemeCubit>().toggleTheme();
                },
              ),
              const SizedBox(height: 35),
              CustomProfileListTile(
                text: 'Log Out',
                trailing: const Icon(Icons.logout),
                onTap: () {
                  BlocProvider.of<AuthCubit>(context).authRepository.logout();
                  Navigator.pushReplacementNamed(context, LoginView.routeName);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}



