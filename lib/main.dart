import 'dart:developer';
import 'package:chat_app/chats/cubit/presence_cubit.dart';
import 'package:chat_app/chats/views/chat_messeges.dart';
import 'package:chat_app/chats/views/chats_view.dart';
import 'package:chat_app/core/cubit/theme_cubit.dart';
import 'package:chat_app/core/service/cache_helper.dart';
import 'package:chat_app/cubit/auth_cubit.dart';
import 'package:chat_app/features/auth/views/login_view.dart';
import 'package:chat_app/features/auth/views/signup_view.dart';
import 'package:chat_app/firebase_options.dart';
import 'package:chat_app/home/views/home_view.dart';
import 'package:chat_app/intro/views/intro_view.dart';
import 'package:chat_app/profile/views/profile_view.dart';
import 'package:chat_app/profile/views/update_profile.dart';
import 'package:chat_app/repositories/auth_repo/auth_repository_impl.dart';
import 'package:chat_app/search/views/search_view.dart';
import 'package:chat_app/utils/screen_size.dart';
import 'package:chat_app/utils/theme/dark_theme.dart';
import 'package:chat_app/utils/theme/light_theme.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:chat_app/profile/cubit/profile_cubit.dart';
import 'package:chat_app/repositories/profile_repo/profile_repository_impl.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:path_provider/path_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide User;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await CacheHelper.init();
  try {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      log('🔥 Firebase initialized directly via Dart.');
    } else {
      log(
        'ℹ️ Firebase was already configured natively by the platform container.',
      );
    }
  } on FirebaseException catch (e) {
    if (e.code == 'duplicate-app') {
      log(
        '⚠️ Caught duplicate-app race condition on Android. Bypassing crash safely.',
      );
    } else {
      rethrow; // Pass any real errors (like invalid API keys) to the console log
    }
  } catch (e) {
    log('Firebase setup error: $e');
  }

  await Supabase.initialize(
    url: 'https://jlknwrosdmadrdxvbgxp.supabase.co',
    publishableKey: 'sb_publishable_R1-vP2AR7s2dSLLznAI5Nw_4_0uzxnH',
  );
   HydratedBloc.storage = await HydratedStorage.build(
    storageDirectory: kIsWeb
        ? HydratedStorageDirectory.web
        : HydratedStorageDirectory((await getApplicationDocumentsDirectory()).path),
  );
  runApp(
    MultiBlocProvider(
      providers: [
        BlocProvider<AuthCubit>(
          create: (context) => AuthCubit(authRepository: AuthRepositoryImpl()),
        ),
        BlocProvider<ProfileCubit>(
          create: (context) => ProfileCubit(profileRepository: ProfileRepositoryImpl()),
        ),
        BlocProvider<PresenceCubit>(
          create: (context) => PresenceCubit()
          ),
        BlocProvider<ThemeCubit>(
          create: (context) => ThemeCubit()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  // This widget is the root of your application.
  @override
  void initState() {
    FirebaseAuth.instance.authStateChanges().listen((User? user) {
      if (user == null) {
        log('User is currently signed out!');
      } else {
        log('User is signed in!');
      }
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    ScreenSize.init(context);
    return BlocBuilder<ThemeCubit, ThemeMode>(
      builder: (context, mode) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: AppLightTheme.theme,
          darkTheme: AppDarkTheme.theme,
          themeMode: mode,
          routes: {
            IntroView.routeName: (context) => const IntroView(),
            LoginView.routeName: (context) => const LoginView(),
            SignUpView.routeName: (context) => const SignUpView(),
            HomeView.routeName: (context) => const HomeView(),
            ProfileView.routeName: (context) => const ProfileView(),
            SearchView.routeName: (context) => const SearchView(),
            ChatsView.routeName: (context) => const ChatsView(),
            ChatMesseges.routeName: (context) => ChatMesseges(),
            UpdateProfile.routeName: (context) => UpdateProfile(),
          },
          initialRoute: FirebaseAuth.instance.currentUser != null
              ? HomeView.routeName
              : IntroView.routeName,
        );
      },
    );
  }
}
