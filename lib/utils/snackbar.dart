import 'package:flutter/material.dart';

void showSuccess(BuildContext context, String message) {
  final messenger = ScaffoldMessenger.of(context);

  messenger.removeCurrentSnackBar();

  messenger.showSnackBar(
    SnackBar(
      behavior: SnackBarBehavior.floating,
      backgroundColor: Colors.black87,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      duration: const Duration(seconds: 2),
      content: Row(
        children: [
          Icon(
            Icons.check_circle_outline,
            color: Colors.white,
            size: 20,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(message),
          ),
        ],
      ),
    ),
  );
}
