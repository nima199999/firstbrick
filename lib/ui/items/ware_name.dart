import 'package:flutter/material.dart';
import 'package:khesht/models/color_model.dart' as m;
import 'package:khesht/models/ware_model.dart';
import 'package:khesht/utils/theme.dart';

class WareName extends StatelessWidget {
  final Ware ware;
  final m.Color? color;
  final bool compact;

  const WareName({
    required this.ware,
    this.color,
    this.compact = false,
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          compact
              ? ware.nameWithCategoryWithColor(color)
              : ware.nameWithColor(color),
          style: compact
              ? AppTheme.bodySmall(context)
              : AppTheme.titleMedium(context),
        ),
        if (!compact)
          Text(
            ware.category?.fullName ?? "",
            style: AppTheme.bodySmall(context),
          ),
      ],
    );
  }
}
