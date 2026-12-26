import 'package:flutter/material.dart';

import '../common/panel.dart';

class BalanceCard extends StatelessWidget {
  final String title;
  final String amount;
  final String leftLabel;
  final String leftValue;
  final String rightLabel;
  final String rightValue;

  const BalanceCard(
      {super.key,
      required this.title,
      required this.amount,
      required this.leftLabel,
      required this.leftValue,
      required this.rightLabel,
      required this.rightValue});

  @override
  Widget build(BuildContext context) {
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(amount),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              SummaryValue(leftLabel, leftValue),
              SummaryValue(rightLabel, rightValue, end: true),
            ],
          ),
        ],
      ),
    );
  }
}
