import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get/get.dart';
import 'package:instagram/core/resources/color_manager.dart';
import 'package:instagram/core/resources/strings_manager.dart';
import 'package:instagram/core/resources/styles_manager.dart';
import 'package:instagram/core/utility/constant.dart';
import 'package:instagram/core/utility/injector.dart';
import 'package:instagram/domain/entities/registered_user.dart';
import 'package:instagram/presentation/cubit/firestoreUserInfoCubit/searchAboutUser/search_about_user_bloc.dart';
import 'package:instagram/presentation/pages/register/widgets/get_my_user_info.dart';
import 'package:instagram/presentation/pages/register/widgets/register_widgets.dart';
import 'package:instagram/presentation/widgets/global/custom_widgets/custom_elevated_button.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/functions/toast_show.dart';
import '../../../data/models/parent_classes/without_sub_classes/user_personal_info.dart';
import '../../cubit/firebaseAuthCubit/firebase_auth_cubit.dart';
import '../../cubit/firestoreUserInfoCubit/add_new_user_cubit.dart';

class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key});

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final fullNameController = TextEditingController();
  final bool validateControllers = false;
  ValueNotifier<bool> validateEmail = ValueNotifier(false);
  ValueNotifier<bool> validatePassword = ValueNotifier(false);
  ValueNotifier<bool> rememberPassword = ValueNotifier(false);
  bool isGoogleSigningIn = false;

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    fullNameController.dispose();
    validateEmail.dispose();
    validatePassword.dispose();
    rememberPassword.dispose();
    super.dispose();
  }

  Future<void> _signInWithGoogle() async {
    if (isGoogleSigningIn) return;
    setState(() => isGoogleSigningIn = true);

    try {
      UserCredential userCredential;
      final GoogleAuthProvider googleProvider = GoogleAuthProvider();
      if (kIsWeb) {
        userCredential =
            await FirebaseAuth.instance.signInWithPopup(googleProvider);
      } else {
        userCredential =
            await FirebaseAuth.instance.signInWithProvider(googleProvider);
      }

      final User? user = userCredential.user;
      if (user != null) {
        if (user.email != null && emailController.text.isEmpty) {
          emailController.text = user.email!;
        }
        if (user.displayName != null && fullNameController.text.isEmpty) {
          fullNameController.text = user.displayName!;
        }
        if (passwordController.text.isEmpty) {
          passwordController.text = 'GoogleAuth@${user.uid.substring(0, 6)}';
        }

        if (!mounted) return;
        Get.to(
          UserNamePage(
            emailController: emailController,
            passwordController: passwordController,
            fullNameController: fullNameController,
          ),
          duration: const Duration(seconds: 0),
        );
      }
    } catch (e) {
      ToastShow.toast(e.toString());
    } finally {
      if (mounted) {
        setState(() => isGoogleSigningIn = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return RegisterWidgets(
      fullNameController: fullNameController,
      customTextButton: customTextButton(),
      emailController: emailController,
      passwordController: passwordController,
      isThatLogIn: false,
      validateEmail: validateEmail,
      validatePassword: validatePassword,
      rememberPassword: rememberPassword,
    );
  }

  Widget customTextButton() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ValueListenableBuilder(
          valueListenable: rememberPassword,
          builder: (context, bool rememberPasswordValue, child) =>
              ValueListenableBuilder(
            valueListenable: validateEmail,
            builder: (context, bool validateEmailValue, child) =>
                ValueListenableBuilder(
              valueListenable: validatePassword,
              builder: (context, bool validatePasswordValue, child) {
                bool validate = validatePasswordValue &&
                    validateEmailValue &&
                    rememberPasswordValue &&
                    fullNameController.text.isNotEmpty;
                return CustomElevatedButton(
                  isItDone: true,
                  isThatSignIn: true,
                  nameOfButton: StringsManager.next.tr,
                  blueColor: validate ? true : false,
                  onPressed: () async {
                    if (validate) {
                      Get.to(
                          UserNamePage(
                            emailController: emailController,
                            passwordController: passwordController,
                            fullNameController: fullNameController,
                          ),
                          duration: const Duration(seconds: 0));
                    }
                  },
                );
              },
            ),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          height: 42,
          child: OutlinedButton.icon(
            onPressed: isGoogleSigningIn ? null : _signInWithGoogle,
            icon: isGoogleSigningIn
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.g_mobiledata, size: 28),
            label: Text(
              isGoogleSigningIn ? 'Signing in...' : 'Sign in with Google',
            ),
          ),
        ),
      ],
    );
  }
}

