import 'package:flutter/material.dart';
enum TextFieldType { passwordField, normal }
class BasicAppTextfield extends StatefulWidget {
  final String? hintText;
  final TextFieldType fieldType;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String? Function(String?)? validator;
  final void Function(String)? onChanged;
  final TextInputType keyboardType;
  final AutovalidateMode autovalidateMode;
  final Widget? suffixIcon;
  final Widget? prefixIcon;
  final void Function()? onTap;
  final bool readOnly;
  final int? maxLines;
  const BasicAppTextfield({
    super.key,
    this.hintText,
    this.controller,
    this.focusNode,
    this.validator,
    this.keyboardType = TextInputType.text,
    this.autovalidateMode = AutovalidateMode.disabled,
    this.prefixIcon,
    this.suffixIcon,
    this.onChanged,
    this.fieldType = TextFieldType.normal,
    this.onTap,
    this.readOnly = false,
    this.maxLines = 1, 
  });

  @override
  State<BasicAppTextfield> createState() => _MyTextFieldState();
}

class _MyTextFieldState extends State<BasicAppTextfield> {
  bool _isObsecure = true;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.controller,
      focusNode: widget.focusNode,
      keyboardType: widget.keyboardType,
      validator: widget.validator,
      autovalidateMode: widget.autovalidateMode,
      onChanged: widget.onChanged,
      onTap: widget.onTap,
      readOnly: widget.readOnly,
      maxLines: widget.maxLines,
      mouseCursor:
          widget.readOnly ? SystemMouseCursors.click : SystemMouseCursors.text,
      decoration: InputDecoration(
        errorStyle: TextStyle(overflow: TextOverflow.visible),
        hintText: widget.hintText,
        hintStyle: TextStyle(color: Colors.grey[600]),
        prefixIcon: widget.prefixIcon ?? _suffixIcon(widget.fieldType),
        suffixIcon: widget.suffixIcon,
      ),
      obscureText:
          widget.fieldType == TextFieldType.passwordField ? _isObsecure : false,
    );

  }

  Widget? _suffixIcon(TextFieldType fieldType) {
    return switch (fieldType) {
      TextFieldType.passwordField =>
        (_isObsecure
            ? _myIconButton(Icon(Icons.visibility_off))
            : _myIconButton(Icon(Icons.visibility))),
      _ => null,
    };
  }

  Widget _myIconButton(Widget icon) {
    return IconButton(onPressed: _toggleIsObsecure, icon: icon);
  }

  void _toggleIsObsecure() {
    setState(() {
      _isObsecure = !_isObsecure;
    });
  }
}