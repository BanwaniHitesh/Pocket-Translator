import 'package:flutter/material.dart';

class NewTextField extends StatefulWidget {
  const NewTextField({
    super.key,
    required this.border,
    this.alignment = Alignment.topCenter,
    this.height,
    required this.controller,
    required this.hintText,
    required this.icon,
    this.focusNode,
    this.readOnly = false,
  });
  final AlignmentGeometry alignment;
  final TextEditingController controller;
  final String hintText;
  final IconButton icon;
  final double? height;
  final FocusNode? focusNode;
  final bool readOnly;
  final InputBorder border;

  @override
  State<NewTextField> createState() => _NewTextFieldState();
}

class _NewTextFieldState extends State<NewTextField> {
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: widget.height,
      child: Align(
        alignment: widget.alignment,
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: TextField(
            readOnly: widget.readOnly,
            focusNode: widget.focusNode,
            maxLines: null,
            controller: widget.controller,
            decoration: InputDecoration(
              hintText: widget.hintText,
              border: widget.border,
              suffixIcon: widget.icon,
            ),
          ),
        ),
      ),
    );
  }
}
