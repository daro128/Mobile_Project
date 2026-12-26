import 'package:flutter/material.dart';

import 'panel.dart';

class DetailsCard extends StatelessWidget {
  final String title;
  final List<Widget> rows;

  const DetailsCard(
    this.title,
    this.rows, {
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title),
          const SizedBox(height: 20),
          for (int index = 0; index < rows.length; index++) ...[
            if (index > 0) const Divider(height: 20),
            rows[index],
          ],
        ],
      ),
    );
  }
}

class InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const InfoRow(
    this.label,
    this.value, {
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      spacing: 8,
      runSpacing: 4,
      children: [
        Text(label),
        Text(value),
      ],
    );
  }
}
