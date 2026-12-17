import 'package:flutter/material.dart';

import '../core/formatters.dart';
import '../core/theme.dart';
import '../models/sensor.dart';
import 'sensor_icon.dart';

class AlertTile extends StatelessWidget {
  const AlertTile({
    super.key,
    required this.alert,
    required this.unread,
    this.onTap,
    this.compact = false,
  });

  final AlertEvent alert;
  final bool unread;
  final VoidCallback? onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final resolvedColor =
        alert.resolved ? AppColors.tealDark : alert.kind.accent;
    final resolvedBackground =
        alert.resolved ? AppColors.mint : alert.kind.soft;
    final icon =
        alert.resolved ? Icons.check_circle_outline_rounded : alert.kind.icon;

    return Container(
      margin: EdgeInsets.only(bottom: compact ? 8 : 9),
      decoration: BoxDecoration(
        color: unread ? const Color(0xFFFFFDF8) : AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: unread ? const Color(0xFFF0DFBE) : AppColors.line,
        ),
        boxShadow: AppColors.cardShadow,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.all(compact ? 12 : 13),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TintedIcon(
                  icon: icon,
                  color: resolvedColor,
                  background: resolvedBackground,
                  size: compact ? 32 : 35,
                  iconSize: 17,
                  radius: 11,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              alert.title,
                              style: TextStyle(
                                fontSize: compact ? 10.5 : 10.5,
                                fontWeight: FontWeight.w800,
                                color: AppColors.ink,
                              ),
                            ),
                          ),
                          if (compact)
                            Padding(
                              padding: const EdgeInsets.only(left: 6, top: 1),
                              child: Text(
                                timeAgo(alert.occurredAt),
                                style: const TextStyle(
                                  fontSize: 7.5,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.mutedLight,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        alert.detail,
                        maxLines: compact ? 2 : 3,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 8.8,
                          height: 1.45,
                          color: AppColors.muted,
                        ),
                      ),
                      if (!compact) ...[
                        const SizedBox(height: 5),
                        Text(
                          '${timeAgo(alert.occurredAt)} · '
                          '${alert.resolved ? 'Resuelto' : 'Activo'}',
                          style: const TextStyle(
                            fontSize: 7.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.mutedLight,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (unread)
                  Container(
                    width: 7,
                    height: 7,
                    margin: const EdgeInsets.only(top: 4, left: 6),
                    decoration: const BoxDecoration(
                      color: AppColors.amber,
                      shape: BoxShape.circle,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
