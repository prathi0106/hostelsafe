import 'package:material_ui/material_ui.dart';

import '../models/user_model.dart';
import '../services/hostel_safe_store.dart';
import '../theme/app_theme.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/primary_button.dart';
import '../widgets/responsive_scaffold.dart';

/// Authentication screen supporting Student Login, Student Registration,
/// and Warden Login.
class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _roomController = TextEditingController();
  final _blockController = TextEditingController();

  UserRole _selectedRole = UserRole.student;
  bool _isRegisterMode = false;
  bool _obscurePassword = true;
  String? _errorMessage;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _roomController.dispose();
    _blockController.dispose();
    super.dispose();
  }

  void _switchRole(UserRole role) {
    setState(() {
      _selectedRole = role;
      if (role == UserRole.warden) {
        _isRegisterMode = false;
      }
      _errorMessage = null;
    });
  }

  void _toggleAuthMode(bool register) {
    setState(() {
      _isRegisterMode = register;
      _errorMessage = null;
    });
  }

  void _fillDemoCredentials(UserRole role) {
    setState(() {
      _selectedRole = role;
      _isRegisterMode = false;
      _errorMessage = null;
      if (role == UserRole.student) {
        _emailController.text = 'student@hostelsafe.edu';
        _passwordController.text = 'password123';
      } else {
        _emailController.text = 'warden@hostelsafe.edu';
        _passwordController.text = 'warden123';
      }
    });
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final store = HostelSafeScope.of(context);
    String? error;

    if (_selectedRole == UserRole.student && _isRegisterMode) {
      error = store.registerStudent(
        name: _nameController.text,
        email: _emailController.text,
        password: _passwordController.text,
        roomNumber: _roomController.text,
        hostelBlock: _blockController.text,
      );
    } else {
      error = store.login(
        email: _emailController.text,
        password: _passwordController.text,
        role: _selectedRole,
      );
    }

    if (error != null) {
      setState(() => _errorMessage = error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isStudentRegister =
        _selectedRole == UserRole.student && _isRegisterMode;

    return MobileAppShell(
      child: Scaffold(
        backgroundColor: AppTheme.background,
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _BrandHeader(),
                const SizedBox(height: 20),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SegmentedButton<UserRole>(
                            segments: const [
                              ButtonSegment(
                                value: UserRole.student,
                                label: Text('Student'),
                                icon: Icon(Icons.school_outlined),
                              ),
                              ButtonSegment(
                                value: UserRole.warden,
                                label: Text('Warden'),
                                icon: Icon(Icons.admin_panel_settings_outlined),
                              ),
                            ],
                            selected: {_selectedRole},
                            onSelectionChanged: (selection) {
                              _switchRole(selection.first);
                            },
                          ),
                          if (_selectedRole == UserRole.student) ...[
                            const SizedBox(height: 16),
                            _AuthModeSwitch(
                              isRegisterMode: _isRegisterMode,
                              onChanged: _toggleAuthMode,
                            ),
                          ],
                          const SizedBox(height: 18),
                          if (isStudentRegister) ...[
                            CustomTextField(
                              controller: _nameController,
                              label: 'Full Name',
                              hint: 'e.g. Aarav Sharma',
                              icon: Icons.person_outline,
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'Please enter your full name';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 14),
                            Row(
                              children: [
                                Expanded(
                                  child: CustomTextField(
                                    controller: _blockController,
                                    label: 'Hostel Block',
                                    hint: 'Block A',
                                    icon: Icons.apartment_outlined,
                                    validator: (value) {
                                      if (value == null ||
                                          value.trim().isEmpty) {
                                        return 'Required';
                                      }
                                      return null;
                                    },
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: CustomTextField(
                                    controller: _roomController,
                                    label: 'Room No.',
                                    hint: '204',
                                    icon: Icons.door_front_door_outlined,
                                    validator: (value) {
                                      if (value == null ||
                                          value.trim().isEmpty) {
                                        return 'Required';
                                      }
                                      return null;
                                    },
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                          ],
                          CustomTextField(
                            controller: _emailController,
                            label: 'Email Address',
                            hint: _selectedRole == UserRole.student
                                ? 'student@hostelsafe.edu'
                                : 'warden@hostelsafe.edu',
                            icon: Icons.email_outlined,
                            keyboardType: TextInputType.emailAddress,
                            validator: (value) {
                              final text = value?.trim() ?? '';
                              if (text.isEmpty || !text.contains('@')) {
                                return 'Enter a valid email address';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 14),
                          CustomTextField(
                            controller: _passwordController,
                            label: 'Password',
                            hint: 'Minimum 6 characters',
                            icon: Icons.lock_outline,
                            obscureText: _obscurePassword,
                            suffixIcon: IconButton(
                              onPressed: () {
                                setState(() {
                                  _obscurePassword = !_obscurePassword;
                                });
                              },
                              icon: Icon(
                                _obscurePassword
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                              ),
                            ),
                            validator: (value) {
                              if (value == null || value.length < 6) {
                                return 'Password must be at least 6 characters';
                              }
                              return null;
                            },
                          ),
                          if (_errorMessage != null) ...[
                            const SizedBox(height: 14),
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: AppTheme.danger.withValues(alpha: 0.08),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                _errorMessage!,
                                style: const TextStyle(
                                  color: AppTheme.danger,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                          const SizedBox(height: 18),
                          PrimaryButton(
                            label: isStudentRegister
                                ? 'Create Student Account'
                                : _selectedRole == UserRole.student
                                    ? 'Login as Student'
                                    : 'Login as Warden',
                            icon: isStudentRegister
                                ? Icons.person_add_alt_1
                                : Icons.login,
                            onPressed: _submit,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                _DemoAccessCard(
                  onFillStudent: () =>
                      _fillDemoCredentials(UserRole.student),
                  onFillWarden: () => _fillDemoCredentials(UserRole.warden),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BrandHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppTheme.navyPrimary,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.white.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.shield_outlined,
              color: AppTheme.white,
              size: 30,
            ),
          ),
          const SizedBox(width: 14),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'HostelSafe',
                  style: TextStyle(
                    color: AppTheme.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Late return notices & safe arrival check-ins',
                  style: TextStyle(
                    color: Color(0xFFD6E2F5),
                    fontSize: 13.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AuthModeSwitch extends StatelessWidget {
  const _AuthModeSwitch({
    required this.isRegisterMode,
    required this.onChanged,
  });

  final bool isRegisterMode;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppTheme.background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: _ModeTab(
              label: 'Login',
              selected: !isRegisterMode,
              onTap: () => onChanged(false),
            ),
          ),
          Expanded(
            child: _ModeTab(
              label: 'Register',
              selected: isRegisterMode,
              onTap: () => onChanged(true),
            ),
          ),
        ],
      ),
    );
  }
}

class _ModeTab extends StatelessWidget {
  const _ModeTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(9),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: selected ? AppTheme.navyPrimary : Colors.transparent,
          borderRadius: BorderRadius.circular(9),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            color: selected ? AppTheme.white : AppTheme.textSecondary,
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
      ),
    );
  }
}

class _DemoAccessCard extends StatelessWidget {
  const _DemoAccessCard({
    required this.onFillStudent,
    required this.onFillWarden,
  });

  final VoidCallback onFillStudent;
  final VoidCallback onFillWarden;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Quick Demo Accounts',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Use one click to fill demo credentials and explore the app:',
              style: TextStyle(
                fontSize: 12.5,
                color: AppTheme.textSecondary,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: PrimaryButton(
                    label: 'Fill Student',
                    outlined: true,
                    onPressed: onFillStudent,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: PrimaryButton(
                    label: 'Fill Warden',
                    outlined: true,
                    onPressed: onFillWarden,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
