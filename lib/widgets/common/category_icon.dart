import 'package:flutter/material.dart';

import 'panel.dart';

class CategoryIcon extends StatelessWidget {
  final String? icon;
  final bool coffee;
  final double size;
  const CategoryIcon(this.icon,
      {super.key, this.coffee = false, this.size = 44});

  @override
  Widget build(BuildContext context) {
    IconData symbol;
    if (coffee) {
      symbol = Icons.local_cafe_outlined;
    } else {
      switch (icon) {
        case 'restaurant':
          symbol = Icons.restaurant;
          break;
        case 'bus':
          symbol = Icons.directions_car_outlined;
          break;
        case 'shopping_bag':
          symbol = Icons.shopping_bag_outlined;
          break;
        case 'movie':
          symbol = Icons.movie_outlined;
          break;
        case 'school':
          symbol = Icons.school_outlined;
          break;
        case 'more':
          symbol = Icons.more_horiz;
          break;
        case 'work':
          symbol = Icons.business_center_outlined;
          break;
        default:
          symbol = Icons.payments_outlined;
      }
    }
    return IconBadge(Icon(symbol, size: size / 2), size: size);
  }
}
