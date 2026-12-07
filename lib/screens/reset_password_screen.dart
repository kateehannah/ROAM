
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../services/auth_service.dart';

class ResetPasswordScreen extends StatefulWidget {
  final String role;
  final String? email;

  const ResetPasswordScreen({
    super.key,
    this.role = 'Student',
    this.email,
  });

  @override
  State<ResetPasswordScreen> createState() =>
      _ResetPasswordScreenState();
}

class _ResetPasswordScreenState
    extends State<ResetPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _codeController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _isSubmitting = false;

  static const primaryColor = Color(0xFF2B6D86);
  static const darkBlue = Color(0xFF17485F);
  static const headerColor = Color(0xFF4385A0);

  bool get _hasMinLength =>
      _passwordController.text.length >= 8;

  bool get _hasNumber =>
      RegExp(r'[0-9]').hasMatch(_passwordController.text);

  bool get _hasUppercase =>
      RegExp(r'[A-Z]').hasMatch(_passwordController.text);

  @override
  void initState() {
    super.initState();
    if (widget.email != null) {
      _emailController.text = widget.email!;
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _codeController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  // INPUT FIELD DESIGN
  InputDecoration _decoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: GoogleFonts.poppins(
        fontSize: 13,
        color: darkBlue.withValues(alpha: 0.6),
      ),
      filled: true,
      fillColor: Colors.white,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 16,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(
          color: Color(0xFF67A9C4),
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(
          color: Color(0xFF67A9C4),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(
          color: primaryColor,
          width: 1.5,
        ),
      ),
    );
  }

  // PASSWORD REQUIREMENT ROW
  Widget _requirementRow(String label, bool isMet) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: primaryColor,
              ),
            ),
          ),
          Text(
            isMet ? 'Met' : 'Not met',
            style: GoogleFonts.poppins(
              fontSize: 11,
              color: isMet
                  ? darkBlue
                  : const Color(0xFFB42318),
            ),
          ),
        ],
      ),
    );
  }

  // RESET PASSWORD FUNCTION
  Future<void> _resetPassword() async {
    if (!_formKey.currentState!.validate() || _isSubmitting) {
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() {
      _isSubmitting = true;
    });

    final messenger = ScaffoldMessenger.of(context);
    final email = (widget.email ?? _emailController.text).trim().toLowerCase();

    try {
      await AuthService.instance.completePasswordReset(
        email: email,
        token: _codeController.text.trim(),
        newPassword: _passwordController.text,
      );

      if (!mounted) return;

      // Return to the existing Sign In screen.
      Navigator.pop(context);
      Navigator.pop(context);

      messenger.showSnackBar(
        const SnackBar(
          content: Text('Password reset successful! You can now sign in.'),
          backgroundColor: primaryColor,
        ),
      );
    } on AuthException catch (e) {
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(
          content: Text(e.message),
          backgroundColor: const Color(0xFFB42318),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(
          content: Text('Password reset failed: $e'),
          backgroundColor: const Color(0xFFB42318),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFE8F5FA),
              Color(0xFFA5D5E1),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // HEADER
              Container(
                width: double.infinity,
                height: 68,
                decoration: const BoxDecoration(
                  color: headerColor,
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(25),
                    bottomRight: Radius.circular(25),
                  ),
                ),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () {
                        Navigator.maybePop(context);
                      },
                      icon: const Icon(
                        Icons.arrow_back,
                        color: Colors.white,
                        size: 22,
                      ),
                    ),
                    Text(
                      'Reset password',
                      style: GoogleFonts.poppins(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),

              // MAIN CONTENT
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(
                    23, 28, 23, 30,
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: 420,
                      ),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            // HEADING
                            Text(
                              'Reset',
                              style: GoogleFonts.poppins(
                                fontSize: 58,
                                fontWeight: FontWeight.w800,
                                color: primaryColor,
                                height: 1,
                              ),
                            ),

                            FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: Text(
                                'Password',
                                style: GoogleFonts.poppins(
                                  fontSize: 58,
                                  fontWeight: FontWeight.w800,
                                  color: darkBlue,
                                  height: 1,
                                ),
                              ),
                            ),

                            const SizedBox(height: 18),

                            if (widget.email == null) ...[
                              Text(
                                'Institutional email',
                                style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  color: darkBlue,
                                ),
                              ),
                              const SizedBox(height: 6),
                              TextFormField(
                                controller: _emailController,
                                keyboardType: TextInputType.emailAddress,
                                style: GoogleFonts.poppins(
                                  fontSize: 13,
                                  color: darkBlue,
                                ),
                                decoration: _decoration('Enter institutional email'),
                                validator: (value) {
                                  if (value == null || value.trim().isEmpty) {
                                    return 'Please enter your email';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 20),
                            ],

                            // RECOVERY CODE LABEL
                            Text(
                              '6-digit recovery code',
                              style: GoogleFonts.poppins(
                                fontSize: 12,
                                color: darkBlue,
                              ),
                            ),

                            const SizedBox(height: 6),

                            // RECOVERY CODE FIELD
                            TextFormField(
                              controller: _codeController,
                              keyboardType: TextInputType.number,
                              maxLength: 6,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                              ],
                              style: GoogleFonts.poppins(
                                fontSize: 13,
                                color: darkBlue,
                              ),
                              decoration: _decoration(
                                'Enter 6-digit code from email',
                              ).copyWith(counterText: ''),
                              validator: (value) {
                                if (value == null || value.trim().length != 6) {
                                  return 'Enter the 6-digit recovery code';
                                }
                                return null;
                              },
                            ),

                            const SizedBox(height: 20),

                            // NEW PASSWORD LABEL
                            Text(
                              'New password',
                              style: GoogleFonts.poppins(
                                fontSize: 12,
                                color: darkBlue,
                              ),
                            ),

                            const SizedBox(height: 6),

                            // NEW PASSWORD FIELD
                            TextFormField(
                              controller: _passwordController,
                              obscureText: true,
                              onChanged: (value) {
                                setState(() {});
                              },
                              style: GoogleFonts.poppins(
                                fontSize: 13,
                                color: darkBlue,
                              ),
                              decoration: _decoration(
                                'Enter new password',
                              ),
                              validator: (value) {
                                if (value == null ||
                                    value.isEmpty) {
                                  return 'Enter your new password';
                                }

                                if (!_hasMinLength) {
                                  return 'Use at least 8 characters';
                                }

                                if (!_hasNumber) {
                                  return 'Include at least one number';
                                }

                                if (!_hasUppercase) {
                                  return 'Include an uppercase letter';
                                }

                                return null;
                              },
                            ),

                            const SizedBox(height: 20),

                            // CONFIRM PASSWORD LABEL
                            Text(
                              'Confirm new password',
                              style: GoogleFonts.poppins(
                                fontSize: 12,
                                color: darkBlue,
                              ),
                            ),

                            const SizedBox(height: 6),

                            // CONFIRM PASSWORD FIELD
                            TextFormField(
                              controller:
                                  _confirmPasswordController,
                              obscureText: true,
                              style: GoogleFonts.poppins(
                                fontSize: 13,
                                color: darkBlue,
                              ),
                              decoration: _decoration(
                                'Confirm new password',
                              ),
                              validator: (value) {
                                if (value == null ||
                                    value.isEmpty) {
                                  return 'Please confirm your password';
                                }

                                if (value !=
                                    _passwordController.text) {
                                  return 'Passwords do not match';
                                }

                                return null;
                              },
                            ),

                            const SizedBox(height: 23),

                            // PASSWORD REQUIREMENTS
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 9,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFEAF6FA),
                                borderRadius:
                                    BorderRadius.circular(16),
                              ),
                              child: Column(
                                children: [
                                  _requirementRow(
                                    'At least 8 characters',
                                    _hasMinLength,
                                  ),

                                  const Divider(
                                    height: 1,
                                    color: Color(0xFFC6DCE5),
                                  ),

                                  _requirementRow(
                                    'One number',
                                    _hasNumber,
                                  ),

                                  const Divider(
                                    height: 1,
                                    color: Color(0xFFC6DCE5),
                                  ),

                                  _requirementRow(
                                    'One uppercase letter',
                                    _hasUppercase,
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(height: 28),

                            // RESET PASSWORD BUTTON
                            Center(
                              child: SizedBox(
                                width: 305,
                                height: 45,
                                child: ElevatedButton(
                                  onPressed: _isSubmitting ? null : _resetPassword,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: primaryColor,
                                    foregroundColor: Colors.white,
                                    elevation: 4,
                                    shape: RoundedRectangleBorder(
                                      borderRadius:
                                          BorderRadius.circular(30),
                                    ),
                                  ),
                                  child: _isSubmitting
                                      ? const SizedBox(
                                          width: 20,
                                          height: 20,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: Colors.white,
                                          ),
                                        )
                                      : Text(
                                          'Reset password',
                                          style: GoogleFonts.poppins(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
