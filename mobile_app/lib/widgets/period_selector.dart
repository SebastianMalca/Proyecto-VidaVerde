import 'package:flutter/material.dart';

import '../core/chart_period.dart';
import '../core/theme.dart';

class PeriodSelector extends StatelessWidget {
  const PeriodSelector({
    super.key,
    required this.selected,
    required this.onChanged,
    this.compact = false,
  });

  final ChartPeriod selected;
  final ValueChanged<ChartPeriod> onChanged;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final children = [
      for (final period in ChartPeriod.values)
        if (compact)
          Padding(
            padding: const EdgeInsets.only(right: 2),
            child: _PeriodButton(
              label: period.compactLabel,
              active: period == selected,
              compact: true,
              onTap: () => onChanged(period),
            ),
          )
        else
          Expanded(
            child: _PeriodButton(
              label: period.label,
              active: period == selected,
              compact: false,
              onTap: () => onChanged(period),
            ),
          ),
    ];

    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: compact ? const Color(0xFFEDF1E9) : const Color(0xFFE8EEE3),
        borderRadius: BorderRadius.circular(compact ? 9 : 13),
        border: compact ? null : Border.all(color: const Color(0xFFDFE7D9)),
      ),
      child: Row(
        mainAxisSize: compact ? MainAxisSize.min : MainAxisSize.max,
        children: children,
      ),
    );
  }
}

class _PeriodButton extends StatelessWidget {
  const _PeriodButton({
    required this.label,
    required this.active,
    required this.compact,
    required this.onTap,
  });

  final String label;
  final bool active;
  final bool compact;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 7 : 8,
          vertical: compact ? 4 : 7,
        ),
        decoration: BoxDecoration(
          color: active ? AppColors.surface : Colors.transparent,
          borderRadius: BorderRadius.circular(compact ? 7 : 10),
          boxShadow: active
              ? const [
                  BoxShadow(
                    color: Color(0x17173B28),
                    blurRadius: 6,
                    offset: Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: compact ? 8 : 10,
            fontWeight: FontWeight.w800,
            color: active ? AppColors.ink : AppColors.muted,
            height: 1.1,
          ),
        ),
      ),
    );
  }
}
