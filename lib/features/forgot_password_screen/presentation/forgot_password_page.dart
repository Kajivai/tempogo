import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tempogo/core/routes/routes.dart';
import 'package:tempogo/core/routes/routes_generator.dart';
import 'package:tempogo/core/utils/color.dart';
import 'package:tempogo/core/utils/helper.dart';
import 'package:tempogo/core/utils/path.dart';
import 'package:tempogo/core/utils/status_util.dart';
import 'package:tempogo/core/utils/string.dart';
import 'package:tempogo/features/forgot_password_screen/bloc/forgot_password_bloc.dart';
import 'package:tempogo/features/forgot_password_screen/bloc/forgot_password_event.dart';
import 'package:tempogo/features/forgot_password_screen/bloc/forgot_password_state.dart';
import 'package:tempogo/features/signup_screen/bloc/signup_bloc.dart';
import 'package:tempogo/features/signup_screen/bloc/signup_event.dart';
import 'package:tempogo/features/signup_screen/bloc/signup_state.dart';
import 'package:tempogo/features/signup_screen/presentation/signup_page.dart';
import 'package:tempogo/shared_widgets/custom_button.dart';
import 'package:tempogo/shared_widgets/custom_text.dart';
import 'package:tempogo/shared_widgets/custom_textformfield.dart';

