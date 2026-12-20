import 'package:material_ui/material_ui.dart';

import '../models/late_request_model.dart';
import '../theme/app_theme.dart';
import '../utils/date_formatter.dart';
import 'primary_button.dart';
import 'status_badge.dart';

/// Reusable card displaying a single late-return request for students or wardens.
class RequestCard extends StatelessWidget {
  const RequestCard({
    super.key,
    required this.request,
    this.showStudentDetails = true,
    this.onConfirmSafe,
    this.safeButtonLabel = "I'm Safe",
  });

  final LateRequest request;
  final bool showStudentDetails;
  final VoidCallback? onConfirmSafe;
  final String safeButtonLabel;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (showStudentDetails)
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          request.studentName,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${request.hostelBlock} • Room ${request.roomNumber}',
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  Expanded(
                    child: Text(
                      'Expected by ${request.expectedArrivalTime}',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                  ),
                const SizedBox(width: 8),
                StatusBadge(status: request.status),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.background,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                request.reason,
                style: const TextStyle(
                  fontSize: 14,
                  color: AppTheme.textPrimary,
                  height: 1.4,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 16,
              runSpacing: 6,
              children: [
                _MetaItem(
                  icon: Icons.access_time,
                  label: 'Expected: ${request.expectedArrivalTime}',
                ),
                _MetaItem(
                  icon: Icons.send_outlined,
                  label:
                      'Sent: ${DateFormatter.formatDateTime(request.submittedAt)}',
                ),
                if (request.arrivedAt != null)
                  _MetaItem(
                    icon: Icons.check_circle_outline,
                    label:
                        'Arrived: ${DateFormatter.formatDateTime(request.arrivedAt!)}',
                    color: AppTheme.safeText,
                  ),
              ],
            ),
            if (request.isPending && onConfirmSafe != null) ...[
              const SizedBox(height: 14),
              PrimaryButton(
                label: safeButtonLabel,
                icon: Icons.verified_user,
                backgroundColor: AppTheme.safeText,
                onPressed: onConfirmSafe,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _MetaItem extends StatelessWidget {
  const _MetaItem({
    required this.icon,
    required this.label,
    this.color = AppTheme.textSecondary,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: color),
        const SizedBox(width: 5),
        Flexible(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12.5,
              color: color,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}
