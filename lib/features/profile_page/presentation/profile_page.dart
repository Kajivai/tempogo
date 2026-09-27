import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tempogo/core/routes/routes.dart';
import 'package:tempogo/core/routes/routes_generator.dart';
import 'package:tempogo/core/utils/color.dart';
import 'package:tempogo/core/utils/helper.dart';
import 'package:tempogo/core/utils/path.dart';
import 'package:tempogo/core/utils/string.dart';
import 'package:tempogo/features/profile_page/bloc/profile_bloc.dart';
import 'package:tempogo/features/profile_page/bloc/profile_event.dart';
import 'package:tempogo/features/profile_page/bloc/profile_state.dart';
import 'package:tempogo/shared_widgets/custom_button.dart';
import 'package:tempogo/shared_widgets/custom_text.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        automaticallyImplyLeading: false,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back_ios_new_outlined),
        ),
        title: Image.asset(
          introImg,
          fit: BoxFit.contain,
          height: 100,
          width: 100,
        ),
      ),
      body: SafeArea(
        child: BlocConsumer<ProfileBloc, ProfileState>(
          builder: (context, state) => Container(
            padding: EdgeInsets.symmetric(horizontal: 15, vertical: 25),
            color: white,
            height: MediaQuery.of(context).size.height,
            width: MediaQuery.of(context).size.width,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CustomText(
                  text: "Settings",
                  fontSize: 55,
                  fontWeight: FontWeight.w600,
                  fontFamily: subHead,
                  letterSpacing: 1.5,
                ),
                CustomText(
                  text: "Manage your app preferences and account security.",
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  color: Colors.black,
                  fontFamily: para,
                  letterSpacing: 1.5,
                ),
                SizedBox(height: 25),
                CustomText(
                  text: "Preferences",
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: primary,
                  letterSpacing: 1.5,
                ),
                Container(
                  width: MediaQuery.of(context).size.width,
                  padding: EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: bgColorForContainers,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 20,
                            backgroundColor: white,
                            child: Icon(
                              Icons.notifications_outlined,
                              color: primary,
                            ),
                          ),
                          SizedBox(width: 10),
                          RichText(
                            text: TextSpan(
                              text: "Notifications\n",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                color: Colors.black,
                                letterSpacing: 0.5,
                              ),
                              children: [
                                TextSpan(
                                  text: "Push & email alerts",
                                  style: TextStyle(
                                    fontWeight: FontWeight.w400,
                                    fontSize: 15,
                                    color: Colors.black,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Spacer(),
                CustomButton(
                  onPressed: () {
                    context.read<ProfileBloc>().add(LogoutEvent());
                  },
                  btnName: "Log Out",
                  textColor: white,
                  backgroundColor: Colors.red,
                  width: MediaQuery.of(context).size.width,
                  height: 60,
                ),
              ],
            ),
          ),
          listener: (context, state) {
            if (state.success!) {
              displayErrorSnackBar(state.msg!, context);
              RoutesGenerator.navigateToPageWithoutStack(
                context,
                Routes.loginRoutes,
              );
            } else {
              displayErrorSnackBar(state.msg!, context);
            }
          },
        ),
      ),
      bottomNavigationBar: BottomNavbar(context, 3),
    );
  }
}
