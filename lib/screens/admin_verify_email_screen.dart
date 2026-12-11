
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../services/auth_service.dart';
import 'admin_home_screen.dart';
import 'admin_profile_screen.dart';

class AdminVerifyEmailScreen extends StatefulWidget {
  final String email;

  const AdminVerifyEmailScreen({
    super.key,
    this.email = 'lannie.palad@cics.edu.ph',
  });

  @override
  State<AdminVerifyEmailScreen> createState() =>
      _AdminVerifyEmailScreenState();
}

class _AdminVerifyEmailScreenState
    extends State<AdminVerifyEmailScreen> {
  static const primary = Color(0xFF2E6E8E);
  static const dark = Color(0xFF1B4B66);
  static const muted = Color(0xFF57788A);
  static const border = Color(0xFF81A9BE);

  final controllers = List.generate(
    6,
    (_) => TextEditingController(),
  );

  final focusNodes = List.generate(
    6,
    (_) => FocusNode(),
  );

  Timer? _timer;

  int _remainingSeconds = 300;

  String? _error;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();

    for (final controller in controllers) {
      controller.dispose();
    }

    for (final node in focusNodes) {
      node.dispose();
    }

    super.dispose();
  }

  TextStyle _style(
    double size, {
    Color color = dark,
    FontWeight weight = FontWeight.w400,
  }) {
    return GoogleFonts.poppins(
      fontSize: size,
      color: color,
      fontWeight: weight,
    );
  }

  void _startTimer() {
    _timer?.cancel();

    _timer = Timer.periodic(
      const Duration(seconds: 1),
      (timer) {
        if (!mounted) return;

        setState(() {
          if (_remainingSeconds > 0) {
            _remainingSeconds--;
          } else {
            timer.cancel();
          }
        });
      },
    );
  }

  String get _remainingTime {
    final minutes = _remainingSeconds ~/ 60;
    final seconds = _remainingSeconds % 60;

    return '$minutes:'
        '${seconds.toString().padLeft(2, '0')}';
  }

  String get _maskedEmail {
    final parts = widget.email.split('@');

    if (parts.length != 2 ||
        parts.first.isEmpty) {
      return widget.email;
    }

    return '${parts.first[0]}•••@${parts.last}';
  }

  // VERIFY CODE
  Future<void> _verifyCode() async {
    if (_isLoading) return;
    FocusScope.of(context).unfocus();

    final code = controllers
        .map((controller) => controller.text)
        .join();

    if (_remainingSeconds <= 0) {
      setState(() {
        _error =
            'Verification code expired. Resend code.';
      });

      return;
    }

    if (code.length != 6) {
      setState(() {
        _error = 'Enter the complete 6-digit code.';
      });

      return;
    }

    setState(() {
      _error = null;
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

      if (profile == null || profile.role != 'admin') {
        await AuthService.instance.signOut();
        if (!mounted) return;
        setState(() {
          _error = 'Administrator access is required for this portal.';
        });
        return;
      }

      AdminAccount.syncFromProfile(profile);
      _timer?.cancel();

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (context) => const AdminHomeScreen(),
        ),
        (route) => false,
      );
    } on AuthException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Verification failed: $e';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // RESEND VERIFICATION CODE
  Future<void> _resendCode() async {
    if (_isLoading) return;

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      await AuthService.instance.resendSignupOtp(widget.email);
      if (!mounted) return;

      for (final controller in controllers) {
        controller.clear();
      }

      setState(() {
        _remainingSeconds = 300;
      });

      _startTimer();

      focusNodes.first.requestFocus();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Verification code resent.'),
          backgroundColor: primary,
        ),
      );
    } on AuthException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Could not resend code: $e';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // SIX OTP INPUT BOXES
  Widget _otpFields() {
    return Row(
      children: List.generate(6, (index) {
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(
              right: index == 5 ? 0 : 12,
            ),
            child: SizedBox(
              height: 80,
              child: TextField(
                controller: controllers[index],
                focusNode: focusNodes[index],
                keyboardType: TextInputType.number,
                textAlign: TextAlign.center,
                maxLength: 1,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                ],
                style: _style(
                  28,
                  weight: FontWeight.w700,
                ),
                decoration: InputDecoration(
                  counterText: '',
                  contentPadding:
                      const EdgeInsets.symmetric(
                    vertical: 20,
                  ),
                  filled: true,
                  fillColor: Colors.white,
                  enabledBorder: OutlineInputBorder(
                    borderRadius:
                        BorderRadius.circular(10),
                    borderSide: BorderSide(
                      color: _error == null
                          ? border
                          : Colors.red,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius:
                        BorderRadius.circular(10),
                    borderSide: const BorderSide(
                      color: primary,
                      width: 2,
                    ),
                  ),
                ),
                onChanged: (value) {
                  setState(() {
                    _error = null;
                  });

                  if (value.isNotEmpty &&
                      index < 5) {
                    focusNodes[index + 1]
                        .requestFocus();
                  }

                  if (value.isEmpty &&
                      index > 0) {
                    focusNodes[index - 1]
                        .requestFocus();
                  }

                  if (index == 5 &&
                      value.isNotEmpty) {
                    focusNodes[index].unfocus();
                  }
                },
                onSubmitted: (_) => _verifyCode(),
              ),
            ),
          ),
        );
      }),
    );
  }

  // ROAM BRANDING PANEL
  Widget _brandingPanel() {
    return Container(
      color: primary,
      alignment: Alignment.center,
      padding: const EdgeInsets.all(32),
      child: SingleChildScrollView(
        child: Column(
          mainAxisAlignment:
              MainAxisAlignment.center,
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
                21,
                color: Colors.white,
              ).copyWith(height: 1.6),
            ),
          ],
        ),
      ),
    );
  }

  // VERIFICATION CARD
  Widget _verificationCard() {
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(
        maxWidth: 630,
      ),
      padding: const EdgeInsets.all(46),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFB4D5E4),
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x142E6E8E),
            blurRadius: 24,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Text(
            'Verify your email',
            style: _style(
              40,
              weight: FontWeight.w700,
            ),
          ),

          const SizedBox(height: 14),

          Text(
            'Enter the 6-digit code sent to '
            '$_maskedEmail.\n'
            'It expires in 5 minutes.',
            style: _style(
              16,
              color: muted,
            ).copyWith(height: 1.7),
          ),

          const SizedBox(height: 32),

          Text(
            'Verification code',
            style: _style(
              14,
              weight: FontWeight.w500,
            ),
          ),

          const SizedBox(height: 14),

          _otpFields(),

          if (_error != null) ...[
            const SizedBox(height: 10),
            Text(
              _error!,
              style: _style(
                13,
                color: Colors.red.shade700,
              ),
            ),
          ],

          const SizedBox(height: 8),

          Row(
            children: [
              Text(
                'Expires in $_remainingTime',
                style: _style(
                  12,
                  color: muted,
                ),
              ),
              const Spacer(),
              TextButton(
                onPressed: _isLoading ? null : _resendCode,
                child: Text(
                  'Resend code',
                  style: _style(
                    14,
                    color: primary,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 22),

          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              onPressed: _isLoading ? null : _verifyCode,
              style: ElevatedButton.styleFrom(
                backgroundColor: dark,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.circular(10),
                ),
              ),
              child: _isLoading
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Text(
                      'Verify code',
                      style: _style(
                        16,
                        color: Colors.white,
                        weight: FontWeight.w600,
                      ),
                    ),
            ),
          ),

          const SizedBox(height: 18),

          Center(
            child: TextButton(
              onPressed: () =>
                  Navigator.pop(context),
              child: Text(
                'Back to sign in',
                style: _style(
                  14,
                  color: primary,
                ).copyWith(
                  decoration:
                      TextDecoration.underline,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // RESPONSIVE SCREEN LAYOUT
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
            if (constraints.maxWidth < 900) {
              return SingleChildScrollView(
                child: Column(
                  children: [
                    Container(
                      width: double.infinity,
                      color: primary,
                      padding:
                          const EdgeInsets.all(24),
                      child: Image.asset(
                        'assets/images/roam_logo_white_header.png',
                        height: 50,
                      ),
                    ),
                    Padding(
                      padding:
                          const EdgeInsets.all(20),
                      child: _verificationCard(),
                    ),
                  ],
                ),
              );
            }

            return Row(
              children: [
                Expanded(
                  flex: 41,
                  child: _brandingPanel(),
                ),
                Expanded(
                  flex: 59,
                  child: Center(
                    child: SingleChildScrollView(
                      padding:
                          const EdgeInsets.all(40),
                      child: _verificationCard(),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
