
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:typed_data';
import 'package:image_picker/image_picker.dart';

class EditProfileScreen extends StatefulWidget {
  final String fullName;
  final String email;
  final String program;
  final String block;
  final String contact;
  final Uint8List? profileImage;

  const EditProfileScreen({
    super.key,
    this.fullName = 'Yela Cueto',
    this.email = 'student@example.com',
    this.program = 'BS Computer Science',
    this.block = 'CS 3103',
    this.contact = '',
    this.profileImage,
  });

  @override
  State<EditProfileScreen> createState() =>
      _EditProfileScreenState();
}

class _EditProfileScreenState
    extends State<EditProfileScreen> {
  static const primaryColor = Color(0xFF2B6D86);
  static const darkBlue = Color(0xFF17485F);
  static const headerColor = Color(0xFF4385A0);

  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
late final TextEditingController _emailController;
late final TextEditingController _blockController;
late final TextEditingController _contactController;

late String _selectedProgram;

final ImagePicker _imagePicker = ImagePicker();
Uint8List? _profileImage;

  final List<String> _programs = [
    'BS Computer Science',
    'BS Information Technology',
    'BS Information Systems',
  ];

  @override
void initState() {
  super.initState();

  _nameController = TextEditingController(
    text: widget.fullName,
  );

  _emailController = TextEditingController(
    text: widget.email,
  );

  _blockController = TextEditingController(
    text: widget.block,
  );

  _contactController = TextEditingController(
    text: widget.contact,
  );

  _selectedProgram = widget.program;
  _profileImage = widget.profileImage;
}

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _blockController.dispose();
    _contactController.dispose();
    super.dispose();
  }

  // GENERATE PROFILE INITIALS
  String get _initials {
    final name = _nameController.text.trim();

    if (name.isEmpty) return '?';

    final words = name.split(RegExp(r'\s+'));

    if (words.length == 1) {
      return words.first[0].toUpperCase();
    }

    return (
      words.first[0] + words.last[0]
    ).toUpperCase();
  }

  // INPUT FIELD DESIGN
  InputDecoration _decoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: GoogleFonts.poppins(
        fontSize: 13,
        color: darkBlue.withValues(alpha: 0.5),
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

  // FIELD LABEL
  Widget _label(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Text(
        title,
        style: GoogleFonts.poppins(
          fontSize: 12,
          color: darkBlue,
        ),
      ),
    );
  }

  // REUSABLE TEXT FIELD
  Widget _textField({
    required String label,
    required String hint,
    required TextEditingController controller,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
    ValueChanged<String>? onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label(label),

        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          onChanged: onChanged,
          validator: validator,
          style: GoogleFonts.poppins(
            fontSize: 13,
            color: darkBlue,
          ),
          decoration: _decoration(hint),
        ),

        const SizedBox(height: 19),
      ],
    );
  }

  
