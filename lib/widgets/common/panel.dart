import 'package:flutter/material.dart';

class Panel extends StatelessWidget {
  final Widget child;

  const Panel({
    super.key,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.blueGrey,
      child: Padding(padding: const EdgeInsets.all(20), child: child),
    );
  }
}

class IconBadge extends StatelessWidget {
  final Widget child;
  final double size;
  const IconBadge(this.child, {super.key, this.size = 44});

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: Center(child: child),
    );
  }
}

class SummaryValue extends StatelessWidget {
  final String label;
  final String value;
  final bool end;

  const SummaryValue(
    this.label,
    this.value, {
    super.key,
    this.end = false,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment:
            end ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Text(label),
          const SizedBox(height: 3),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(value),
          ),
        ],
      ),
    );
  }
}
