import 'package:flutter/material.dart';

class PzPasswordInput extends StatefulWidget {
  const PzPasswordInput({
    super.key,
    required this.controller,
    required this.label,
    this.errorText,
    this.textInputAction,
  });

  final TextEditingController controller;
  final String label;
  final String? errorText;
  final TextInputAction? textInputAction;

  @override
  State<PzPasswordInput> createState() => _PzPasswordInputState();
}

class _PzPasswordInputState extends State<PzPasswordInput> {
  bool _obscure = true;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: widget.controller,
      obscureText: _obscure,
      textInputAction: widget.textInputAction,
      decoration: InputDecoration(
        labelText: widget.label,
        errorText: widget.errorText,
        suffixIcon: IconButton(
          onPressed: () => setState(() => _obscure = !_obscure),
          icon: Icon(_obscure ? Icons.visibility_off : Icons.visibility),
        ),
      ),
    );
  }
}
