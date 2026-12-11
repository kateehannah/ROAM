
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../services/auth_service.dart';
import 'faculty_home_screen.dart';
import 'home_screen.dart';

class VerifyAccountScreen extends StatefulWidget {
  final String email;
  final bool startCooldown;

  const VerifyAccountScreen({
    super.key,
    required this.email,
    this.startCooldown = true,
  });

  @override
  State<VerifyAccountScreen> createState() =>
      _VerifyAccountScreenState();
}

class _VerifyAccountScreenState
    extends State<VerifyAccountScreen> {
  static const primaryColor = Color(0xFF2B6D86);
  static const darkBlue = Color(0xFF17485F);
  static const headerColor = Color(0xFF4385A0);

  final _controllers = List.generate(
    6, (_) => TextEditingController(),
  );

  final _focusNodes = List.generate(
    6, (_) => FocusNode(),
  );

  Timer? _timer;
  int _seconds = 45;
  String? _errorMessage;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.startCooldown) {
      _startTimer();
    } else {
      _seconds = 0;
    }
  }

  void _startTimer() {
    _timer?.cancel();

    _timer = Timer.periodic(
      const Duration(seconds: 1),
      (timer) {
        if (!mounted) {
          timer.cancel();
          return;
        }

        if (_seconds > 0) {
          setState(() {
            _seconds--;
          });
        } else {
          timer.cancel();
        }
      },
    );
  }

  String _maskEmail(String email) {
    final parts = email.split('@');

    if (parts.length != 2 || parts[0].isEmpty) {
      return email;
    }

    return '${parts[0][0]}•••@${parts[1]}';
  }

  Future<void> _verifyCode() async {
    if (_isLoading) return;

    final code = _controllers
        .map((controller) => controller.text)
        .join();

    if (code.length != 6) {
      setState(() {
        _errorMessage =
            'Please enter the complete 6-digit code.';
      });
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() {
      _errorMessage = null;
      _isLoading = true;
    });

    try {
      await AuthService.instance.verifyEmailOtp(
        email: widget.email,
        token: code,
      );

      final profile =
          await AuthService.instance.getCurrentProfile(forceRefresh: true);
      if (!mounted) return;

      _timer?.cancel();
      if (profile == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Account verified! Please sign in.'),
            backgroundColor: primaryColor,
          ),
        );
        Navigator.pop(context);
        return;
      }

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (context) => profile.role == 'faculty'
              ? const FacultyHomeScreen()
              : const HomeScreen(),
        ),
        (route) => false,
      );
    } on AuthException catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.message;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Verification failed: $e';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _resendCode() async {
    if (_seconds > 0 || _isLoading) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      await AuthService.instance.resendSignupOtp(widget.email);
      if (!mounted) return;

      for (final controller in _controllers) {
        controller.clear();
      }

      setState(() {
        _seconds = 45;
      });

      _startTimer();
      _focusNodes[0].requestFocus();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Verification code resent to your email.'),
          backgroundColor: primaryColor,
        ),
      );
    } on AuthException catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.message;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Could not resend code: $e';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _timer?.cancel();

    for (final controller in _controllers) {
      controller.dispose();
    }

    for (final node in _focusNodes) {
      node.dispose();
    }

    super.dispose();
  }

  Widget _codeBox(int index) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: 4,
        ),
        child: TextField(
          controller: _controllers[index],
          focusNode: _focusNodes[index],
          keyboardType: TextInputType.number,
          textAlign: TextAlign.center,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
          ],
          style: GoogleFonts.poppins(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: darkBlue,
          ),
          decoration: InputDecoration(
            counterText: '',
            filled: true,
            fillColor: Colors.white,
            contentPadding:
                const EdgeInsets.symmetric(
              vertical: 14,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius:
                  BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: Color(0xFF67A9C4),
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius:
                  BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: primaryColor,
                width: 1.5,
              ),
            ),
          ),
          onChanged: (value) {
            setState(() {
              _errorMessage = null;
            });

            if (value.length > 1) {
              final startIndex = value.length >= 6 ? 0 : index;
              for (var i = 0; i < value.length && startIndex + i < 6; i++) {
                final digit = value[i];
                _controllers[startIndex + i].value = TextEditingValue(
                  text: digit,
                  selection: const TextSelection.collapsed(offset: 1),
                );
              }
              final nextIndex = startIndex + value.length;
              if (nextIndex < 6) {
                _focusNodes[nextIndex].requestFocus();
              } else {
                FocusScope.of(context).unfocus();
              }
              return;
            }

            if (value.isNotEmpty && index < 5) {
              _focusNodes[index + 1].requestFocus();
            } else if (value.isNotEmpty &&
                index == 5) {
              FocusScope.of(context).unfocus();
            } else if (value.isEmpty && index > 0) {
              _focusNodes[index - 1].requestFocus();
            }
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final countdown =
        '0:${_seconds.toString().padLeft(2, '0')}';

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
                      'Verify account',
                      style: GoogleFonts.poppins(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),

              // PAGE CONTENT
              Expanded(
                child: SingleChildScrollView(
                  padding:
                      const EdgeInsets.fromLTRB(
                    23, 28, 23, 30,
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints:
                          const BoxConstraints(
                        maxWidth: 420,
                      ),
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [
                          // HEADING
                          Text(
                            'Verify',
                            style: GoogleFonts.poppins(
                              fontSize: 58,
                              fontWeight:
                                  FontWeight.w800,
                              color: primaryColor,
                              height: 1,
                            ),
                          ),
                          Text(
                            'Account',
                            style: GoogleFonts.poppins(
                              fontSize: 58,
                              fontWeight:
                                  FontWeight.w800,
                              color: darkBlue,
                              height: 1,
                            ),
                          ),

                          const SizedBox(height: 24),

                          // EMAIL INSTRUCTION
                          Text(
                            'Enter the 6-digit code sent to '
                            '${_maskEmail(widget.email)}.',
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              color: darkBlue,
                            ),
                          ),

                          const SizedBox(height: 14),

                          // SIX CODE BOXES
                          Row(
                            children: List.generate(
                              6,
                              (index) => _codeBox(index),
                            ),
                          ),

                          if (_errorMessage != null)
                            Padding(
                              padding:
                                  const EdgeInsets.only(
                                top: 10,
                              ),
                              child: Text(
                                _errorMessage!,
                                style: GoogleFonts.poppins(
                                  color: Colors.red,
                                  fontSize: 11,
                                ),
                              ),
                            ),

                          const SizedBox(height: 22),

                          // VERIFY BUTTON
                          Center(
                            child: SizedBox(
                              width: 265,
                              height: 45,
                              child: ElevatedButton(
                                onPressed: _isLoading ? null : _verifyCode,
                                style:
                                    ElevatedButton.styleFrom(
                                  backgroundColor:
                                      primaryColor,
                                  foregroundColor:
                                      Colors.white,
                                  elevation: 4,
                                  shape:
                                      RoundedRectangleBorder(
                                    borderRadius:
                                        BorderRadius.circular(
                                      30,
                                    ),
                                  ),
                                ),
                                child: _isLoading
                                    ? const SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.white,
                                        ),
                                      )
                                    : Text(
                                        'Verify',
                                        style: GoogleFonts.poppins(
                                          fontSize: 14,
                                          fontWeight:
                                              FontWeight.w600,
                                        ),
                                      ),
                              ),
                            ),
                          ),

                          const SizedBox(height: 14),

                          // RESEND CODE BUTTON
                          Center(
                            child: SizedBox(
                              width: 265,
                              height: 45,
                              child: ElevatedButton(
                                onPressed: _seconds == 0 && !_isLoading
                                    ? _resendCode
                                    : null,
                                style:
                                    ElevatedButton.styleFrom(
                                  backgroundColor:
                                      const Color(0xFFDDF1F6),
                                  foregroundColor:
                                      primaryColor,
                                  disabledBackgroundColor:
                                      const Color(0xFFDDF1F6),
                                  disabledForegroundColor:
                                      primaryColor,
                                  elevation: 3,
                                  shape:
                                      RoundedRectangleBorder(
                                    borderRadius:
                                        BorderRadius.circular(
                                      30,
                                    ),
                                  ),
                                ),
                                child: Text(
                                  _seconds > 0
                                      ? 'Resend code in $countdown'
                                      : 'Resend code',
                                  style: GoogleFonts.poppins(
                                    fontSize: 13,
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
            ],
          ),
        ),
      ),
    );
  }
}
