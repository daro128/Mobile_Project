import 'package:flutter/material.dart';

class SimulatorButton extends StatelessWidget {
  final bool active;
  final VoidCallback onToggle;

  const SimulatorButton({
    super.key,
    required this.active,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      style: TextButton.styleFrom(foregroundColor: Colors.black),
      onPressed: onToggle,
      icon: Icon(active ? Icons.pause : Icons.play_arrow, size: 18),
      label: Text(active ? 'Simulator Active' : 'Simulator Paused'),
    );
  }
}
