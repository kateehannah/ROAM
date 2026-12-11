
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../services/auth_service.dart';
import 'register_screen.dart';
import 'forgot_password_screen.dart';
import 'home_screen.dart';
import 'faculty_home_screen.dart';
import 'verify_account_screen.dart';

class SignInScreen extends StatefulWidget {
  final String role;

  const SignInScreen({
    super.key,
    required this.role,
  });

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _hasLoginError = false;
  bool _isSubmitting = false;
  String? _errorText;
  int _remainingAttempts = 3;

  static const primaryColor = Color(0xFF2B6D86);
  static const darkBlue = Color(0xFF17485F);
  static const headerColor = Color(0xFF4385A0);
  static const errorColor = Color(0xFFB42318);
  static const errorBackground = Color(0xFFFBDDD9);

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  InputDecoration _decoration(
    String hint, {
    String? errorText,
  }) {
    return InputDecoration(
      hintText: hint,
      errorText: errorText,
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
      errorStyle: GoogleFonts.poppins(
        color: errorColor,
        fontSize: 12,
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(
          color: errorColor,
        ),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(
          color: errorColor,
          width: 1.5,
        ),
      ),
    );
  }

  void _clearLoginError(String value) {
    if (_hasLoginError && _remainingAttempts > 0) {
      setState(() {
        _hasLoginError = false;
        _errorText = null;
      });
    }
  }

void _showDifferentRoleDialog(String accountRole) {
  showDialog(
    context: context,
    barrierColor: const Color(0x99000000),
    builder: (dialogContext) {
      return Dialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: 320,
          ),
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Different role',
                  style: GoogleFonts.poppins(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: darkBlue,
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  'This account is registered as $accountRole. '
                  'Use the ${accountRole.toLowerCase()} sign in instead.',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: darkBlue,
                    height: 1.6,
                  ),
                ),

                const SizedBox(height: 28),

                // BACK TO SIGN IN
                SizedBox(
                  width: double.infinity,
                  height: 43,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(dialogContext);
                      Navigator.maybePop(context);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: darkBlue,
                      foregroundColor: Colors.white,
                      elevation: 3,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                    child: Text(
                      'Back to sign in',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // CLOSE BUTTON
                SizedBox(
                  width: double.infinity,
                  height: 43,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(dialogContext);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: darkBlue,
                      elevation: 3,
                      side: const BorderSide(
                        color: darkBlue,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                    child: Text(
                      'Close',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}

  
Future<void> _signIn() async {
  if (!_formKey.currentState!.validate() || _isSubmitting) {
    return;
  }

  FocusScope.of(context).unfocus();

  if (_remainingAttempts == 0) return;

  final email = _emailController.text.trim().toLowerCase();
  final password = _passwordController.text;
  final selectedRole =
      widget.role == 'Student' ? 'Student' : 'Faculty';

  setState(() {
    _isSubmitting = true;
    _hasLoginError = false;
    _errorText = null;
  });

  try {
    final profile = await AuthService.instance.signInWithRole(
      email: email,
      password: password,
      expectedRole: selectedRole,
    );

    if (!mounted) return;
    setState(() {
      _hasLoginError = false;
      _errorText = null;
      _remainingAttempts = 3;
    });

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (context) => profile.role == 'faculty'
            ? const FacultyHomeScreen()
            : const HomeScreen(),
      ),
      (route) => false,
    );
  } on RoleMismatchException catch (e) {
    if (!mounted) return;
    setState(() {
      _hasLoginError = false;
      _errorText = null;
    });
    _showDifferentRoleDialog(e.actualRole);
  } on AuthException catch (e) {
    if (!mounted) return;
    if (e.message.toLowerCase().contains('not confirmed')) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please verify your email first.'),
          backgroundColor: primaryColor,
        ),
      );
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => VerifyAccountScreen(
            email: email,
            startCooldown: false,
          ),
        ),
      );
      return;
    }

