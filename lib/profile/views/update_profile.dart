import 'dart:io';

import 'package:chat_app/features/auth/widgets/custom_text_form_field.dart';
import 'package:chat_app/models/user_model.dart';
import 'package:chat_app/profile/cubit/profile_cubit.dart';
import 'package:chat_app/widgets/custom_material_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class UpdateProfile extends StatefulWidget {
   UpdateProfile({super.key});
  static const routeName = 'UpdateProfile';

  @override
  State<UpdateProfile> createState() => _UpdateProfileState();
}

class _UpdateProfileState extends State<UpdateProfile> {
  late TextEditingController nameController;
  File? selectedImage;
  bool isInitialized = false;

  @override
  void initState() {
    super.initState();
    nameController = TextEditingController();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!isInitialized) {
      final userModel = ModalRoute.of(context)?.settings.arguments as UserModel?;
      if (userModel != null) {
        nameController.text = userModel.name;
      }
      isInitialized = true;
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final UserModel? userModel =
        ModalRoute.of(context)?.settings.arguments as UserModel?;

    return BlocConsumer<ProfileCubit, ProfileState>(
      listener: (context, state) {
        if (state is ProfileImagePicked) {
          setState(() {
            selectedImage = state.image;
          });
        }
        if (state is ProfileUpdateSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Profile updated successfully!'),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.pop(context);
        }
        if (state is ProfileUpdateError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: Colors.red,
            ),
          );
        }
      },
      builder: (context, state) {
        final String? existingImageUrl = userModel?.image;
        ImageProvider avatarProvider;

        if (selectedImage != null) {
          avatarProvider = FileImage(selectedImage!);
        } else if (existingImageUrl != null &&
            existingImageUrl.isNotEmpty &&
            existingImageUrl.startsWith('http')) {
          avatarProvider = NetworkImage(existingImageUrl);
        } else {
          avatarProvider = const AssetImage('assets/images/no-Profile.jpg');
        }

        final bool isLoading = state is ProfileUpdateLoading;

        return Scaffold(
          appBar: AppBar(
            centerTitle: true,
            title: const Text(
              'Update Your Profile Data',
              style: TextStyle(
                color: Colors.purple,
                fontSize: 20,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(12),
            child: Stack(
              alignment: Alignment.topCenter,
              children: [
                Column(
                  children: [
                    CircleAvatar(
                      radius: 80,
                      backgroundImage: avatarProvider,
                    ),
                    const SizedBox(height: 35),
                    CustomTextFormField(
                      label: 'Full Name',
                      controller: nameController,
                      keyboardType: TextInputType.name,
                    ),
                    const SizedBox(height: 35),
                    isLoading
                        ? const CircularProgressIndicator(color: Colors.purple)
                        : CustomMaterialButton(
                            buttonName: 'Update Profile',
                            onPressed: () {
                              BlocProvider.of<ProfileCubit>(context).updateProfile(
                                name: nameController.text.trim(),
                                imageFile: selectedImage,
                              );
                            },
                          ),
                  ],
                ),
                Positioned(
                  top: 110,
                  right: MediaQuery.of(context).size.width / 2 - 80,
                  child: InkWell(
                    onTap: () {
                      BlocProvider.of<ProfileCubit>(context).pickProfileImage();
                    },
                    child: const CircleAvatar(
                      backgroundColor: Colors.purple,
                      radius: 20,
                      child: Icon(
                        Icons.camera_alt_outlined,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
