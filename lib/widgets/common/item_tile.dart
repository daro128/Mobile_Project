import 'package:flutter/material.dart';

class ItemTile extends StatelessWidget {
  final Widget icon;
  final String title;
  final String subtitle;
  final String? amount;
  final VoidCallback? onTap;
  const ItemTile(this.icon, this.title, this.subtitle,
      {super.key, this.amount, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      child: ListTile(
        onTap: onTap,
        minTileHeight: 76,
        leading: icon,
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: amount == null
            ? null
            : SizedBox(
                width: 100,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerRight,
                  child: Text(amount!),
                ),
              ),
      ),
    );
  }
}