class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final CustomController customController = CustomController();
  final List<TextEditingController> _controllers = List.generate(
    6,
    (_) => TextEditingController(),
  );
  final List<FocusNode> _focusNodes = List.generate(6, (_) => FocusNode());

  @override
  void dispose() {
    for (var c in _controllers) {
      c.dispose();
    }
    for (var f in _focusNodes) {
      f.dispose();
    }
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
          child: BlocConsumer<ForgotPasswordBloc, ForgotPasswordState>(
            builder: (context, state) {
              if (state.otpCode == null) {
                return sendOTPUi(context, customController);
              } else if (state.otpCode != null &&
                  state.status == StatusUtil.success &&
                  state.resetPassword == false) {
                return verifyOTP(context, customController);
              } else if (state.resetPassword == true) {
                return resetPassword(context, customController);
              }
              return SizedBox();
            },
            listener: (context, state) {
              if (state.status == StatusUtil.success) {
                displaySnackBar(state.message!, context);
              } else if (state.status == StatusUtil.error) {
                displayErrorSnackBar(state.message!, context);
              } else if (state.status == StatusUtil.loading) {
                backdropfilter(context, MediaQuery.of(context).size.height);
              } else if (state.navigator == true) {
                RoutesGenerator.navigateToPageWithoutStack(
                  context,
                  Routes.loginRoutes,
                );
              }
            },
          ),
        ),
      ),
    );
  }

  Widget buildOtpBox(int index) {
    return SizedBox(
      width: 50,
      child: TextFormField(
        controller: _controllers[index],
        focusNode: _focusNodes[index],
        textAlign: TextAlign.center,
        keyboardType: TextInputType.number,
        maxLength: 1,
        decoration: InputDecoration(
          counterText: "", // hides length counter
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        ),
        onChanged: (value) {
          if (value.isNotEmpty && index < _focusNodes.length - 1) {
            _focusNodes[index + 1].requestFocus();
          }
          if (value.isEmpty && index > 0) {
            _focusNodes[index - 1].requestFocus();
          }
        },
      ),
    );
  }

  Widget sendOTPUi(BuildContext context, CustomController customController) {
    final _formKey = GlobalKey<FormState>();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 15),
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            Image.asset(introImg, fit: BoxFit.contain, height: 150),
            CustomText(
              text: "Forgot Password?",
              fontFamily: head,
              fontWeight: FontWeight.bold,
              color: primary,
              fontSize: 24,
              letterSpacing: 1.5,
            ),
            SizedBox(height: 10),
            CustomText(
              text: "Enter your email to receive a password reset link.",
              fontFamily: subHead,
              fontWeight: FontWeight.w500,
              color: secondary,
              fontSize: 20,
              letterSpacing: 1.5,
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 30),
            Align(
              alignment: Alignment.centerLeft,
              child: CustomText(
                text: "Email Address",
                fontFamily: subHead,
                fontWeight: FontWeight.bold,
                color: secondary,
                fontSize: 16,
                letterSpacing: 1.5,
              ),
            ),
            SizedBox(height: 10),
            CustomTextFormField(
              controller: customController.emailController,
              prefixIcon: Icon(Icons.email_outlined, color: secondary),
              labelText: "Email Address",
              validator: (email) {
                if (email!.isEmpty) {
                  return "Please provide email address.";
                }
                return null;
              },
              fillColor: Color.fromARGB(76, 120, 118, 129),
              filled: true,
            ),
            Expanded(child: SizedBox(height: 40)),
            CustomButton(
              onPressed: () {
                if (_formKey.currentState!.validate()) {
                  context.read<ForgotPasswordBloc>().add(
                    SendOTPEventButton(
                      email: customController.emailController.text,
                    ),
                  );
                }
              },
              btnName: "Send OTP",
              icon: Icon(Icons.arrow_forward, color: white),
              height: 60,
              width: MediaQuery.of(context).size.width,
            ),
            SizedBox(height: 40),
            GestureDetector(
              onTap: () {
                RoutesGenerator.navigateToPageWithoutStack(
                  context,
                  Routes.loginRoutes,
                );
              },
              child: CustomText(
                text: "Back to Login",
                fontFamily: subHead,
                fontWeight: FontWeight.bold,
                color: primary,
                fontSize: 18,
                letterSpacing: 1.5,
              ),
            ),
            Spacer(),
          ],
        ),
      ),
    );
  }

  Widget verifyOTP(BuildContext context, CustomController customController) {
    final _formKey = GlobalKey<FormState>();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 15),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Align(
              alignment: Alignment.center,
              child: Image.asset(introImg, fit: BoxFit.contain, height: 150),
            ),
            CustomText(
              text: "Verify OTP",
              fontFamily: head,
              fontWeight: FontWeight.bold,
              color: primary,
              fontSize: 24,
              letterSpacing: 1.5,
            ),
            SizedBox(height: 10),
            BlocBuilder<ForgotPasswordBloc, ForgotPasswordState>(
              builder: (context, state) => CustomText(
                text: "Enter the 6-digit code sent to ${state.email}",
                fontFamily: subHead,
                fontWeight: FontWeight.w500,
                color: secondary,
                fontSize: 20,
                letterSpacing: 1.5,
                textAlign: TextAlign.left,
              ),
            ),
            SizedBox(height: 30),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: List.generate(6, (index) => buildOtpBox(index)),
            ),
            SizedBox(height: 30),
            Row(
              children: [
                CustomText(
                  text: "Didn't receive it?",
                  fontFamily: subHead,
                  fontWeight: FontWeight.bold,
                  color: secondary,
                  fontSize: 16,
                  letterSpacing: 1.5,
                ),
                SizedBox(width: 10),
                GestureDetector(
                  onTap: () {
                    context.read<ForgotPasswordBloc>().add(
                      SendOTPEventButton(
                        email: customController.emailController.text,
                      ),
                    );
                  },
                  child: CustomText(
                    text: "Resend Code",
                    fontFamily: subHead,
                    fontWeight: FontWeight.bold,
                    color: primary,
                    fontSize: 16,
                    letterSpacing: 1.5,
                  ),
                ),
              ],
            ),
            Expanded(child: SizedBox(height: 40)),
            CustomButton(
              onPressed: () {
                if (_formKey.currentState!.validate()) {
                  context.read<ForgotPasswordBloc>().add(
                    VerifyOTPEvent(otp: _controllers.map((c) => c.text).join()),
                  );
                }
              },
              btnName: "Verify",
              icon: Icon(Icons.arrow_forward, color: white),
              height: 60,
              width: MediaQuery.of(context).size.width,
            ),
            SizedBox(height: 40),
            Align(
              alignment: Alignment.center,
              child: GestureDetector(
                onTap: () {
                  RoutesGenerator.navigateToPageWithoutStack(
                    context,
                    Routes.forgotPasswordRoutes,
                  );
                },
                child: CustomText(
                  text: "Back",
                  fontFamily: subHead,
                  fontWeight: FontWeight.bold,
                  color: primary,
                  fontSize: 18,
                  letterSpacing: 1.5,
                ),
              ),
            ),
            Spacer(),
          ],
        ),
      ),
    );
  }

  Widget resetPassword(
    BuildContext context,
    CustomController customController,
  ) {
    final _formKey = GlobalKey<FormState>();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 15),
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            Image.asset(introImg, fit: BoxFit.contain, height: 150),
            CustomText(
              text: "Create New Password",
              fontFamily: head,
              fontWeight: FontWeight.bold,
              color: primary,
              fontSize: 24,
              letterSpacing: 1.5,
            ),
            SizedBox(height: 10),
            CustomText(
              text: "Enter new password to reset/change previous password.",
              fontFamily: subHead,
              fontWeight: FontWeight.w500,
              color: secondary,
              fontSize: 20,
              letterSpacing: 1.5,
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 30),
            Align(
              alignment: Alignment.centerLeft,
              child: CustomText(
                text: "New Password",
                fontFamily: subHead,
                fontWeight: FontWeight.bold,
                color: secondary,
                fontSize: 16,
                letterSpacing: 1.5,
              ),
            ),
            SizedBox(height: 10),
            BlocBuilder<SignupBloc, SignupState>(
              builder: (context, state) {
                return CustomTextFormField(
                  controller: customController.passwordController,
                  obscureText: state.isVisible!,
                  labelText: passwordField,
                  prefixIcon: Icon(Icons.lock_outline),
                  suffixIcon: IconButton(
                    onPressed: () {
                      context.read<SignupBloc>().add(
                        PasswordVisibilityEventButton(
                          state.isVisible! ? false : true,
                        ),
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
                  fillColor: Color.fromARGB(76, 120, 118, 129),
                  filled: true,
                );
              },
            ),
            SizedBox(height: 20),
            Align(
              alignment: Alignment.centerLeft,
              child: CustomText(
                text: "Confirm Password",
                fontFamily: subHead,
                fontWeight: FontWeight.bold,
                color: secondary,
                fontSize: 16,
                letterSpacing: 1.5,
              ),
            ),
            SizedBox(height: 10),
            BlocBuilder<SignupBloc, SignupState>(
              builder: (context, state) {
                return CustomTextFormField(
                  controller: customController.confirmPasswordController,
                  obscureText: state.isVisible!,
                  labelText: confirmPasswordField,
                  prefixIcon: Icon(Icons.lock_outline),
                  suffixIcon: IconButton(
                    onPressed: () {
                      context.read<SignupBloc>().add(
                        PasswordVisibilityEventButton(
                          state.isVisible! ? false : true,
                        ),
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
                  fillColor: Color.fromARGB(76, 120, 118, 129),
                  filled: true,
                );
              },
            ),
            Expanded(child: SizedBox(height: 40)),
            CustomButton(
              onPressed: () {
                if (_formKey.currentState!.validate()) {
                  context.read<ForgotPasswordBloc>().add(
                    SendOTPEventButton(
                      email: customController.emailController.text,
                    ),
                  );
                }
              },
              btnName: "Update Password",
              icon: Icon(Icons.arrow_forward, color: white),
              height: 60,
              width: MediaQuery.of(context).size.width,
            ),

            Spacer(),
          ],
        ),
      ),
    );
  }
}
