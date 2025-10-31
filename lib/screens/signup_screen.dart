import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'success_screen.dart';
import '../widgets/password_strength_meter.dart';
import '../widgets/progress_tracker.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();

  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _dob = TextEditingController();

  bool _isPasswordVisible = false;
  bool _isLoading = false;

  // Avatar selection (emoji so we need no assets)
  final List<String> _avatars = ['🦊', '🐼', '🐯', '🐧', '🐸'];
  int? _selectedAvatarIndex;

  // Bounce on valid input
  bool _validName = false;
  bool _validEmail = false;
  bool _validDob = false;
  bool _validPassword = false;

  // Shake on invalid submit
  late AnimationController _shakeCtrl;
  late Animation<double> _shakeAnim;

  // Progress (5 milestones: name, email, dob, password, avatar)
  double _progress = 0.0;
  String _milestoneMsg = '';

  @override
  void initState() {
    super.initState();
    _shakeCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
    _shakeAnim = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _shakeCtrl, curve: Curves.elasticIn),
    );
    _name.addListener(_onFieldChange);
    _email.addListener(_onFieldChange);
    _dob.addListener(_onFieldChange);
    _password.addListener(_onFieldChange);
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _dob.dispose();
    _shakeCtrl.dispose();
    super.dispose();
  }

  // --- Helpers ---
  void _onFieldChange() {
    setState(() {
      _validName = _name.text.trim().isNotEmpty;
      _validEmail = _isValidEmail(_email.text.trim());
      _validDob = _dob.text.trim().isNotEmpty;
      _validPassword = _password.text.length >= 6;
      _updateProgress();
    });

    // bounce haptics on transitions from invalid -> valid
    HapticFeedback.selectionClick();
  }

  bool _isValidEmail(String v) => v.contains('@') && v.contains('.');

  void _onAvatarTap(int i) {
    setState(() {
      _selectedAvatarIndex = i;
      _updateProgress();
    });
    HapticFeedback.lightImpact(); // BONUS: haptic per milestone/interaction
  }

  void _updateProgress() {
    int completed = 0;
    if (_validName) completed++;
    if (_validEmail) completed++;
    if (_validDob) completed++;
    if (_validPassword) completed++;
    if (_selectedAvatarIndex != null) completed++;

    final newProgress = completed / 5.0;
    final prev = _progress;
    _progress = newProgress;

    // milestone messages at 25/50/75/100
    List<double> marks = [0.25, 0.50, 0.75, 1.0];
    for (final m in marks) {
      if (prev < m && _progress >= m) {
        String msg = switch (m) {
          0.25 => "Great start! 🎯",
          0.50 => "Halfway there! 🏃",
          0.75 => "Almost done! 🔥",
          1.0 => "Ready for adventure! 🚀",
          _ => ""
        };
        _showMilestone(msg);
        break;
      }
    }
  }

  void _showMilestone(String msg) {
    setState(() => _milestoneMsg = msg);
    HapticFeedback.mediumImpact(); // BONUS: haptic feedback on milestone
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg, style: const TextStyle(fontWeight: FontWeight.bold)),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 1),
      ),
    );
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(2005, 1, 1),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      _dob.text = "${picked.day}/${picked.month}/${picked.year}";
    }
  }

  void _shake() {
    _shakeCtrl.forward(from: 0);
    HapticFeedback.heavyImpact(); // BONUS: shake + haptic on invalid submit
  }

  // Badges
  List<String> _computeBadges(double strengthScore) {
    final now = DateTime.now();
    final badges = <String>[];
    if (strengthScore >= 0.75) badges.add("Strong Password Master");
    if (now.hour < 12) badges.add("The Early Bird Special");
    if (_progress >= 1.0) badges.add("Profile Completer");
    return badges;
  }

  void _submit() {
    // sequential guidance: validate fields in a guided order
    if (_name.text.trim().isEmpty ||
        !_isValidEmail(_email.text.trim()) ||
        _dob.text.trim().isEmpty ||
        _password.text.trim().length < 6 ||
        _selectedAvatarIndex == null) {
      _shake();
      // helpful tooltip-ish snack
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Fix the highlighted fields to continue ✋"),
          duration: Duration(seconds: 1),
        ),
      );
      return;
    }

    setState(() => _isLoading = true);
    Future.delayed(const Duration(seconds: 2), () {
      if (!mounted) return;
      setState(() => _isLoading = false);

      final strength = PasswordStrengthMeter.score(_password.text);
      final badges = _computeBadges(strength);
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => SuccessScreen(
            userName: _name.text.trim(),
            avatarEmoji: _avatars[_selectedAvatarIndex!],
            badges: badges,
          ),
        ),
      );
    });
  }

  // --- UI ---
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Your Account 🎉'),
        backgroundColor: Colors.deepPurple,
        elevation: 0,
      ),
      body: AnimatedBuilder(
        animation: _shakeCtrl,
        builder: (context, child) {
          final dx = math.sin(_shakeAnim.value * math.pi * 4) * 12; // shake
          return Transform.translate(offset: Offset(dx, 0), child: child);
        },
        child: Padding(
          padding: const EdgeInsets.all(18.0),
          child: SingleChildScrollView(
            child: Column(
              children: [
                // Header card
                AnimatedContainer(
                  duration: const Duration(milliseconds: 400),
                  curve: Curves.easeInOut,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.deepPurple[100],
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.tips_and_updates, color: Colors.deepPurple[800]),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Complete your adventure profile!',
                          style: TextStyle(
                            color: Colors.deepPurple[800],
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Progress tracker
                ProgressTracker(
                  progress: _progress,
                  milestoneMessage: _milestoneMsg,
                ),
                const SizedBox(height: 16),

                Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      // Name
                      _BounceWrapper(
                        enabled: _validName,
                        child: TextFormField(
                          controller: _name,
                          decoration: _decoration(
                            label: 'Adventure Name',
                            icon: Icons.person,
                            valid: _validName,
                          ),
                          validator: (v) =>
                              (v == null || v.trim().isEmpty) ? 'What should we call you?' : null,
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Email
                      _BounceWrapper(
                        enabled: _validEmail,
                        child: TextFormField(
                          controller: _email,
                          keyboardType: TextInputType.emailAddress,
                          decoration: _decoration(
                            label: 'Email Address',
                            icon: Icons.email,
                            valid: _validEmail,
                          ),
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) {
                              return 'We need your email for adventure updates!';
                            }
                            if (!_isValidEmail(v.trim())) {
                              return "Oops! That doesn't look like a valid email";
                            }
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(height: 14),

                      // DOB
                      _BounceWrapper(
                        enabled: _validDob,
                        child: TextFormField(
                          controller: _dob,
                          readOnly: true,
                          onTap: _selectDate,
                          decoration: _decoration(
                            label: 'Date of Birth',
                            icon: Icons.calendar_today,
                            valid: _validDob,
                          ).copyWith(
                            suffixIcon: IconButton(
                              icon: const Icon(Icons.date_range),
                              onPressed: _selectDate,
                            ),
                          ),
                          validator: (v) =>
                              (v == null || v.trim().isEmpty) ? 'When did your adventure begin?' : null,
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Password + strength meter
                      _BounceWrapper(
                        enabled: _validPassword,
                        child: Column(
                          children: [
                            TextFormField(
                              controller: _password,
                              obscureText: !_isPasswordVisible,
                              decoration: _decoration(
                                label: 'Secret Password',
                                icon: Icons.lock,
                                valid: _validPassword,
                              ).copyWith(
                                suffixIcon: IconButton(
                                  icon: Icon(
                                    _isPasswordVisible
                                        ? Icons.visibility
                                        : Icons.visibility_off,
                                    color: Colors.deepPurple,
                                  ),
                                  onPressed: () => setState(() {
                                    _isPasswordVisible = !_isPasswordVisible;
                                  }),
                                ),
                              ),
                              validator: (v) {
                                if (v == null || v.isEmpty) {
                                  return 'Every adventurer needs a secret password!';
                                }
                                if (v.length < 6) {
                                  return 'Make it stronger! At least 6 characters';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 8),
                            PasswordStrengthMeter(password: _password.text),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Avatar selection
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Choose Your Avatar',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                color: Colors.deepPurple[800],
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 10,
                        children: List.generate(_avatars.length, (i) {
                          final selected = _selectedAvatarIndex == i;
                          return ChoiceChip(
                            label: Text(_avatars[i], style: const TextStyle(fontSize: 22)),
                            selected: selected,
                            onSelected: (_) => _onAvatarTap(i),
                            selectedColor: Colors.deepPurple,
                            labelStyle: TextStyle(color: selected ? Colors.white : Colors.black),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                              side: BorderSide(
                                color: selected ? Colors.deepPurple : Colors.grey.shade300,
                              ),
                            ),
                          );
                        }),
                      ),
                      const SizedBox(height: 22),

                      // Submit
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        width: _isLoading ? 60 : double.infinity,
                        height: 56,
                        child: _isLoading
                            ? const Center(
                                child: CircularProgressIndicator(
                                  valueColor: AlwaysStoppedAnimation<Color>(Colors.deepPurple),
                                ),
                              )
                            : ElevatedButton(
                                onPressed: _submit,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.deepPurple,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  elevation: 4,
                                ),
                                child: const Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text('Start My Adventure',
                                        style: TextStyle(fontSize: 18, color: Colors.white)),
                                    SizedBox(width: 10),
                                    Icon(Icons.rocket_launch, color: Colors.white),
                                  ],
                                ),
                              ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _decoration({
    required String label,
    required IconData icon,
    required bool valid,
  }) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: Colors.deepPurple),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      filled: true,
      fillColor: Colors.grey[50],
      suffixIcon: valid
          ? const Icon(Icons.check_circle, color: Colors.green)
          : null,
    );
  }
}

class _BounceWrapper extends StatefulWidget {
  final bool enabled;
  final Widget child;
  const _BounceWrapper({required this.enabled, required this.child});

  @override
  State<_BounceWrapper> createState() => _BounceWrapperState();
}

class _BounceWrapperState extends State<_BounceWrapper>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 180));
    _scale = Tween<double>(begin: 1.0, end: 1.04).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeOutBack),
    );
  }

  @override
  void didUpdateWidget(covariant _BounceWrapper oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.enabled && widget.enabled) {
      _ctrl.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(scale: _scale, child: widget.child);
  }
}
