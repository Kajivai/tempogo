import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:google_nav_bar/google_nav_bar.dart';
import 'package:tempogo/core/routes/routes.dart';
import 'package:tempogo/core/routes/routes_generator.dart';
import 'package:tempogo/core/utils/color.dart';
import 'package:tempogo/core/utils/path.dart';
import 'package:tempogo/core/utils/string.dart';
import 'package:tempogo/shared_widgets/custom_text.dart';

void displaySnackBar(String msg, BuildContext context) {
  var snackbar = SnackBar(
    content: Text(msg, style: TextStyle(color: Colors.black)),
    duration: Duration(seconds: 3),
    backgroundColor: Colors.greenAccent,
  );
  ScaffoldMessenger.of(context).showSnackBar(snackbar);
}

void displayErrorSnackBar(String msg, BuildContext context) {
  var snackbar = SnackBar(
    content: Text(msg, style: TextStyle(color: Colors.white)),
    duration: Duration(seconds: 3),
    backgroundColor: Colors.red,
  );
  ScaffoldMessenger.of(context).showSnackBar(snackbar);
}

backdropfilter(BuildContext context, double height) {
  return Center(
    child: SizedBox(
      height: height,
      width: MediaQuery.of(context).size.width,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 4, sigmaY: 3),
        child: Stack(
          children: [
            Center(child: SpinKitCircle(color: secondary, size: 60)),
            Container(
              height: height,
              color: const Color.fromARGB(51, 255, 255, 255),
            ),
          ],
        ),
      ),
    ),
  );
}

Widget BottomNavbar(BuildContext context, int index) {
  return SizedBox(
    height: 80,
    child: Padding(
      padding: const EdgeInsets.all(8.0),
      child: GNav(
        style: GnavStyle.oldSchool,
        selectedIndex: index,
        onTabChange: (value) {
          if (value == 0) {
            RoutesGenerator.navigateToPage(context, Routes.homeRoutes);
          } else if (value == 1) {
            RoutesGenerator.navigateToPage(
              context,
              Routes.notificationPageRoute,
            );
          } else if (value == 3) {
            RoutesGenerator.navigateToPage(
              context,
              Routes.profilePageRoute,
            );
          }
        },
        rippleColor: Color(0xFF0288D1), // tab button ripple color when pressed
        hoverColor: Color(0xFF03A9F4), // tab button hover color
        haptic: true, // haptic feedback
        tabBorderRadius: 12,
        tabActiveBorder: Border.all(
          color: Colors.transparent,
          width: 1,
        ), // tab button border
        tabBorder: Border.all(
          color: Colors.transparent,
          width: 1,
        ), // tab button border
        // tab button shadow
        curve: Curves.easeOutExpo, // tab animation curves
        duration: Duration(milliseconds: 700), // tab animation duration
        gap: 8, // the tab button gap between icon and text
        color: Colors.grey[800], // unselected icon color
        activeColor: primary, // selected icon and text color
        iconSize: 28, // tab button icon size
        tabBackgroundColor: primary.withOpacity(
          0.1,
        ), // selected tab background color
        padding: EdgeInsets.symmetric(horizontal: 20, vertical: 5),
        // navigation bar padding
        tabs: [
          GButton(icon: Icons.home, text: 'Home'),
          GButton(icon: Icons.notifications, text: 'Notifications'),
          GButton(icon: Icons.search, text: 'Search'),
          GButton(icon: Icons.person, text: 'Profile'),
        ],
      ),
    ),
  );
}

Widget AppName() {
  return Image.asset(introImg, fit: BoxFit.contain, height: 120, width: 200);
}
