
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../services/auth_service.dart';
import 'admin_home_screen.dart';
import 'admin_profile_screen.dart';
import 'forgot_password_screen.dart';
import 'admin_verify_email_screen.dart';

class AdminSignInScreen extends StatefulWidget {
  const AdminSignInScreen({super.key});

  @override
  State<AdminSignInScreen> createState() =>
      _AdminSignInScreenState();
}

class _AdminSignInScreenState
    extends State<AdminSignInScreen> {
  static const primary = Color(0xFF2E6E8E);
  static const darkBlue = Color(0xFF1B4B66);
  static const mutedBlue = Color(0xFF57788A);
  static const borderBlue = Color(0xFF81A9BE);

  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _obscurePassword = true;
  bool _isSubmitting = false;
  String? _loginError;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  TextStyle _style(
    double size, {
    Color color = darkBlue,
    FontWeight weight = FontWeight.w400,
  }) {
    return GoogleFonts.poppins(
      fontSize: size,
      fontWeight: weight,
      color: color,
    );
  }

  Future<void> _signIn() async {
    if (_isSubmitting) return;
    FocusScope.of(context).unfocus();

    setState(() {
      _loginError = null;
    });

    if (!_formKey.currentState!.validate()) {
      return;
    }

    final email = _emailController.text.trim().toLowerCase();
    final password = _passwordController.text;

    setState(() {
      _isSubmitting = true;
    });

    try {
      final profile = await AuthService.instance.signInWithRole(
        email: email,
        password: password,
        expectedRole: 'admin',
      );

      if (!mounted) return;
      AdminAccount.syncFromProfile(profile);
      AdminAccount.lastSignIn =
          'Today, ${TimeOfDay.now().format(context)}';

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (context) => const AdminHomeScreen(),
        ),
        (route) => false,
      );
    } on RoleMismatchException catch (e) {
      if (!mounted) return;
      setState(() {
        _loginError =
            'This account is registered as ${e.actualRole}. '
            'Administrator access is required.';
      });
    } on AuthException catch (e) {
      if (!mounted) return;
      if (e.message.toLowerCase().contains('not confirmed')) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => AdminVerifyEmailScreen(email: email),
          ),
        );
        return;
      }

      setState(() {
        _loginError = e.message;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loginError = 'Sign in failed: $e';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  void _forgotPassword() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            const ForgotPasswordScreen(
          role: 'Admin',
        ),
      ),
    );
  }

  InputDecoration _decoration({
    String? hint,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: _style(
        14,
        color: mutedBlue,
      ),
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 15,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(
          color: borderBlue,
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(
          color: borderBlue,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(
          color: primary,
          width: 1.5,
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(
          color: Colors.red,
        ),
      ),
    );
  }

  Widget _brandingPanel() {
    return Container(
      color: primary,
      padding: const EdgeInsets.all(30),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
  'assets/images/roam_logo.png',
  width: 256,
  height: 344,
  fit: BoxFit.contain,
),

            const SizedBox(height: 24),

            Text(
              'Room organization and\n'
              'Academic Management',
              textAlign: TextAlign.center,
              style: _style(
                20,
                color: Colors.white,
              ).copyWith(height: 1.6),
            ),
          ],
        ),
      ),
    );
  }

  Widget _signInForm() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Container(
          constraints: const BoxConstraints(
            maxWidth: 632,
          ),
          padding: const EdgeInsets.all(48),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius:
                BorderRadius.circular(16),
            border: Border.all(
              color: const Color(0xFFA9CADB),
            ),
            boxShadow: [
              BoxShadow(
                color: darkBlue.withValues(
                  alpha: 0.08,
                ),
                blurRadius: 12,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  'Sign in',
                  style: _style(
                    40,
                    weight: FontWeight.w700,
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  'Use your institutional email to sign in.',
                  style: _style(
                    16,
                    color: mutedBlue,
                  ),
                ),

                const SizedBox(height: 32),

                Text(
                  'Institutional email',
                  style: _style(
                    14,
                    weight: FontWeight.w500,
                  ),
                ),

                const SizedBox(height: 8),

                TextFormField(
                  controller: _emailController,
                  keyboardType:
                      TextInputType.emailAddress,
                  style: _style(16),
                  decoration: _decoration(
                    hint:
                        AdminAccount.email,
                  ),
                  validator: (value) {
                    if (value == null ||
                        value.trim().isEmpty) {
                      return 'Required';
                    }

                    if (!RegExp(
                      r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
                    ).hasMatch(value.trim())) {
                      return 'Enter a valid email.';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 24),

                Text(
                  'Password',
                  style: _style(
                    14,
                    weight: FontWeight.w500,
                  ),
                ),

                const SizedBox(height: 8),

                TextFormField(
                  controller:
                      _passwordController,
                  obscureText: _obscurePassword,
                  style: _style(16),
                  decoration: _decoration(
                    hint: 'Enter password',
                    suffixIcon: IconButton(
                      onPressed: () {
                        setState(() {
                          _obscurePassword =
                              !_obscurePassword;
                        });
                      },
                      icon: Icon(
                        _obscurePassword
                            ? Icons.visibility_off
                            : Icons.visibility,
                        color: mutedBlue,
                        size: 20,
                      ),
                    ),
                  ),
                  validator: (value) {
                    if (value == null ||
                        value.isEmpty) {
                      return 'Required';
                    }

                    return null;
                  },
                  onFieldSubmitted: (_) =>
                      _signIn(),
                ),

                if (_loginError != null) ...[
                  const SizedBox(height: 10),

                  Text(
                    _loginError!,
                    style: _style(
                      12,
                      color: const Color(
                        0xFF901C13,
                      ),
                    ),
                  ),
                ],

                const SizedBox(height: 16),

                Align(
                  alignment:
                      Alignment.centerRight,
                  child: TextButton(
                    onPressed: _forgotPassword,
                    child: Text(
                      'Forgot password?',
                      style: _style(
                        14,
                        color: primary,
                        weight: FontWeight.w500,
                      ).copyWith(
                        decoration:
                            TextDecoration.underline,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: _isSubmitting ? null : _signIn,
                    style:
                        ElevatedButton.styleFrom(
                      backgroundColor: darkBlue,
                      foregroundColor:
                          Colors.white,
                      elevation: 0,
                      shape:
                          RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(
                          10,
                        ),
                      ),
                    ),
                    child: _isSubmitting
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Text(
                            'Sign in',
                            style: _style(
                              16,
                              color: Colors.white,
                              weight: FontWeight.w600,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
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
              Color(0xFFEAF6FC),
              Color(0xFFCBE8EF),
            ],
          ),
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth < 850) {
              return Column(
                children: [
                  SizedBox(
                    width: double.infinity,
                    height: 190,
                    child: _brandingPanel(),
                  ),
                  Expanded(
                    child: _signInForm(),
                  ),
                ],
              );
            }

            return Row(
              children: [
                Expanded(
                  flex: 592,
                  child: _brandingPanel(),
                ),

                Expanded(
                  flex: 848,
                  child: _signInForm(),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
