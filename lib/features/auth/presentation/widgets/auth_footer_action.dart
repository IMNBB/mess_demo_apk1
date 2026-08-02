import 'package:flutter/material.dart';

class AuthFooterAction extends StatelessWidget {
  const AuthFooterAction({
    required this.message,
    required this.actionLabel,
    required this.onPressed,
    super.key,
  });

  final String message;
  final String actionLabel;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Flexible(child: Text(message)),
        TextButton(onPressed: onPressed, child: Text(actionLabel)),
      ],
    );
  }
}