Future<void> _pickProfileImage() async {
  try {
    final XFile? image = await _imagePicker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );

    if (image == null) return;

    final bytes = await image.readAsBytes();

    if (!mounted) return;

    setState(() {
      _profileImage = bytes;
    });
  } catch (e) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Unable to select image.'),
      ),
    );
  }
}
  // SAVE CHANGES
  void _saveChanges() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    FocusScope.of(context).unfocus();

    Navigator.pop(context, <String, dynamic>{
  'fullName': _nameController.text.trim(),
  'email': _emailController.text.trim(),
  'program': _selectedProgram,
  'block': _blockController.text.trim(),
  'contact': _contactController.text.trim(),
  'profileImage': _profileImage,
});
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
                        Navigator.pop(context);
                      },
                      icon: const Icon(
                        Icons.arrow_back,
                        color: Colors.white,
                        size: 22,
                      ),
                    ),

                    Text(
                      'Edit profile',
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
                    23, 30, 23, 30,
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
                            // AVATAR AND NAME
                            Row(
                              children: [
                                CircleAvatar(
  radius: 48,
  backgroundColor: const Color(0xFF2B6D86),
  backgroundImage: _profileImage != null
      ? MemoryImage(_profileImage!)
      : null,
  child: _profileImage == null
      ? Text(
          _initials,
          style: GoogleFonts.poppins(
            fontSize: 32,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        )
      : null,
),

                                const SizedBox(width: 12),

                                Expanded(
                                  child: Column(
                                    children: [
                                      Text(
                                        _nameController.text,
                                        textAlign: TextAlign.center,
                                        maxLines: 2,
                                        overflow:
                                            TextOverflow.ellipsis,
                                        style: GoogleFonts.poppins(
                                          fontSize: 30,
                                          fontWeight: FontWeight.w700,
                                          color: darkBlue,
                                          height: 1.1,
                                        ),
                                      ),

                                      const SizedBox(height: 12),

                                      SizedBox(
                                        width: double.infinity,
                                        height: 38,
                                        child: OutlinedButton(
                                          onPressed: _pickProfileImage,
                                          style:
                                              OutlinedButton.styleFrom(
                                            padding: EdgeInsets.zero,
                                            foregroundColor:
                                                primaryColor,
                                            backgroundColor:
                                                const Color(
                                                  0xFFD9F3FA,
                                                ),
                                            side: const BorderSide(
                                              color: primaryColor,
                                              width: 1.5,
                                            ),
                                            shape:
                                                RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(
                                                17,
                                              ),
                                            ),
                                          ),
                                          child: Text(
                                            'Change Photo',
                                            style: GoogleFonts.poppins(
                                              fontSize: 12,
                                              fontWeight:
                                                  FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 22),

                            // FULL NAME
                            _textField(
                              label: 'Full name',
                              hint: 'Enter full name',
                              controller: _nameController,
                              onChanged: (value) {
                                setState(() {});
                              },
                              validator: (value) {
                                if (value == null ||
                                    value.trim().isEmpty) {
                                  return 'Please enter your full name';
                                }

                                return null;
                              },
                            ),

                            // INSTITUTIONAL EMAIL
                            _textField(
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

                            // PROGRAM
                            _label('Program'),

                            DropdownButtonFormField<String>(
                              initialValue: _selectedProgram,
                              isExpanded: true,
                              decoration: _decoration(
                                'Select program',
                              ),
                              dropdownColor: Colors.white,
                              icon: const Icon(
                                Icons.keyboard_arrow_down,
                                color: primaryColor,
                              ),
                              style: GoogleFonts.poppins(
                                fontSize: 13,
                                color: darkBlue,
                              ),
                              items: _programs.map((program) {
                                return DropdownMenuItem<String>(
                                  value: program,
                                  child: Text(program),
                                );
                              }).toList(),
                              onChanged: (value) {
                                if (value != null) {
                                  setState(() {
                                    _selectedProgram = value;
                                  });
                                }
                              },
                            ),

                            const SizedBox(height: 19),

                            // BLOCK YEAR
                            _textField(
                              label: 'Block Year',
                              hint: 'Enter block year',
                              controller: _blockController,
                              validator: (value) {
                                if (value == null ||
                                    value.trim().isEmpty) {
                                  return 'Please enter your block';
                                }

                                return null;
                              },
                            ),

                            // CONTACT NUMBER
                            _textField(
                              label: 'Contact number',
                              hint: '09XX XXX XXXX',
                              controller: _contactController,
                              keyboardType: TextInputType.phone,
                              validator: (value) {
                                final number = (value ?? '')
                                    .replaceAll(' ', '');

                                if (number.isEmpty) {
                                  return null;
                                }

                                if (!RegExp(
                                  r'^09[0-9]{9}$',
                                ).hasMatch(number)) {
                                  return 'Enter a valid mobile number';
                                }

                                return null;
                              },
                            ),

                            const SizedBox(height: 15),

                            // SAVE CHANGES BUTTON
                            Center(
                              child: SizedBox(
                                width: 265,
                                height: 45,
                                child: ElevatedButton(
                                  onPressed: _saveChanges,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: primaryColor,
                                    foregroundColor: Colors.white,
                                    elevation: 4,
                                    shape: RoundedRectangleBorder(
                                      borderRadius:
                                          BorderRadius.circular(30),
                                    ),
                                  ),
                                  child: Text(
                                    'Save Changes',
                                    style: GoogleFonts.poppins(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),
                            ),

                            const SizedBox(height: 17),

                            // CANCEL BUTTON
                            Center(
                              child: SizedBox(
                                width: 265,
                                height: 45,
                                child: ElevatedButton(
                                  onPressed: () {
                                    Navigator.pop(context);
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.white,
                                    foregroundColor: primaryColor,
                                    elevation: 4,
                                    side: const BorderSide(
                                      color: primaryColor,
                                      width: 1.5,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius:
                                          BorderRadius.circular(30),
                                    ),
                                  ),
                                  child: Text(
                                    'Cancel',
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
