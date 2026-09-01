import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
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

backdropfilter(BuildContext context) {
  return Center(
    child: SizedBox(
      height: MediaQuery.of(context).size.height,
      width: MediaQuery.of(context).size.width,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 4, sigmaY: 3),
        child: Stack(
          children: [
            Center(child: SpinKitCircle(color: secondary, size: 60)),
            Container(
              height: MediaQuery.of(context).size.height,
              color: const Color.fromARGB(51, 255, 255, 255),
            ),
          ],
        ),
      ),
    ),
  );
}

Widget AppName() {
  return Image.asset(introImg, fit: BoxFit.contain, height: 120, width: 200);
}
