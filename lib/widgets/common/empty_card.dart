import 'package:flutter/material.dart';

class EmptyCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final Widget? action;

  const EmptyCard(
    this.icon,
    this.title,
    this.message, {
    super.key,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Icon(icon, size: 48, color: Colors.grey),
            const SizedBox(height: 12),
            Text(title, textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Text(message, textAlign: TextAlign.center),
            if (action != null)
              Padding(
                padding: const EdgeInsets.only(top: 16),
                child: action,
              ),
          ],
        ),
      ),
    );
  }
}
