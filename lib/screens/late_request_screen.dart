import 'package:material_ui/material_ui.dart';

import '../services/hostel_safe_store.dart';
import '../theme/app_theme.dart';
import '../utils/date_formatter.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/primary_button.dart';
import '../widgets/responsive_scaffold.dart';

/// Form screen where a student enters the reason and expected arrival time
/// and submits a late return request to the warden.
class LateRequestScreen extends StatefulWidget {
  const LateRequestScreen({super.key});

  @override
  State<LateRequestScreen> createState() => _LateRequestScreenState();
}

class _LateRequestScreenState extends State<LateRequestScreen> {
  final _formKey = GlobalKey<FormState>();
  final _reasonController = TextEditingController();

  TimeOfDay _selectedTime = const TimeOfDay(hour: 22, minute: 30);

  static const _quickReasons = [
    'Library exam preparation',
    'Evening lab work',
    'Group project meeting',
    'Train / bus delay',
  ];

  static const _quickTimes = [
    TimeOfDay(hour: 22, minute: 30),
    TimeOfDay(hour: 23, minute: 0),
    TimeOfDay(hour: 23, minute: 30),
    TimeOfDay(hour: 0, minute: 0),
  ];

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );
    if (picked != null) {
      setState(() => _selectedTime = picked);
    }
  }

  void _submitRequest() {
    if (!_formKey.currentState!.validate()) return;

    final formattedTime = DateFormatter.formatTimeOfDay(_selectedTime);
    HostelSafeScope.of(context).submitLateRequest(
      reason: _reasonController.text,
      expectedArrivalTime: formattedTime,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Late return request sent (ETA: $formattedTime).'),
        behavior: SnackBarBehavior.floating,
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final formattedTime = DateFormatter.formatTimeOfDay(_selectedTime);

    return ResponsiveScaffold(
      title: 'Late Return Request',
      showBackButton: true,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Inform the Warden',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Share why you will be late and when you expect to reach the hostel.',
                    style: TextStyle(
                      fontSize: 13.5,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Quick Reasons',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _quickReasons.map((reason) {
                      return ActionChip(
                        label: Text(reason),
                        backgroundColor: AppTheme.navySoft,
                        side: const BorderSide(color: AppTheme.border),
                        labelStyle: const TextStyle(
                          color: AppTheme.navyPrimary,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                        ),
                        onPressed: () {
                          _reasonController.text = reason;
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                  CustomTextField(
                    controller: _reasonController,
                    label: 'Reason for Late Return',
                    hint: 'Describe your reason clearly...',
                    icon: Icons.edit_note,
                    maxLines: 3,
                    validator: (value) {
                      if (value == null || value.trim().length < 4) {
                        return 'Please enter a brief reason (at least 4 characters)';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Expected Arrival Time',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  InkWell(
                    onTap: _pickTime,
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.background,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppTheme.border),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.access_time,
                            color: AppTheme.navyPrimary,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              formattedTime,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.textPrimary,
                              ),
                            ),
                          ),
                          const Text(
                            'Change',
                            style: TextStyle(
                              color: AppTheme.navyPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _quickTimes.map((time) {
                      final isSelected = time.hour == _selectedTime.hour &&
                          time.minute == _selectedTime.minute;
                      return ChoiceChip(
                        label: Text(DateFormatter.formatTimeOfDay(time)),
                        selected: isSelected,
                        selectedColor: AppTheme.navyPrimary,
                        labelStyle: TextStyle(
                          color: isSelected
                              ? AppTheme.white
                              : AppTheme.textPrimary,
                          fontWeight: FontWeight.w600,
                          fontSize: 12.5,
                        ),
                        onSelected: (_) {
                          setState(() => _selectedTime = time);
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 24),
                  PrimaryButton(
                    label: 'Submit Request',
                    icon: Icons.send,
                    onPressed: _submitRequest,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
