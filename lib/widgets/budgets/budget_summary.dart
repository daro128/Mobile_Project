import 'package:flutter/material.dart';

import '../../services/budget_service.dart';
import '../../utils/format_money.dart';
import '../common/panel.dart';

class BudgetSummary extends StatelessWidget {
  final BudgetService budgets;
  final bool showTitle;
  const BudgetSummary(
      {super.key, required this.budgets, this.showTitle = false});

  @override
  Widget build(BuildContext context) {
    final summary = budgets.summarizeBudgets();
    final ratio = summary.total == 0 ? 0.0 : summary.spent / summary.total;
    final percent = '${(ratio * 100).round()}%';

    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (showTitle)
            const Padding(
              padding: EdgeInsets.only(bottom: 16),
              child: Text('Monthly Budget Summary'),
            ),
          Row(
            children: [
              SummaryValue(showTitle ? 'Total Budget' : 'Budget',
                  formatMoney(summary.total)),
              SummaryValue(showTitle ? 'Total Spent' : 'Spent',
                  formatMoney(summary.spent)),
              SummaryValue('Remaining', formatMoney(summary.remaining),
                  end: true),
            ],
          ),
          const SizedBox(height: 14),
          budgetProgress(ratio),
          const SizedBox(height: 10),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 8,
            children: [
              Text('$percent of monthly limit used'),
              if (!showTitle && summary.exceeded > 0)
                Text('${summary.exceeded} Over Budget'),
            ],
          ),
        ],
      ),
    );
  }
}

Widget budgetProgress(
  double ratio, {
  double height = 10,
}) {
  return LinearProgressIndicator(
    value: ratio.clamp(0, 1),
    minHeight: height,
    borderRadius: BorderRadius.circular(height),
    color: Colors.black87,
    backgroundColor: Colors.grey.shade300,
  );
}
