import 'package:flutter/material.dart';

class BasicAppButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final Widget? prefixIcon;
  final Widget? postfixIcon;
  final double? width;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final bool hasBorder;
  final double prefixGap;
  final double postfixGap;

  const BasicAppButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.prefixIcon,
    this.postfixIcon,
    this.width,
    this.backgroundColor,
    this.foregroundColor,
    this.hasBorder = false,
    this.prefixGap = 15.0,
    this.postfixGap = 10.0,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width ?? double.infinity,
      height: 50,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: backgroundColor,
          foregroundColor: foregroundColor,
          side:
              hasBorder
                  ? BorderSide(color: Colors.black, width: 1.2)
                  : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (prefixIcon != null) ...[
              prefixIcon!,
              SizedBox(width: prefixGap),
            ],
            Text(text),
            if (postfixIcon != null) ...[
              SizedBox(width: postfixGap),
              postfixIcon!,
            ],
          ],
        ),
      ),
    );
  }
}