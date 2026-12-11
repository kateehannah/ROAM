import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../services/auth_service.dart';
import 'home_screen.dart';
import 'verify_account_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _idController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  String? _selectedProgram;
  bool _isSubmitting = false;

  static const primaryColor = Color(0xFF2B6D86);
  static const darkBlue = Color(0xFF17485F);

  final List<String> _programs = [
    'BS Computer Science',
    'BS Information Technology',
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _idController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  InputDecoration _decoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(
        color: darkBlue.withValues(alpha: 0.6),
        fontSize: 13,
      ),
      filled: true,
      fillColor: Colors.white,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 17,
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

  Widget _field({
    required String label,
    required String hint,
    required TextEditingController controller,
    bool obscure = false,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 13),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              color: darkBlue,
            ),
          ),
          const SizedBox(height: 5),
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(13),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x30000000),
                  blurRadius: 4,
                  offset: Offset(0, 3),
                ),
              ],
            ),
            child: TextFormField(
              controller: controller,
              obscureText: obscure,
              keyboardType: keyboardType,
              style: const TextStyle(
                fontSize: 13,
                color: darkBlue,
              ),
              decoration: _decoration(hint),
              validator: validator,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate() || _isSubmitting) {
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() {
      _isSubmitting = true;
    });

    final email = _emailController.text.trim().toLowerCase();

    try {
      final hasSession = await AuthService.instance.signUp(
        fullName: _nameController.text.trim(),
        schoolId: _idController.text.trim(),
        email: email,
        program: _selectedProgram ?? '',
        password: _passwordController.text,
      );

      if (!mounted) return;
      if (hasSession) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
            builder: (context) => const HomeScreen(),
          ),
          (route) => false,
        );
      } else {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => VerifyAccountScreen(
              email: email,
            ),
          ),
        );
      }
    } on AuthException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.message),
          backgroundColor: const Color(0xFFB42318),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not create account: $e'),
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
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              23, 8, 23, 30,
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
                      Image.asset(
  'assets/images/roam_logo_blue.png',
  width: 100,
  height: 40,
  alignment: Alignment.centerLeft,
  fit: BoxFit.contain,
),

const SizedBox(height: 18),
                      Text(
                        'Create',
                        style: GoogleFonts.poppins(
                          fontSize: 58,
                          fontWeight: FontWeight.w800,
                          color: primaryColor,
                          height: 1,
                        ),
                      ),
                      Text(
                        'Account',
                        style: GoogleFonts.poppins(
                          fontSize: 58,
                          fontWeight: FontWeight.w800,
                          color: darkBlue,
                          height: 1,
                        ),
                      ),
                      const SizedBox(height: 24),

                      // FULL NAME
                      _field(
                        label: 'Full name',
<<<<<<< HEAD
                        hint: 'Full name as in your enrollment record',
=======
                        hint: 'Enter full name',
>>>>>>> b24862aa631c95905f89f309a399e70c2a47aa5c
                        controller: _nameController,
                        validator: (value) {
                          if (value == null ||
                              value.trim().isEmpty) {
                            return 'Please enter your full name';
                          }
                          return null;
                        },
                      ),

                      // STUDENT ID
                      _field(
                        label: 'Student ID',
                        hint: '2023-01245',
                        controller: _idController,
                        validator: (value) {
                          if (value == null ||
                              value.trim().isEmpty) {
                            return 'Please enter your student ID';
                          }
                          return null;
                        },
                      ),

                      // EMAIL
                      _field(
                        label: 'Institutional email',
                        hint: 'Enter institutional email',
                        controller: _emailController,
                        keyboardType:
                            TextInputType.emailAddress,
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

                      // PROGRAM DROPDOWN
                      const Text(
                        'Program',
                        style: TextStyle(
                          fontSize: 11,
                          color: darkBlue,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Container(
                        decoration: BoxDecoration(
                          borderRadius:
                              BorderRadius.circular(13),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x30000000),
                              blurRadius: 4,
                              offset: Offset(0, 3),
                            ),
                          ],
                        ),
                        child: DropdownButtonFormField<String>(
                          initialValue: _selectedProgram,
                          isExpanded: true,
                          dropdownColor: Colors.white,
                          decoration:
                              _decoration('Select program'),
                          icon: const Icon(
                            Icons.keyboard_arrow_down,
                            color: primaryColor,
                          ),
                          style: GoogleFonts.poppins(
                            color: darkBlue,
                            fontSize: 13,
                          ),
                          items: _programs.map((program) {
                            return DropdownMenuItem(
                              value: program,
                              child: Text(program),
                            );
                          }).toList(),
                          onChanged: (value) {
                            setState(() {
                              _selectedProgram = value;
                            });
                          },
                          validator: (value) {
                            if (value == null) {
                              return 'Please select your program';
                            }
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(height: 13),

                      // PASSWORD
                      _field(
                        label: 'Password',
                        hint: 'Enter password',
                        controller: _passwordController,
                        obscure: true,
                        validator: (value) {
                          if (value == null ||
                              value.length < 8) {
                            return 'Use at least 8 characters';
                          }
                          if (!RegExp(r'[A-Z]')
                              .hasMatch(value)) {
                            return 'Include an uppercase letter';
                          }
                          if (!RegExp(r'[0-9]')
                              .hasMatch(value)) {
                            return 'Include at least one number';
                          }
                          return null;
                        },
                      ),

                      // CONFIRM PASSWORD
                      _field(
                        label: 'Confirm password',
                        hint: 'Confirm your password',
                        controller: _confirmController,
                        obscure: true,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please confirm your password';
                          }
                          if (value !=
                              _passwordController.text) {
                            return 'Passwords do not match';
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 18),

                      // CREATE ACCOUNT BUTTON
                      Center(
                        child: SizedBox(
                          width: 265,
                          height: 45,
                          child: ElevatedButton(
                            onPressed: _isSubmitting ? null : _register,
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
                                : const Text(
                                    'Create Account',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 13),

                      // SIGN IN LINK
                      Center(
                        child: Wrap(
                          crossAxisAlignment:
                              WrapCrossAlignment.center,
                          children: [
                            const Text(
                              'Already registered? ',
                              style: TextStyle(
                                color: darkBlue,
                                fontSize: 11,
                              ),
                            ),
                            GestureDetector(
                              onTap: () {
  Navigator.pop(context);
},
                              child: const Text(
                                'Sign In',
                                style: TextStyle(
                                  fontSize: 11,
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
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
