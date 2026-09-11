import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tempogo/core/routes/routes.dart';
import 'package:tempogo/core/routes/routes_generator.dart';
import 'package:tempogo/core/utils/color.dart';
import 'package:tempogo/core/utils/path.dart';
import 'package:tempogo/core/utils/string.dart';
import 'package:tempogo/features/onboarding_screen/bloc/onboarding_bloc.dart';
import 'package:tempogo/features/onboarding_screen/bloc/onboarding_event.dart';
import 'package:tempogo/features/onboarding_screen/bloc/onboarding_state.dart';
import 'package:tempogo/shared_widgets/custom_button.dart';
import 'package:tempogo/shared_widgets/custom_text.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: BlocConsumer<OnboardingBloc, OnboardingState>(
          builder: (context, state) => Container(
            height: MediaQuery.of(context).size.height,
            width: MediaQuery.of(context).size.width,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 20.0,
                vertical: 15.0,
              ),
              child: Column(
                children: [
                  Align(
                    alignment: Alignment.centerRight,
                    child: GestureDetector(
                      onTap: () {
                        context.read<OnboardingBloc>().add(SkipButtonEvent());
                        RoutesGenerator.navigateToPageWithoutStack(
                          context,
                          Routes.loginRoutes,
                        );
                      },
                      child: CustomText(
                        text: skip,
                        fontSize: 20,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ),
                  Expanded(child: SizedBox(height: 30)),
                  CustomText(
                    text: appName,
                    fontFamily: 'Marcellus',
                    fontSize: 40,
                    letterSpacing: 1.5,
                    fontWeight: FontWeight.bold,
                    color: primary,
                  ),
                  SizedBox(height: 30),
                  SizedBox(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: Image.asset(
                        state.onboardNo == 0
                            ? fastReliablleImg
                            : state.onboardNo == 1
                            ? sharedPrivateImg
                            : paymentImg,
                        fit: BoxFit.cover,
                        width: MediaQuery.of(context).size.width,
                      ),
                    ),
                  ),
                  SizedBox(height: 30),
                  CustomText(
                    text: state.onboardNo == 0
                        ? topic1
                        : state.onboardNo == 1
                        ? topic2
                        : topic3,
                    fontFamily: 'Alegreya',
                    fontSize: 24,
                    letterSpacing: 1.5,
                    fontWeight: FontWeight.bold,
                    color: secondary,
                  ),
                  SizedBox(height: 30),
                  CustomText(
                    text: state.onboardNo == 0
                        ? para1
                        : state.onboardNo == 1
                        ? para2
                        : para3,
                    fontFamily: 'Oxygen',
                    fontSize: 16,
                    letterSpacing: 1.5,
                    fontWeight: FontWeight.w600,
                    color: neutral,
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 60),
                  CustomButton(
                    btnName: state.onboardNo == 2 ? "Get Started" : "Next",
                    backgroundColor: primary,
                    textColor: white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    width: MediaQuery.of(context).size.width,
                    height: 60,
                    icon: Icon(
                      Icons.arrow_forward,
                      fontWeight: FontWeight.bold,
                      size: 24,
                    ),
                    radius: 30,
                    onPressed: () {
                      if (state.onboardNo! <= 2) {
                        context.read<OnboardingBloc>().add(
                          OnboardingButtonEvent(),
                        );
                      }
                    },
                  ),

                  SizedBox(height: 30),

                  Align(
                    alignment: Alignment.center,
                    child: GestureDetector(
                      onTap: () {
                        context.read<OnboardingBloc>().add(SkipButtonEvent());
                        RoutesGenerator.navigateToPageWithoutStack(
                          context,
                          Routes.loginRoutes,
                        );
                      },
                      child: CustomText(
                        text: skip,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: secondary,
                      ),
                    ),
                  ),
                  Expanded(child: SizedBox()),
                ],
              ),
            ),
          ),
          listener: (context, state) {
            if (state.onboardNo! > 2) {
              RoutesGenerator.navigateToPageWithoutStack(
                context,
                Routes.loginRoutes,
              );
            }
          },
        ),
      ),
    );
  }
}
