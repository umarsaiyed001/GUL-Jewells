import 'dart:typed_data';
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:image_picker/image_picker.dart';

import 'login_screen.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  // =====================================================
  // PREMIUM JEWELLERY COLORS
  // SAME AS SPLASH + LOGIN SCREEN
  // =====================================================

  static const Color ivory = Color(0xFFF8F4EE);
  static const Color softIvory = Color(0xFFF1EAE1);

  static const Color burgundy = Color(0xFF5A1725);
  static const Color darkBurgundy = Color(0xFF3E0D18);

  static const Color champagneGold = Color(0xFFC6A15B);
  static const Color lightGold = Color(0xFFD8BC82);

  static const Color mutedText = Color(0xFF80766D);

  // =====================================================
  // CONTROLLERS
  // =====================================================

  final TextEditingController _nameController =
  TextEditingController();

  final TextEditingController _emailController =
  TextEditingController();

  final TextEditingController _passwordController =
  TextEditingController();

  final TextEditingController _confirmPasswordController =
  TextEditingController();

  final TextEditingController _phoneController =
  TextEditingController();

  final TextEditingController _addressController =
  TextEditingController();

  final TextEditingController _cityController =
  TextEditingController();

  final TextEditingController _stateController =
  TextEditingController();

  final TextEditingController _pincodeController =
  TextEditingController();

  final GlobalKey<FormState> _formKey =
  GlobalKey<FormState>();

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _isLoading = false;

  // =====================================================
  // PROFILE IMAGE
  // =====================================================

  XFile? _profileImage;

  final ImagePicker _imagePicker = ImagePicker();

  // =====================================================
  // PICK PROFILE IMAGE
  // =====================================================

  Future<void> _pickProfileImage() async {
    try {
      final XFile? pickedFile =
      await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
        maxWidth: 800,
        maxHeight: 800,
      );

      if (pickedFile == null) {
        debugPrint('PROFILE IMAGE SELECTED: false');
        return;
      }

      debugPrint(
        'PROFILE IMAGE SELECTED: true - ${pickedFile.name}',
      );

      setState(() {
        _profileImage = pickedFile;
      });
    } catch (e) {
      debugPrint(
        'PROFILE IMAGE PICK ERROR: $e',
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Unable to select profile photo: $e',
          ),
          backgroundColor: darkBurgundy,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }
  // =====================================================
  // REGISTER USER
  // =====================================================

  Future<void> _registerUser() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    FocusScope.of(context).unfocus();

    setState(() {
      _isLoading = true;
    });

    try {
      final String name =
      _nameController.text.trim();

      final String email =
      _emailController.text.trim();

      final String password =
      _passwordController.text.trim();

      // ============================================
      // CREATE FIREBASE ACCOUNT
      // ============================================

      final UserCredential credential =
      await FirebaseAuth.instance
          .createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final User? user = credential.user;

      if (user == null) {
        throw Exception(
          'Unable to create user.',
        );
      }

      final String uid = user.uid;

      // ============================================
      // UPDATE FIREBASE DISPLAY NAME
      // ============================================

      await user.updateDisplayName(name);

      // ============================================
      // SAVE USER DATA IN FIRESTORE
      // ============================================

      final Map<String, dynamic> userData = {
        'uid': uid,
        'name': name,
        'email': email,
        'phone': _phoneController.text.trim(),
        'address': _addressController.text.trim(),
        'city': _cityController.text.trim(),
        'state': _stateController.text.trim(),
        'pincode': _pincodeController.text.trim(),
        'role': 'customer',
        'createdAt': FieldValue.serverTimestamp(),
      };

      await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .set(userData);

      // ============================================
      // SAVE BASIC DATA LOCALLY
      // ============================================

      final SharedPreferences prefs =
      await SharedPreferences.getInstance();

      await prefs.setString(
        'user_uid',
        uid,
      );

      await prefs.setString(
        'user_name',
        name,
      );

      await prefs.setString(
        'user_email',
        email,
      );

      // ============================================
      // SAVE PROFILE PHOTO LOCALLY
      // NO FIREBASE STORAGE
      // ============================================

      if (_profileImage != null) {
        try {
          final Uint8List imageBytes =
          await _profileImage!.readAsBytes();

          final String imageBase64 =
          base64Encode(imageBytes);

          await prefs.setString(
            'profileImageBase64',
            imageBase64,
          );
          final String? verifyImage =
          prefs.getString('profileImageBase64');

          debugPrint(
            'PROFILE IMAGE VERIFY AFTER SAVE: '
                '${verifyImage != null && verifyImage.isNotEmpty}',
          );

          debugPrint('PROFILE IMAGE SAVED: true');
        } catch (e) {
          debugPrint(
            'PROFILE IMAGE SAVE ERROR: $e',
          );
        }
      } else {
        debugPrint('PROFILE IMAGE SAVED: false - no image selected');
      }
      // ============================================
      // SIGN OUT AFTER REGISTRATION
      // ============================================

      await FirebaseAuth.instance.signOut();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Account created successfully. Please login.',
          ),
          backgroundColor: darkBurgundy,
          behavior: SnackBarBehavior.floating,
        ),
      );

      // ============================================
      // GO TO LOGIN
      // ============================================

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) =>
          const LoginScreen(),
        ),
      );
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;

      String message =
          'Unable to create account.';

      if (e.code ==
          'email-already-in-use') {
        message =
        'This email is already registered.';
      } else if (e.code ==
          'weak-password') {
        message =
        'Password is too weak.';
      } else if (e.code ==
          'invalid-email') {
        message =
        'Please enter a valid email address.';
      }

      ScaffoldMessenger.of(context)
          .showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: darkBurgundy,
          behavior:
          SnackBarBehavior.floating,
        ),
      );
    } on FirebaseException catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(
        SnackBar(
          content: Text(
            'Something went wrong: ${e.message ?? 'Please try again.'}',
          ),
          backgroundColor: darkBurgundy,
          behavior:
          SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(
        SnackBar(
          content: Text(
            'Something went wrong: $e',
          ),
          backgroundColor: darkBurgundy,
          behavior:
          SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // =====================================================
  // INPUT DECORATION
  // NO LABEL TEXT INSIDE FIELD
  // =====================================================

  InputDecoration _inputDecoration({
    required IconData icon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      prefixIcon: Icon(
        icon,
        color: champagneGold,
        size: 20,
      ),

      suffixIcon: suffixIcon,

      hintStyle: const TextStyle(
        color: mutedText,
        fontSize: 12,
      ),

      filled: true,
      fillColor: softIvory,

      contentPadding:
      const EdgeInsets.symmetric(
        horizontal: 18,
        vertical: 17,
      ),

      border: OutlineInputBorder(
        borderRadius:
        BorderRadius.circular(14),
        borderSide: BorderSide(
          color: champagneGold.withValues(
            alpha: 0.25,
          ),
        ),
      ),

      enabledBorder: OutlineInputBorder(
        borderRadius:
        BorderRadius.circular(14),
        borderSide: BorderSide(
          color: champagneGold.withValues(
            alpha: 0.25,
          ),
        ),
      ),

      focusedBorder: OutlineInputBorder(
        borderRadius:
        BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: champagneGold,
          width: 1.4,
        ),
      ),

      errorBorder: OutlineInputBorder(
        borderRadius:
        BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: Colors.redAccent,
        ),
      ),

      focusedErrorBorder:
      OutlineInputBorder(
        borderRadius:
        BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: Colors.redAccent,
          width: 1.2,
        ),
      ),
    );
  }

  // =====================================================
  // DISPOSE
  // =====================================================

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _pincodeController.dispose();

    super.dispose();
  }

  // =====================================================
  // BUILD
  // =====================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ivory,

      body: SafeArea(
        child: Stack(
          children: [

            // =================================================
            // TOP DECORATIVE LINE
            // =================================================

            Positioned(
              top: 28,
              left: 35,
              right: 35,
              child: Container(
                height: 1,
                color:
                champagneGold.withValues(
                  alpha: 0.45,
                ),
              ),
            ),

            // =================================================
            // BOTTOM DECORATIVE LINE
            // =================================================

            Positioned(
              bottom: 28,
              left: 35,
              right: 35,
              child: Container(
                height: 1,
                color:
                champagneGold.withValues(
                  alpha: 0.45,
                ),
              ),
            ),

            // =================================================
            // MAIN CONTENT
            // =================================================

            Center(
              child: SingleChildScrollView(
                padding:
                const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 55,
                ),

                child: ConstrainedBox(
                  constraints:
                  const BoxConstraints(
                    maxWidth: 550,
                  ),

                  // =================================================
                  // STACK FOR DARK BACK CARD + WHITE CARD
                  // =================================================

                  child: Stack(
                    clipBehavior: Clip.none,
                    alignment: Alignment.center,

                    children: [

                      // =================================================
                      // DARK BURGUNDY BACK CARD
                      // =================================================

                      Positioned(
                        left: -9,
                        right: -9,
                        top: -9,
                        bottom: -9,

                        child: IgnorePointer(
                          child: Container(
                            decoration:
                            BoxDecoration(
                              color:
                              darkBurgundy,

                              borderRadius:
                              BorderRadius
                                  .circular(
                                36,
                              ),

                              boxShadow: [
                                BoxShadow(
                                  color:
                                  darkBurgundy
                                      .withValues(
                                    alpha: 0.18,
                                  ),
                                  blurRadius: 22,
                                  spreadRadius: 1,
                                  offset:
                                  const Offset(
                                    0,
                                    7,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                      // =================================================
                      // WHITE MAIN CARD
                      // =================================================

                      Container(
                        width:
                        double.infinity,

                        padding:
                        const EdgeInsets
                            .fromLTRB(
                          30,
                          34,
                          30,
                          30,
                        ),

                        decoration:
                        BoxDecoration(
                          color: Colors.white,

                          borderRadius:
                          BorderRadius
                              .circular(
                            29,
                          ),

                          border: Border.all(
                            color:
                            champagneGold
                                .withValues(
                              alpha: 0.45,
                            ),
                            width: 1,
                          ),

                          boxShadow: [
                            BoxShadow(
                              color:
                              darkBurgundy
                                  .withValues(
                                alpha: 0.10,
                              ),
                              blurRadius: 30,
                              offset:
                              const Offset(
                                0,
                                14,
                              ),
                            ),

                            BoxShadow(
                              color:
                              champagneGold
                                  .withValues(
                                alpha: 0.08,
                              ),
                              blurRadius: 20,
                              spreadRadius: 1,
                            ),
                          ],
                        ),

                        child: Form(
                          key: _formKey,

                          child: Column(
                            children: [

                              // =================================
                              // ESTABLISHED
                              // =================================

                              const Text(
                                'EST. 2024',

                                style: TextStyle(
                                  color:
                                  champagneGold,
                                  fontSize: 10,
                                  fontWeight:
                                  FontWeight
                                      .w600,
                                  letterSpacing: 4,
                                ),
                              ),

                              const SizedBox(
                                height: 16,
                              ),

                              // =================================
                              // LOGO
                              // =================================

                              Image.asset(
                                'assets/jewells_logo.png',

                                width: 125,
                                height: 95,

                                fit: BoxFit.contain,
                              ),

                              const SizedBox(
                                height: 2,
                              ),

                              // =================================
                              // BRAND
                              // =================================

                              const Text(
                                'GUL JEWELS',

                                style: TextStyle(
                                  color: burgundy,
                                  fontSize: 22,
                                  fontWeight:
                                  FontWeight
                                      .w600,
                                  letterSpacing: 5,
                                ),
                              ),

                              const SizedBox(
                                height: 13,
                              ),

                              // =================================
                              // DECORATIVE LINE
                              // =================================

                              Row(
                                mainAxisAlignment:
                                MainAxisAlignment
                                    .center,
                                children: [

                                  Container(
                                    width: 42,
                                    height: 1,
                                    color:
                                    champagneGold,
                                  ),

                                  const Padding(
                                    padding:
                                    EdgeInsets
                                        .symmetric(
                                      horizontal: 10,
                                    ),
                                    child: Icon(
                                      Icons
                                          .diamond_outlined,
                                      color:
                                      champagneGold,
                                      size: 13,
                                    ),
                                  ),

                                  Container(
                                    width: 42,
                                    height: 1,
                                    color:
                                    champagneGold,
                                  ),
                                ],
                              ),

                              const SizedBox(
                                height: 23,
                              ),

                              // =================================
                              // CREATE ACCOUNT
                              // =================================

                              const Text(
                                'CREATE ACCOUNT',

                                style: TextStyle(
                                  color: burgundy,
                                  fontSize: 19,
                                  fontWeight:
                                  FontWeight
                                      .w600,
                                  letterSpacing: 2.5,
                                ),
                              ),

                              const SizedBox(
                                height: 7,
                              ),

                              const Text(
                                'Begin your journey with GUL Jewels',

                                textAlign:
                                TextAlign.center,

                                style: TextStyle(
                                  color: mutedText,
                                  fontSize: 12,
                                  letterSpacing:
                                  0.3,
                                ),
                              ),

                              const SizedBox(
                                height: 26,
                              ),

                              // =================================
                              // FULL NAME LABEL
                              // =================================

                              const Align(
                                alignment:
                                Alignment
                                    .centerLeft,
                                child: Text(
                                  'FULL NAME',

                                  style: TextStyle(
                                    color: burgundy,
                                    fontSize: 10,
                                    fontWeight:
                                    FontWeight
                                        .w600,
                                    letterSpacing:
                                    1.5,
                                  ),
                                ),
                              ),

                              const SizedBox(
                                height: 8,
                              ),

                              // =================================
                              // NAME FIELD
                              // =================================

                              TextFormField(
                                controller:
                                _nameController,

                                textCapitalization:
                                TextCapitalization
                                    .words,

                                decoration:
                                _inputDecoration(
                                  icon:
                                  Icons
                                      .person_outline,
                                ).copyWith(
                                  hintText:
                                  'Enter your full name',
                                ),

                                validator:
                                    (value) {
                                  if (value ==
                                      null ||
                                      value
                                          .trim()
                                          .isEmpty) {
                                    return 'Please enter your name';
                                  }

                                  if (value
                                      .trim()
                                      .length <
                                      2) {
                                    return 'Please enter a valid name';
                                  }

                                  return null;
                                },
                              ),

                              const SizedBox(
                                height: 17,
                              ),

                              // =================================
                              // EMAIL LABEL
                              // =================================

                              const Align(
                                alignment:
                                Alignment
                                    .centerLeft,
                                child: Text(
                                  'EMAIL ADDRESS',

                                  style: TextStyle(
                                    color: burgundy,
                                    fontSize: 10,
                                    fontWeight:
                                    FontWeight
                                        .w600,
                                    letterSpacing:
                                    1.5,
                                  ),
                                ),
                              ),

                              const SizedBox(
                                height: 8,
                              ),

                              // =================================
                              // EMAIL FIELD
                              // =================================

                              TextFormField(
                                controller:
                                _emailController,

                                keyboardType:
                                TextInputType
                                    .emailAddress,

                                decoration:
                                _inputDecoration(
                                  icon:
                                  Icons
                                      .email_outlined,
                                ).copyWith(
                                  hintText:
                                  'Enter your email',
                                ),

                                validator:
                                    (value) {
                                  if (value ==
                                      null ||
                                      value
                                          .trim()
                                          .isEmpty) {
                                    return 'Please enter your email';
                                  }

                                  if (!value
                                      .contains('@')) {
                                    return 'Please enter a valid email';
                                  }

                                  return null;
                                },
                              ),

                              const SizedBox(
                                height: 17,
                              ),

                              // =================================
                              // PASSWORD LABEL
                              // =================================

                              const Align(
                                alignment:
                                Alignment
                                    .centerLeft,
                                child: Text(
                                  'PASSWORD',

                                  style: TextStyle(
                                    color: burgundy,
                                    fontSize: 10,
                                    fontWeight:
                                    FontWeight
                                        .w600,
                                    letterSpacing:
                                    1.5,
                                  ),
                                ),
                              ),

                              const SizedBox(
                                height: 8,
                              ),

                              // =================================
                              // PASSWORD FIELD
                              // =================================

                              TextFormField(
                                controller:
                                _passwordController,

                                obscureText:
                                _obscurePassword,

                                decoration:
                                _inputDecoration(
                                  icon:
                                  Icons
                                      .lock_outline,

                                  suffixIcon:
                                  IconButton(
                                    icon: Icon(
                                      _obscurePassword
                                          ? Icons
                                          .visibility_off_outlined
                                          : Icons
                                          .visibility_outlined,
                                      color:
                                      champagneGold,
                                    ),

                                    onPressed: () {
                                      setState(() {
                                        _obscurePassword =
                                        !_obscurePassword;
                                      });
                                    },
                                  ),
                                ).copyWith(
                                  hintText:
                                  'Create a password',
                                ),

                                validator:
                                    (value) {
                                  if (value ==
                                      null ||
                                      value.isEmpty) {
                                    return 'Please enter a password';
                                  }

                                  if (value.length <
                                      6) {
                                    return 'Password must be at least 6 characters';
                                  }

                                  return null;
                                },
                              ),

                              const SizedBox(
                                height: 17,
                              ),

                              // =================================
                              // CONFIRM PASSWORD LABEL
                              // =================================

                              const Align(
                                alignment:
                                Alignment
                                    .centerLeft,
                                child: Text(
                                  'CONFIRM PASSWORD',

                                  style: TextStyle(
                                    color: burgundy,
                                    fontSize: 10,
                                    fontWeight:
                                    FontWeight
                                        .w600,
                                    letterSpacing:
                                    1.5,
                                  ),
                                ),
                              ),

                              const SizedBox(
                                height: 8,
                              ),

                              // =================================
                              // CONFIRM PASSWORD FIELD
                              // =================================

                              TextFormField(
                                controller:
                                _confirmPasswordController,

                                obscureText:
                                _obscureConfirmPassword,

                                decoration:
                                _inputDecoration(
                                  icon:
                                  Icons
                                      .lock_reset_outlined,

                                  suffixIcon:
                                  IconButton(
                                    icon: Icon(
                                      _obscureConfirmPassword
                                          ? Icons
                                          .visibility_off_outlined
                                          : Icons
                                          .visibility_outlined,
                                      color:
                                      champagneGold,
                                    ),

                                    onPressed: () {
                                      setState(() {
                                        _obscureConfirmPassword =
                                        !_obscureConfirmPassword;
                                      });
                                    },
                                  ),
                                ).copyWith(
                                  hintText:
                                  'Confirm your password',
                                ),

                                validator:
                                    (value) {
                                  if (value ==
                                      null ||
                                      value.isEmpty) {
                                    return 'Please confirm your password';
                                  }

                                  if (value !=
                                      _passwordController
                                          .text) {
                                    return 'Passwords do not match';
                                  }

                                  return null;
                                },
                              ),

                              const SizedBox(
                                height: 17,
                              ),

                              // =================================
                              // PHONE NUMBER
                              // =================================

                              const Align(
                                alignment:
                                Alignment
                                    .centerLeft,
                                child: Text(
                                  'PHONE NUMBER',
                                  style: TextStyle(
                                    color: burgundy,
                                    fontSize: 10,
                                    fontWeight:
                                    FontWeight
                                        .w600,
                                    letterSpacing:
                                    1.5,
                                  ),
                                ),
                              ),

                              const SizedBox(
                                height: 8,
                              ),

                              TextFormField(
                                controller:
                                _phoneController,
                                keyboardType:
                                TextInputType.phone,
                                maxLength: 10,
                                decoration:
                                _inputDecoration(
                                  icon: Icons
                                      .phone_outlined,
                                ).copyWith(
                                  hintText:
                                  'Enter 10-digit mobile number',
                                  counterText: '',
                                ),
                                validator: (value) {
                                  final v =
                                      value?.trim() ??
                                          '';

                                  if (!RegExp(
                                    r'^[6-9]\d{9}$',
                                  ).hasMatch(v)) {
                                    return 'Enter a valid 10-digit phone number';
                                  }

                                  return null;
                                },
                              ),

                              const SizedBox(
                                height: 17,
                              ),

                              // =================================
                              // DELIVERY ADDRESS
                              // =================================

                              const Align(
                                alignment:
                                Alignment
                                    .centerLeft,
                                child: Text(
                                  'DELIVERY ADDRESS',
                                  style: TextStyle(
                                    color: burgundy,
                                    fontSize: 10,
                                    fontWeight:
                                    FontWeight
                                        .w600,
                                    letterSpacing:
                                    1.5,
                                  ),
                                ),
                              ),

                              const SizedBox(
                                height: 8,
                              ),

                              TextFormField(
                                controller:
                                _addressController,
                                minLines: 2,
                                maxLines: 4,
                                textCapitalization:
                                TextCapitalization
                                    .sentences,
                                decoration:
                                _inputDecoration(
                                  icon: Icons
                                      .home_outlined,
                                ).copyWith(
                                  hintText:
                                  'House / Flat / Street / Area',
                                ),
                                validator: (value) {
                                  if (value == null ||
                                      value
                                          .trim()
                                          .isEmpty) {
                                    return 'Please enter your delivery address';
                                  }

                                  return null;
                                },
                              ),

                              const SizedBox(
                                height: 17,
                              ),

                              // =================================
                              // CITY + STATE
                              // =================================

                              Row(
                                children: [
                                  Expanded(
                                    child:
                                    TextFormField(
                                      controller:
                                      _cityController,
                                      textCapitalization:
                                      TextCapitalization
                                          .words,
                                      decoration:
                                      _inputDecoration(
                                        icon: Icons
                                            .location_city_outlined,
                                      ).copyWith(
                                        hintText:
                                        'City',
                                      ),
                                      validator:
                                          (value) =>
                                      value ==
                                          null ||
                                          value
                                              .trim()
                                              .isEmpty
                                          ? 'Enter city'
                                          : null,
                                    ),
                                  ),

                                  const SizedBox(
                                    width: 10,
                                  ),

                                  Expanded(
                                    child:
                                    TextFormField(
                                      controller:
                                      _stateController,
                                      textCapitalization:
                                      TextCapitalization
                                          .words,
                                      decoration:
                                      _inputDecoration(
                                        icon: Icons
                                            .map_outlined,
                                      ).copyWith(
                                        hintText:
                                        'State',
                                      ),
                                      validator:
                                          (value) =>
                                      value ==
                                          null ||
                                          value
                                              .trim()
                                              .isEmpty
                                          ? 'Enter state'
                                          : null,
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(
                                height: 17,
                              ),

                              // =================================
                              // PINCODE
                              // =================================

                              TextFormField(
                                controller:
                                _pincodeController,
                                keyboardType:
                                TextInputType.number,
                                maxLength: 6,
                                decoration:
                                _inputDecoration(
                                  icon: Icons
                                      .pin_drop_outlined,
                                ).copyWith(
                                  hintText:
                                  '6-digit pincode',
                                  counterText: '',
                                ),
                                validator: (value) {
                                  if (!RegExp(
                                    r'^\d{6}$',
                                  ).hasMatch(
                                      value?.trim() ??
                                          '')) {
                                    return 'Enter a valid 6-digit pincode';
                                  }

                                  return null;
                                },
                              ),

                              const SizedBox(
                                height: 25,
                              ),

                              // =================================
                              // PROFILE PHOTO
                              // =================================

                              Column(
                                children: [
                                  GestureDetector(
                                    onTap:
                                    _pickProfileImage,

                                    child: Stack(
                                      alignment:
                                      Alignment
                                          .bottomRight,

                                      children: [
                                        Container(
                                          width: 105,
                                          height: 105,

                                          decoration:
                                          BoxDecoration(
                                            shape: BoxShape
                                                .circle,

                                            color:
                                            softIvory,

                                            border:
                                            Border.all(
                                              color:
                                              champagneGold,
                                              width: 2,
                                            ),

                                            boxShadow: [
                                              BoxShadow(
                                                color:
                                                darkBurgundy
                                                    .withValues(
                                                  alpha:
                                                  0.12,
                                                ),
                                                blurRadius:
                                                14,
                                                offset:
                                                const Offset(
                                                  0,
                                                  6,
                                                ),
                                              ),
                                            ],
                                          ),

                                          child:
                                          ClipOval(
                                            child:
                                            _profileImage !=
                                                null
                                                ? FutureBuilder<
                                                List<
                                                    int>>(
                                              future:
                                              _profileImage!
                                                  .readAsBytes(),

                                              builder:
                                                  (context,
                                                  snapshot) {
                                                if (snapshot
                                                    .connectionState ==
                                                    ConnectionState
                                                        .waiting) {
                                                  return const Center(
                                                    child:
                                                    SizedBox(
                                                      width:
                                                      22,
                                                      height:
                                                      22,
                                                      child:
                                                      CircularProgressIndicator(
                                                        strokeWidth:
                                                        2,
                                                        color:
                                                        champagneGold,
                                                      ),
                                                    ),
                                                  );
                                                }

                                                if (snapshot
                                                    .hasData) {
                                                  return Image
                                                      .memory(
                                                    Uint8List.fromList(
                                                      snapshot
                                                          .data!,
                                                    ),
                                                    fit: BoxFit
                                                        .cover,
                                                    width:
                                                    105,
                                                    height:
                                                    105,
                                                  );
                                                }

                                                return const Icon(
                                                  Icons
                                                      .person_outline_rounded,
                                                  color:
                                                  burgundy,
                                                  size:
                                                  48,
                                                );
                                              },
                                            )
                                                : const Icon(
                                              Icons
                                                  .person_outline_rounded,
                                              color:
                                              burgundy,
                                              size:
                                              48,
                                            ),
                                          ),
                                        ),

                                        // CAMERA BUTTON
                                        Container(
                                          width: 34,
                                          height: 34,

                                          decoration:
                                          BoxDecoration(
                                            color:
                                            burgundy,
                                            shape: BoxShape
                                                .circle,
                                            border:
                                            Border.all(
                                              color:
                                              Colors.white,
                                              width: 2,
                                            ),
                                          ),

                                          child:
                                          const Icon(
                                            Icons
                                                .camera_alt_outlined,
                                            color:
                                            champagneGold,
                                            size: 17,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),

                                  const SizedBox(
                                    height: 10,
                                  ),

                                  const Text(
                                    'PROFILE PHOTO',
                                    style:
                                    TextStyle(
                                      color:
                                      burgundy,
                                      fontSize: 10,
                                      fontWeight:
                                      FontWeight
                                          .w700,
                                      letterSpacing:
                                      1.5,
                                    ),
                                  ),

                                  const SizedBox(
                                    height: 5,
                                  ),

                                  const Text(
                                    'Tap to choose a photo',
                                    style:
                                    TextStyle(
                                      color:
                                      mutedText,
                                      fontSize: 10,
                                    ),
                                  ),

                                  const SizedBox(
                                    height: 24,
                                  ),
                                ],
                              ),

                              // =================================
                              // CREATE ACCOUNT BUTTON
                              // =================================

                              SizedBox(
                                width:
                                double.infinity,
                                height: 52,

                                child:
                                ElevatedButton(
                                  onPressed:
                                  _isLoading
                                      ? null
                                      : _registerUser,

                                  style:
                                  ElevatedButton
                                      .styleFrom(
                                    backgroundColor:
                                    burgundy,

                                    disabledBackgroundColor:
                                    burgundy
                                        .withValues(
                                      alpha: 0.65,
                                    ),

                                    elevation: 4,

                                    shadowColor:
                                    darkBurgundy
                                        .withValues(
                                      alpha: 0.25,
                                    ),

                                    shape:
                                    RoundedRectangleBorder(
                                      borderRadius:
                                      BorderRadius
                                          .circular(
                                        14,
                                      ),
                                    ),
                                  ),

                                  child: _isLoading
                                      ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child:
                                    CircularProgressIndicator(
                                      strokeWidth:
                                      2,
                                      color:
                                      Colors.white,
                                    ),
                                  )
                                      : const Text(
                                    'CREATE ACCOUNT',

                                    style:
                                    TextStyle(
                                      color:
                                      Colors.white,
                                      fontSize:
                                      11,
                                      fontWeight:
                                      FontWeight
                                          .w600,
                                      letterSpacing:
                                      2,
                                    ),
                                  ),
                                ),
                              ),

                              const SizedBox(
                                height: 25,
                              ),

                              // =================================
                              // DIVIDER
                              // =================================

                              Row(
                                children: [

                                  Expanded(
                                    child:
                                    Container(
                                      height: 1,
                                      color:
                                      champagneGold
                                          .withValues(
                                        alpha: 0.25,
                                      ),
                                    ),
                                  ),

                                  const Padding(
                                    padding:
                                    EdgeInsets
                                        .symmetric(
                                      horizontal: 14,
                                    ),
                                    child: Text(
                                      'OR',

                                      style:
                                      TextStyle(
                                        color:
                                        mutedText,
                                        fontSize:
                                        9,
                                        letterSpacing:
                                        2,
                                      ),
                                    ),
                                  ),

                                  Expanded(
                                    child:
                                    Container(
                                      height: 1,
                                      color:
                                      champagneGold
                                          .withValues(
                                        alpha: 0.25,
                                      ),
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(
                                height: 20,
                              ),

                              // =================================
                              // LOGIN
                              // =================================

                              Row(
                                mainAxisAlignment:
                                MainAxisAlignment
                                    .center,
                                children: [

                                  const Text(
                                    'Already have an account? ',

                                    style:
                                    TextStyle(
                                      color:
                                      mutedText,
                                      fontSize:
                                      11,
                                    ),
                                  ),


                                  GestureDetector(
                                    onTap: () {
                                      Navigator
                                          .pushReplacement(
                                        context,
                                        MaterialPageRoute(
                                          builder:
                                              (context) =>
                                          const LoginScreen(),
                                        ),
                                      );
                                    },

                                    child:
                                    const Text(
                                      'Login',

                                      style:
                                      TextStyle(
                                        color:
                                        burgundy,
                                        fontSize:
                                        11,
                                        fontWeight:
                                        FontWeight
                                            .w700,
                                        decoration:
                                        TextDecoration
                                            .underline,
                                        decorationColor:
                                        burgundy,
                                      ),
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(
                                height: 10,
                              ),

                              // =================================
                              // BOTTOM TAGLINE
                              // =================================

                              const Text(
                                'LUXURY • ELEGANCE • TIMELESS',

                                style:
                                TextStyle(
                                  color:
                                  champagneGold,
                                  fontSize: 8,
                                  letterSpacing:
                                  2,
                                  fontWeight:
                                  FontWeight
                                      .w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}