class UserNamePage extends StatefulWidget {
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final TextEditingController fullNameController;
  const UserNamePage({
    super.key,
    required this.emailController,
    required this.passwordController,
    required this.fullNameController,
  });

  @override
  State<UserNamePage> createState() => _UserNamePageState();
}

class _UserNamePageState extends State<UserNamePage> {
  final userNameController = TextEditingController();

  bool isToastShowed = false;
  bool validateEdits = false;
  bool isFieldEmpty = true;
  bool isHeMovedToHome = false;
  bool isSubmitting = false;

  @override
  void dispose() {
    userNameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: isThatMobile
              ? SizedBox(
                  height: MediaQuery.of(context).size.height,
                  child: buildColumn(context),
                )
              : buildForWeb(context),
        ),
      ),
    );
  }

  Widget buildColumn(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        const SizedBox(height: 100),
        Text(
          StringsManager.createUserName.tr,
          style:
              getMediumStyle(color: Theme.of(context).focusColor, fontSize: 15),
        ),
        const SizedBox(height: 10),
        Center(
          child: Text(
            StringsManager.addUserName.tr,
            style: getNormalStyle(color: ColorManager.grey, fontSize: 13),
          ),
        ),
        Text(
          StringsManager.youCanChangeUserNameLater.tr,
          style: getNormalStyle(color: ColorManager.grey, fontSize: 13),
        ),
        const SizedBox(height: 30),
        userNameTextField(context),
        customTextButton(),
      ],
    );
  }

  SizedBox buildForWeb(BuildContext context) {
    return SizedBox(
      width: 352,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: double.infinity,
            height: 400,
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: Colors.grey, width: 0.2),
            ),
            child: buildColumn(context),
          ),
        ],
      ),
    );
  }

  Widget userNameTextField(BuildContext context) {
    return BlocBuilder<SearchAboutUserBloc, SearchAboutUserState>(
      bloc: BlocProvider.of<SearchAboutUserBloc>(context)
        ..add(FindSpecificUser(userNameController.text,
            searchForSingleLetter: true)),
      buildWhen: (previous, current) =>
          previous != current && current is SearchAboutUserBlocLoaded,
      builder: (context, state) {
        List<UserPersonalInfo> usersWithSameUserName = [];

        if (state is SearchAboutUserBlocLoaded) {
          usersWithSameUserName = state.users;
        }
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          setState(() {
            validateEdits = usersWithSameUserName.isEmpty;
            if (userNameController.text.isEmpty) {
              validateEdits = false;
              isFieldEmpty = true;
            } else {
              isFieldEmpty = false;
            }
          });
        });
        return customTextField(context);
      },
    );
  }

  Padding customTextField(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(start: 20, end: 20),
      child: SizedBox(
        height: isThatMobile ? null : 37,
        width: double.infinity,
        child: TextField(
          controller: userNameController,
          cursorColor: ColorManager.teal,
          style:
              getNormalStyle(color: Theme.of(context).focusColor, fontSize: 15),
          decoration: InputDecoration(
            hintText: StringsManager.username.tr,
            hintStyle: isThatMobile
                ? getNormalStyle(
                    color: Theme.of(context).tabBarTheme.indicatorColor!)
                : getNormalStyle(color: ColorManager.black54, fontSize: 12),
            fillColor: const Color.fromARGB(48, 232, 232, 232),
            filled: true,
            focusedBorder: outlineInputBorder(),
            suffixIcon: isFieldEmpty
                ? null
                : (validateEdits ? rightIcon() : wrongIcon()),
            enabledBorder: outlineInputBorder(),
            contentPadding: EdgeInsets.symmetric(
                horizontal: 10, vertical: isThatMobile ? 15 : 5),
            errorText: (isFieldEmpty || validateEdits)
                ? null
                : (isThatMobile ? StringsManager.thisUserNameExist.tr : null),
            errorStyle: getNormalStyle(color: ColorManager.red),
          ),
          onChanged: (value) {
            SearchAboutUserBloc.get(context).add(FindSpecificUser(
                userNameController.text,
                searchForSingleLetter: true));
          },
        ),
      ),
    );
  }

  Icon rightIcon() {
    return const Icon(Icons.check_rounded, color: ColorManager.green, size: 27);
  }

  Widget wrongIcon() {
    return const Icon(
      Icons.close_rounded,
      color: ColorManager.red,
      size: 27,
    );
  }

  OutlineInputBorder outlineInputBorder() {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(isThatMobile ? 5.0 : 1.0),
      borderSide: BorderSide(
          color: ColorManager.lightGrey, width: isThatMobile ? 1.0 : 0.8),
    );
  }

  Future<void> _finishRegistration({
    required String uid,
    required String email,
    required FireStoreAddNewUserCubit userCubit,
  }) async {
    String fullName = widget.fullNameController.text.trim();
    if (fullName.isEmpty) {
      fullName = userNameController.text.trim();
    }

    List<dynamic> charactersOfName = [];
    String nameOfLower = fullName.toLowerCase();
    for (int i = 0; i < nameOfLower.length; i++) {
      charactersOfName = charactersOfName + [nameOfLower.substring(0, i + 1)];
    }

    UserPersonalInfo newUserInfo = UserPersonalInfo(
      name: fullName,
      charactersOfName: charactersOfName,
      email: email,
      userName: userNameController.text.trim(),
      bio: "",
      profileImageUrl: "",
      userId: uid,
      followerPeople: const [],
      followedPeople: const [],
      posts: const [],
      chatsOfGroups: const [],
      stories: const [],
      lastThreePostUrls: const [],
    );

    try {
      userCubit.addNewUser(newUserInfo);
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Firestore addNewUser warning: $e');
      }
    }

    myPersonalId = uid;
    try {
      final SharedPreferences sharePrefs = injector<SharedPreferences>();
      if (myPersonalId.isNotEmpty) {
        await sharePrefs.setString("myPersonalId", myPersonalId);
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('SharedPreferences warning: $e');
      }
    }

    if (!isHeMovedToHome && mounted) {
      setState(() {
        isHeMovedToHome = true;
        isSubmitting = false;
      });
      if (myPersonalId.isNotEmpty) {
        Get.offAll(GetMyPersonalInfo(myPersonalId: myPersonalId));
      } else {
        ToastShow.toast(StringsManager.somethingWrong.tr);
      }
    }
  }

  Widget customTextButton() {
    return Builder(builder: (context) {
      FireStoreAddNewUserCubit userCubit =
          FireStoreAddNewUserCubit.get(context);
      return BlocConsumer<FirebaseAuthCubit, FirebaseAuthCubitState>(
        listenWhen: (previous, current) => previous != current,
        listener: (context, state) async {
          if (state is CubitAuthConfirmed) {
            await _finishRegistration(
              uid: state.user.uid,
              email: state.user.email ?? widget.emailController.text,
              userCubit: userCubit,
            );
          } else if (state is CubitAuthFailed) {
            if (mounted) {
              setState(() => isSubmitting = false);
            }
            if (!isToastShowed) {
              isToastShowed = true;
              ToastShow.toastStateError(state.error);
            }
          }
        },
        buildWhen: (previous, current) => previous != current,
        builder: (context, authState) {
          bool isBusy = isSubmitting || authState is CubitAuthConfirming;
          return CustomElevatedButton(
            isItDone: !isBusy,
            nameOfButton: StringsManager.signUp.tr,
            blueColor: validateEdits,
            onPressed: () async {
              if (!validateEdits || isBusy) return;

              setState(() {
                isSubmitting = true;
                isToastShowed = false;
              });

              try {
                final currentUser = FirebaseAuth.instance.currentUser;
                if (currentUser != null) {
                  await _finishRegistration(
                    uid: currentUser.uid,
                    email: currentUser.email ?? widget.emailController.text,
                    userCubit: userCubit,
                  );
                } else {
                  FirebaseAuthCubit authCubit = FirebaseAuthCubit.get(context);
                  await authCubit.signUp(RegisteredUser(
                    email: widget.emailController.text,
                    password: widget.passwordController.text,
                  ));
                }
              } catch (e) {
                if (mounted) {
                  setState(() => isSubmitting = false);
                }
                ToastShow.toast(e.toString());
              }
            },
          );
        },
      );
    });
  }
}
