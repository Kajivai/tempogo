import 'package:flutter/material.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tempogo/core/network/network_service.dart';
import 'package:tempogo/core/routes/routes.dart';
import 'package:tempogo/core/routes/routes_generator.dart';
import 'package:tempogo/core/utils/color.dart';
import 'package:tempogo/core/utils/path.dart';
import 'package:tempogo/core/utils/status_util.dart';
import 'package:tempogo/core/utils/string.dart';
import 'package:tempogo/features/login_screen/bloc/login_bloc.dart';
import 'package:tempogo/features/login_screen/bloc/login_event.dart';
import 'package:tempogo/features/login_screen/bloc/login_state.dart';
import 'package:tempogo/features/login_screen/model/login_request_model.dart';
import 'package:tempogo/shared_widgets/custom_button.dart';
import 'package:tempogo/shared_widgets/custom_text.dart';
import 'package:tempogo/shared_widgets/custom_textformfield.dart';
import 'package:tempogo/core/utils/helper.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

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
        child: Container(
          color: white,
          height: MediaQuery.of(context).size.height,
          width: MediaQuery.of(context).size.width,
          child: BlocConsumer<LoginBloc, LoginState>(
            builder: (context, state) {
              return Stack(
                children: [
                  LoginUi(
                    context,
                    emailController,
                    passwordController,
                    _formKey,
                  ),
                  state.status == StatusUtil.loading
                      ? backdropfilter(
                          context,
                          MediaQuery.of(context).size.height,
                        )
                      : const SizedBox(),
                ],
              );
            },
            listener: (context, state) {
              if (state.status == StatusUtil.success && state.success == true) {
                displaySnackBar(state.message!, context);
                RoutesGenerator.navigateToPageWithoutStack(
                  context,
                  Routes.homeRoutes,
                );
              }
            },
          ),
        ),
      ),
    );
  }
}

Widget LoginUi(
  BuildContext context,
  TextEditingController emailController,
  TextEditingController passwordController,
  GlobalKey<FormState> _formKey,
) {
  return Padding(
    padding: EdgeInsets.symmetric(horizontal: 20, vertical: 15),
    child: SingleChildScrollView(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Image.asset(introImg, fit: BoxFit.contain, height: 120, width: 200),
          CustomText(
            text: welcome,
            fontFamily: subHead,
            fontSize: 30,
            letterSpacing: 1.5,
            fontWeight: FontWeight.bold,
            color: secondary,
          ),
          SizedBox(height: 5),
          CustomText(
            text: signinToContinue,
            fontFamily: para,
            fontSize: 16,
            letterSpacing: 1.5,
            fontWeight: FontWeight.w600,
            color: neutral,
          ),
          SizedBox(height: 20),
          Form(
            key: _formKey,
            child: Column(
              children: [
                CustomTextFormField(
                  controller: emailController,
                  labelText: emailField,
                  prefixIcon: Icon(Icons.person_outline),
                  validator: (email) {
                    if (email!.isEmpty) {
                      return emailErr;
                    }
                    return null;
                  },
                ),
                SizedBox(height: 20),
                BlocBuilder<LoginBloc, LoginState>(
                  builder: (context, state) => CustomTextFormField(
                    controller: passwordController,
                    obscureText: state.isVisible!,
                    labelText: passwordField,
                    prefixIcon: Icon(Icons.lock_outline),
                    suffixIcon: IconButton(
                      onPressed: () {
                        context.read<LoginBloc>().add(
                          PasswordVisibilityEventButton(),
                        );
                      },
                      icon: Icon(
                        state.isVisible == false
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                      ),
                    ),
                    validator: (password) {
                      if (password!.isEmpty) {
                        return passwordErr;
                      }
                      return null;
                    },
                  ),
                ),
                SizedBox(height: 20),
                Align(
                  alignment: Alignment.centerRight,
                  child: GestureDetector(
                    onTap: () {
                      RoutesGenerator.navigateToPage(
                        context,
                        Routes.forgotPasswordRoutes,
                      );
                    },
                    child: CustomText(
                      text: forgotPass,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: primary,
                    ),
                  ),
                ),
                SizedBox(height: 25),
                CustomButton(
                  onPressed: () {
                    if (_formKey.currentState!.validate()) {
                      context.read<LoginBloc>().add(
                        LoginButtonEvent(
                          LoginRequestModel(
                            email: emailController.text,
                            password: passwordController.text,
                            fcm_token: NetworkService.fcmToken,
                          ),
                        ),
                      );
                    }
                  },
                  btnName: loginbtn,
                  textColor: white,
                  backgroundColor: primary,
                  fontSize: 22,
                  height: 60,
                  width: MediaQuery.of(context).size.width,
                  radius: 30,
                ),
                SizedBox(height: 25),
                Row(
                  children: [
                    Expanded(child: Divider(thickness: 1)),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8.0),
                      child: CustomText(
                        text: continueWith,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: neutral,
                        fontFamily: 'Oxygen',
                      ),
                    ),
                    Expanded(child: Divider(thickness: 1)),
                  ],
                ),
                SizedBox(height: 25),
                CustomButton(
                  onPressed: () {
                    context.read<LoginBloc>().add(LoginWithGoogleEvent());
                  },
                  btnName: google,
                  img: googleImg,
                  textColor: white,
                  fontSize: 22,
                  height: 60,
                  width: MediaQuery.of(context).size.width,
                  backgroundColor: secondary,
                  radius: 30,
                ),
                SizedBox(height: 35),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CustomText(
                      text: dontHaveAcc,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: neutral,
                      fontFamily: 'Oxygen',
                    ),
                    SizedBox(width: 10),
                    GestureDetector(
                      onTap: () {
                        RoutesGenerator.navigateToPage(
                          context,
                          Routes.signupRoutes,
                        );
                      },
                      child: CustomText(
                        text: register,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: primary,
                        fontFamily: 'Oxygen',
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