    setState(() {
      _hasLoginError = true;
      _remainingAttempts--;
      _errorText = e.message;
    });
  } catch (e) {
    if (!mounted) return;
    setState(() {
      _hasLoginError = true;
      _remainingAttempts--;
      _errorText = 'Sign in failed: $e';
    });
  } finally {
    if (mounted) {
      setState(() {
        _isSubmitting = false;
      });
    }
  }
}


  Widget _errorBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 15,
      ),
      decoration: BoxDecoration(
        color: errorBackground,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        _remainingAttempts > 0
            ? (_errorText != null
                ? '$_errorText $_remainingAttempts attempts remaining.'
                : 'Incorrect email or password. '
                    '$_remainingAttempts attempts remaining.')
            : 'No attempts remaining. Please reset your password.',
        textAlign: TextAlign.center,
        style: GoogleFonts.poppins(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: errorColor,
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
                      'Sign in',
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
                    26, 28, 26, 30,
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
                              'ROAM',
                              style: GoogleFonts.poppins(
                                fontSize: 62,
                                fontWeight: FontWeight.w800,
                                color: darkBlue,
                                height: 1,
                              ),
                            ),
                            Text(
                              'Sign in',
                              style: GoogleFonts.poppins(
                                fontSize: 62,
                                fontWeight: FontWeight.w800,
                                color: primaryColor,
                                height: 1,
                              ),
                            ),

                            const SizedBox(height: 28),

                            // ERROR BANNER
                            if (_hasLoginError) ...[
                              _errorBanner(),
                              const SizedBox(height: 18),
                            ],

                            // EMAIL LABEL
                            Text(
                              'Institutional email',
                              style: GoogleFonts.poppins(
                                fontSize: 12,
                                color: darkBlue,
                              ),
                            ),

                            const SizedBox(height: 6),

                            // EMAIL FIELD
                            TextFormField(
                              controller: _emailController,
                              keyboardType:
                                  TextInputType.emailAddress,
                              onChanged: _clearLoginError,
                              style: GoogleFonts.poppins(
                                fontSize: 13,
                                color: darkBlue,
                              ),
                              decoration: _decoration(
                                'Enter institutional email',
                                errorText: _hasLoginError
                                    ? 'Check your email address'
                                    : null,
                              ),
                              validator: (value) {
                                if (value == null ||
                                    value.trim().isEmpty) {
                                  return 'Please enter your email';
                                }

                                if (!RegExp(
                                  r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
                                ).hasMatch(value.trim())) {
                                  return 'Please enter a valid email';
                                }

                                return null;
                              },
                            ),

                            const SizedBox(height: 22),

                            // PASSWORD LABEL
                            Text(
                              'Password',
                              style: GoogleFonts.poppins(
                                fontSize: 12,
                                color: darkBlue,
                              ),
                            ),

                            const SizedBox(height: 6),

                            // PASSWORD FIELD
                            TextFormField(
                              controller: _passwordController,
                              obscureText: true,
                              onChanged: _clearLoginError,
                              style: GoogleFonts.poppins(
                                fontSize: 13,
                                color: darkBlue,
                              ),
                              decoration: _decoration(
                                'Enter password',
                                errorText: _hasLoginError
                                    ? 'Wrong password'
                                    : null,
                              ),
                              validator: (value) {
                                if (value == null ||
                                    value.isEmpty) {
                                  return 'Please enter your password';
                                }
                                return null;
                              },
                            ),

                            const SizedBox(height: 10),

                            // FORGOT PASSWORD
                            Align(
                              alignment: Alignment.centerRight,
                              child: GestureDetector(
                                onTap: () {
                                  Navigator.push(
  context,
  MaterialPageRoute(
    builder: (context) =>
        ForgotPasswordScreen(
      role: widget.role,
    ),
  ),
);
                                },
                                child: Text(
                                  'Forgot password?',
                                  style: GoogleFonts.poppins(
                                    fontSize: 12,
                                    color: darkBlue,
                                    decoration:
                                        TextDecoration.underline,
                                  ),
                                ),
                              ),
                            ),

                            const SizedBox(height: 28),

                            // SIGN IN BUTTON
                            Center(
                              child: SizedBox(
                                width: 265,
                                height: 45,
                                child: ElevatedButton(
                                  onPressed:
                                      _remainingAttempts > 0 && !_isSubmitting
                                          ? _signIn
                                          : null,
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
                                          'Sign in',
                                          style: GoogleFonts.poppins(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                ),
                              ),
                            ),

                            const SizedBox(height: 18),

                            // CREATE ACCOUNT
                            Center(
                              child: Wrap(
                                alignment: WrapAlignment.center,
                                crossAxisAlignment:
                                    WrapCrossAlignment.center,
                                children: [
                                  Text(
                                    "Doesn't have an account? ",
                                    style: GoogleFonts.poppins(
                                      fontSize: 10,
                                      color: darkBlue,
                                    ),
                                  ),
                                  GestureDetector(
                                    onTap: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) =>
                                              const RegisterScreen(),
                                        ),
                                      );
                                    },
                                    child: Text(
                                      'Create account',
                                      style: GoogleFonts.poppins(
                                        fontSize: 10,
                                        color: darkBlue,
                                        fontWeight: FontWeight.w600,
                                        decoration:
                                            TextDecoration.underline,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            // CHANGE ROLE
                            if (_hasLoginError) ...[
                              const SizedBox(height: 10),
                              Center(
                                child: Wrap(
                                  alignment: WrapAlignment.center,
                                  children: [
                                    Text(
                                      widget.role == 'Student'
                                          ? 'Not a student? '
                                          : 'Not a faculty member? ',
                                      style: GoogleFonts.poppins(
                                        fontSize: 10,
                                        color: darkBlue,
                                      ),
                                    ),
                                    GestureDetector(
                                      onTap: () {
                                        Navigator.maybePop(context);
                                      },
                                      child: Text(
                                        'Change role',
                                        style: GoogleFonts.poppins(
                                          fontSize: 10,
                                          color: darkBlue,
                                          fontWeight: FontWeight.w600,
                                          decoration:
                                              TextDecoration.underline,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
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
