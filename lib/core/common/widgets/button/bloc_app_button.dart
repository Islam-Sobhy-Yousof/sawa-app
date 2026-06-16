import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:sawa_app/core/common/cubit/usecase_cubit.dart';
import 'package:sawa_app/core/configs/constants/app_colors.dart';

class BlocAppButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;
  final Widget? prefixIcon;
  final Widget? postfixIcon;
  final double? width;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final bool hasBorder;
  final double prefixGap;
  final double postfixGap;

  const BlocAppButton({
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

    return BlocBuilder<UsecaseCubit, UsecaseState>(
      builder: (context, state) {
        if (state is UsecaseLoading) {
          return _loading();
        }
        return _initial();
      },
    );
  }

  Widget _initial() {
    return SizedBox(
      width: width ?? double.infinity,
      height: 50,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
            backgroundColor: backgroundColor,
            foregroundColor: foregroundColor,
            side: hasBorder
                ? BorderSide(
              color: Colors.grey.shade400,
              width: 1,
            )
                : null),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (prefixIcon != null) ...[
              prefixIcon!,
              SizedBox(width: prefixGap,),
            ],
            Text(text),
            if (postfixIcon != null) ...[
              SizedBox(width: postfixGap,),
              postfixIcon!,
            ],
          ],
        ),
      ),
    );
  }

  Widget _loading() {
    return SizedBox(
      width: width ?? double.infinity,
      height: 50,
      child: ElevatedButton(
          onPressed: null,
          style: ElevatedButton.styleFrom(
              backgroundColor: backgroundColor,
              foregroundColor: foregroundColor,
              disabledBackgroundColor: backgroundColor,
              disabledForegroundColor: foregroundColor,
              side: hasBorder
                  ? BorderSide(
                color: Colors.grey.shade400,
                width: 1,
              )
                  : null),
          child: Center(
            child: SpinKitPulse(
              color: backgroundColor == Colors.white60
                  ? AppColors.primary
                  : Colors.white,
            ),
          )),
    );
  }
}