import 'package:flutter/material.dart';

class CustomButton extends StatelessWidget {
  CustomButton({
    super.key,
    required this.onPressed,
    required this.btnName,
    this.backgroundColor,
    this.decoration,
    this.fontSize,
    this.fontWeight,
    this.letterSpacing,
    this.overflow,
    this.textColor,
    this.wordSpacing,
    this.icon,
    this.radius,
    this.height,
    this.width,
    this.img,
  });
  void Function()? onPressed;
  String? img;
  String? btnName;
  Color? backgroundColor, textColor;
  FontWeight? fontWeight;
  double? fontSize, letterSpacing, wordSpacing, width, height;
  TextDecoration? decoration;
  TextOverflow? overflow;
  Icon? icon;
  double? radius;
  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        fixedSize: (height == null || width == null)
            ? Size(MediaQuery.of(context).size.width, 45)
            : Size(width!, height!),
        backgroundColor: backgroundColor ?? Color(0xff3525CD),
        foregroundColor: textColor ?? Colors.white,
        textStyle: TextStyle(
          color: textColor ?? Colors.white,
          fontWeight: fontWeight ?? .bold,
          fontSize: fontSize ?? 16,
          letterSpacing: letterSpacing,
          wordSpacing: wordSpacing,
          decoration: decoration ?? .none,
          overflow: overflow,
        ),

        shape: RoundedRectangleBorder(
          borderRadius: (radius == null)
              ? BorderRadius.circular(12)
              : BorderRadius.circular(radius!),
        ),
      ),
      child: (btnName != null && img != null && icon != null)
          ? Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Image.asset(img!, height: height ?? 45, fit: BoxFit.contain),
                Text(btnName!),
                const SizedBox(width: 10),
                icon!,
              ],
            )
          : (btnName != null && img != null)
          ? Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset(img!, fit: BoxFit.cover, width: 30, height: 30),
                const SizedBox(width: 10),
                Text(btnName!),
              ],
            )
          : (btnName != null && icon != null)
          ? Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [Text(btnName!), const SizedBox(width: 10), icon!],
            )
          : Text(btnName ?? ""),
    );
  }
}
