import 'package:flutter/material.dart';

class NewTextField extends StatefulWidget {
  const NewTextField({
    super.key,
    this.alignment = Alignment.topCenter,
    this.height,
    this.width,
    required this.border,
    required this.controller,
    required this.hintText,
    required this.icon,
    this.focusNode,
    this.readOnly = false,
    required this.textColor,
    // required this.onChangeMethod,
  });
  final AlignmentGeometry alignment;
  final TextEditingController controller;
  final String hintText;
  final Widget icon;
  final double? height;
  final FocusNode? focusNode;
  final bool readOnly;
  final BoxBorder border;
  final double? width;
  final Color textColor;
  // final void Function(String) onChangeMethod;

  @override
  State<NewTextField> createState() => _NewTextFieldState();
}

class _NewTextFieldState extends State<NewTextField> {
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        if (widget.focusNode != null) {
          widget.focusNode!.requestFocus();
        }
      },
      child: Container(
        width: widget.width,
        margin: const EdgeInsets.all(8.0),
        decoration: BoxDecoration(
          border: widget.border,
          borderRadius: BorderRadius.circular(8),
        ),
        height: widget.height,
        child: Align(
          alignment: widget.alignment,
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              // onChanged: widget.onChangeMethod,
              readOnly: widget.readOnly,
              focusNode: widget.focusNode,
              maxLines: null,
              controller: widget.controller,
              style: TextStyle(color: widget.textColor),
              decoration: InputDecoration(
                hintText: widget.hintText,
                hintStyle: TextStyle(color: widget.textColor.withAlpha(150)),
                border: InputBorder.none,
                suffixIcon: widget.icon,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
