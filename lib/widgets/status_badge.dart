import 'package:material_ui/material_ui.dart';

import '../models/late_request_model.dart';
import '../theme/app_theme.dart';

/// Pill badge showing whether a late return request is Pending or Safe.
class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.status,
  });

  final RequestStatus status;

  @override
  Widget build(BuildContext context) {
    final isPending = status == RequestStatus.pending;
    final bgColor = isPending ? AppTheme.pendingBg : AppTheme.safeBg;
    final textColor = isPending ? AppTheme.pendingText : AppTheme.safeText;
    final label = isPending ? 'Pending' : 'Safe';
    final icon = isPending ? Icons.schedule : Icons.verified_user_outlined;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: textColor),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              color: textColor,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
