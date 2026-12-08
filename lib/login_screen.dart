import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'signup_screen.dart';
import 'home_screen(1).dart';
import 'admin_dashboard_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({
    super.key,
  });

  @override
  State<LoginScreen> createState() =>
      _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  // =====================================================
  // PREMIUM JEWELLERY COLORS
  // =====================================================

  static const Color ivory =
  Color(0xFFF8F4EE);

  static const Color softIvory =
  Color(0xFFF1EAE1);

  static const Color burgundy =
  Color(0xFF5A1725);

  static const Color darkBurgundy =
  Color(0xFF3E0D18);

  static const Color champagneGold =
  Color(0xFFC6A15B);

  static const Color lightGold =
  Color(0xFFD8BC82);

  static const Color mutedText =
  Color(0xFF80766D);

  // =====================================================
  // CONTROLLERS
  // =====================================================

  final TextEditingController _emailController =
  TextEditingController();

  final TextEditingController _passwordController =
  TextEditingController();

  final GlobalKey<FormState> _formKey =
  GlobalKey<FormState>();

  bool _obscurePassword = true;

  bool _isLoading = false;

  // =====================================================
  // LOGIN USER
  // =====================================================

  Future<void> _loginUser() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final String email =
      _emailController.text.trim();

      final String password =
          _passwordController.text;

      // =================================================
      // FIREBASE AUTHENTICATION
      // =================================================

      final UserCredential userCredential =
      await FirebaseAuth.instance
          .signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      final User? firebaseUser =
          userCredential.user;

      if (firebaseUser == null) {
        throw Exception(
          'Firebase user was not found.',
        );
      }

      // =================================================
      // FIRESTORE USER DOCUMENT
      // =================================================

      final DocumentSnapshot<Map<String, dynamic>>
      userDocument =
      await FirebaseFirestore.instance
          .collection('users')
          .doc(firebaseUser.uid)
          .get();

      String role = 'customer';

      String userName =
          firebaseUser.displayName ??
              'Guest';

      if (userDocument.exists &&
          userDocument.data() != null) {
        final data =
        userDocument.data()!;

        // Read role
        final savedRole =
        data['role'];

        if (savedRole is String &&
            savedRole.trim().isNotEmpty) {
          role = savedRole
              .trim()
              .toLowerCase();
        }

        // Read name
        final savedName =
        data['name'];

        if (savedName is String &&
            savedName.trim().isNotEmpty) {
          userName =
              savedName.trim();
        }
      }

      // =================================================
      // DEBUG INFORMATION
      // =================================================

      debugPrint(
        'LOGIN UID: ${firebaseUser.uid}',
      );

      debugPrint(
        'LOGIN EMAIL: ${firebaseUser.email}',
      );

      debugPrint(
        'LOGIN ROLE: $role',
      );

      debugPrint(
        'LOGIN NAME: $userName',
      );

      if (!mounted) {
        return;
      }

      setState(() {
        _isLoading = false;
      });

      // =================================================
      // LOGIN SUCCESS MESSAGE
      // =================================================

      ScaffoldMessenger.of(context)
          .showSnackBar(
        SnackBar(
          content: Text(
            role == 'admin'
                ? 'Admin Login Successful ✓'
                : 'Login Successful ✓',
            style: const TextStyle(
              color: Colors.white,
              fontWeight:
              FontWeight.w600,
            ),
          ),

          backgroundColor:
          burgundy,

          behavior:
          SnackBarBehavior.floating,

          shape:
          RoundedRectangleBorder(
            borderRadius:
            BorderRadius.circular(
              12,
            ),
          ),
        ),
      );

      await Future.delayed(
        const Duration(
          milliseconds: 500,
        ),
      );

      if (!mounted) {
        return;
      }

      // =================================================
      // ROLE BASED NAVIGATION
      // =================================================

      if (role == 'admin') {
        Navigator.pushReplacement(
          context,

          MaterialPageRoute(
            builder: (context) =>
                AdminDashboardScreen(
                  userName: userName,
                ),
          ),
        );
      } else {
        Navigator.pushReplacement(
          context,

          MaterialPageRoute(
            builder: (context) =>
                HomeScreen(
                  userName: userName,
                ),
          ),
        );
      }
    }

    // ===================================================
    // FIREBASE AUTH ERRORS
    // ===================================================

    on FirebaseAuthException catch (e) {
      if (!mounted) {
        return;
      }

      setState(() {
        _isLoading = false;
      });

      String message =
          'Login failed. Please try again.';

      switch (e.code) {
        case 'invalid-email':
          message =
          'Please enter a valid email address.';
          break;

        case 'user-not-found':
          message =
          'No account found with this email.';
          break;

        case 'wrong-password':
        case 'invalid-credential':
          message =
          'Incorrect email or password.';
          break;

        case 'user-disabled':
          message =
          'This account has been disabled.';
          break;

        case 'too-many-requests':
          message =
          'Too many attempts. Please try again later.';
          break;

        case 'network-request-failed':
          message =
          'Network error. Check your internet connection.';
          break;

        case 'operation-not-allowed':
          message =
          'Email/password login is not enabled.';
          break;

        default:
          message =
              e.message ??
                  'Login failed. Please try again.';
      }

      ScaffoldMessenger.of(context)
          .showSnackBar(
        SnackBar(
          content: Text(
            message,
            style: const TextStyle(
              color: Colors.white,
              fontWeight:
              FontWeight.w500,
            ),
          ),

          backgroundColor:
          darkBurgundy,

          behavior:
          SnackBarBehavior.floating,

          shape:
          RoundedRectangleBorder(
            borderRadius:
            BorderRadius.circular(
              12,
            ),
          ),
        ),
      );
    }

    // ===================================================
    // OTHER ERRORS
    // ===================================================

    catch (e) {
      if (!mounted) {
        return;
      }

      setState(() {
        _isLoading = false;
      });

      debugPrint(
        'LOGIN ERROR: $e',
      );

      ScaffoldMessenger.of(context)
          .showSnackBar(
        SnackBar(
          content: const Text(
            'Something went wrong. Please try again.',
            style: TextStyle(
              color: Colors.white,
              fontWeight:
              FontWeight.w500,
            ),
          ),

          backgroundColor:
          darkBurgundy,

          behavior:
          SnackBarBehavior.floating,

          shape:
          RoundedRectangleBorder(
            borderRadius:
            BorderRadius.circular(
              12,
            ),
          ),
        ),
      );
    }
  }

  // =====================================================
  // FORGOT PASSWORD
  // =====================================================

  Future<void> _forgotPassword() async {
    final emailController = TextEditingController(
      text: _emailController.text.trim(),
    );
    final oldPasswordController = TextEditingController();
    final newPasswordController = TextEditingController();
    final confirmPasswordController = TextEditingController();

    final formKey = GlobalKey<FormState>();
    bool obscureOldPassword = true;
    bool obscureNewPassword = true;
    bool obscureConfirmPassword = true;
    bool isUpdating = false;

    try {
      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) {
          return StatefulBuilder(
            builder: (context, setDialogState) {
              Future<void> updatePassword() async {
                if (isUpdating) return;
                if (!(formKey.currentState?.validate() ?? false)) return;

                final email = emailController.text.trim();
                final oldPassword = oldPasswordController.text;
                final newPassword = newPasswordController.text;
                final confirmPassword = confirmPasswordController.text;

                if (newPassword != confirmPassword) {
                  ScaffoldMessenger.of(this.context).showSnackBar(
                    const SnackBar(
                      content: Text('New passwords do not match.'),
                      backgroundColor: darkBurgundy,
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                  return;
                }

                setDialogState(() => isUpdating = true);

                try {
                  final auth = FirebaseAuth.instance;
                  final currentUser = auth.currentUser;
                  User? user;

                  // Verify the old password with Firebase Authentication.
                  // Reauthenticate the matching signed-in user, or sign in with
                  // the supplied credentials if no matching user is active.
                  if (currentUser != null &&
                      currentUser.email?.toLowerCase() == email.toLowerCase()) {
                    final oldCredential = EmailAuthProvider.credential(
                      email: email,
                      password: oldPassword,
                    );
                    await currentUser.reauthenticateWithCredential(oldCredential);
                    user = currentUser;
                  } else {
                    final credential = await auth.signInWithEmailAndPassword(
                      email: email,
                      password: oldPassword,
                    );
                    user = credential.user;
                  }

                  if (user == null || user.email?.toLowerCase() != email.toLowerCase()) {
                    throw FirebaseAuthException(
                      code: 'user-mismatch',
                      message: 'Could not verify this account.',
                    );
                  }

                  await user.updatePassword(newPassword);

                  if (!dialogContext.mounted) return;
                  Navigator.pop(dialogContext);

                  if (this.mounted) {
                    ScaffoldMessenger.of(this.context).showSnackBar(
                      const SnackBar(
                        content: Text('Password updated successfully ✓'),
                        backgroundColor: burgundy,
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  }
                } on FirebaseAuthException catch (e) {
                  setDialogState(() => isUpdating = false);
                  String message;
                  switch (e.code) {
                    case 'weak-password':
                      message = 'Choose a stronger password.';
                      break;
                    case 'wrong-password':
                    case 'invalid-credential':
                    case 'user-not-found':
                      message = 'Email or old password is incorrect.';
                      break;
                    case 'user-mismatch':
                      message = 'Could not verify this account.';
                      break;
                    case 'requires-recent-login':
                      message =
                          'For security, sign in again before changing your password.';
                      break;
                    case 'network-request-failed':
                      message = 'Network error. Check your internet connection.';
                      break;
                    default:
                      message = e.message ?? 'Could not update password.';
                  }

                  if (this.mounted) {
                    ScaffoldMessenger.of(this.context).showSnackBar(
                      SnackBar(
                        content: Text(message),
                        backgroundColor: darkBurgundy,
                        behavior: SnackBarBehavior.floating,
                        duration: const Duration(seconds: 4),
                      ),
                    );
                  }
                } catch (e) {
                  setDialogState(() => isUpdating = false);
                  if (this.mounted) {
                    ScaffoldMessenger.of(this.context).showSnackBar(
                      const SnackBar(
                        content: Text('Something went wrong. Please try again.'),
                        backgroundColor: darkBurgundy,
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  }
                }
              }

              InputDecoration dialogInputDecoration({
                required String hint,
                required IconData icon,
                Widget? suffix,
              }) {
                return InputDecoration(
                  hintText: hint,
                  hintStyle: const TextStyle(
                    color: mutedText,
                    fontSize: 12,
                  ),
                  prefixIcon: Icon(icon, color: champagneGold, size: 20),
                  suffixIcon: suffix,
                  filled: true,
                  fillColor: softIvory,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 15,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(
                      color: champagneGold.withValues(alpha: 0.25),
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(
                      color: champagneGold.withValues(alpha: 0.25),
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(
                      color: champagneGold,
                      width: 1.4,
                    ),
                  ),
                );
              }

              return AlertDialog(
                backgroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(22),
                ),
                title: const Text(
                  'Forgot Password?',
                  style: TextStyle(
                    color: burgundy,
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.5,
                  ),
                ),
                content: SingleChildScrollView(
                  child: SizedBox(
                    width: 360,
                    child: Form(
                      key: formKey,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Verify your account with your old password, then set a new one.',
                            style: TextStyle(
                              color: mutedText,
                              fontSize: 12,
                              height: 1.5,
                            ),
                          ),
                          const SizedBox(height: 18),
                          TextFormField(
                            controller: emailController,
                            keyboardType: TextInputType.emailAddress,
                            decoration: dialogInputDecoration(
                              hint: 'Registered email',
                              icon: Icons.email_outlined,
                            ),
                            validator: (value) {
                              final email = value?.trim() ?? '';
                              if (email.isEmpty) return 'Please enter your email';
                              if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                                  .hasMatch(email)) {
                                return 'Enter a valid email address';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: oldPasswordController,
                            obscureText: obscureOldPassword,
                            decoration: dialogInputDecoration(
                              hint: 'Old password',
                              icon: Icons.lock_outline,
                              suffix: IconButton(
                                onPressed: () => setDialogState(
                                  () => obscureOldPassword = !obscureOldPassword,
                                ),
                                icon: Icon(
                                  obscureOldPassword
                                      ? Icons.visibility_off_outlined
                                      : Icons.visibility_outlined,
                                  color: champagneGold,
                                ),
                              ),
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Please enter your old password';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: newPasswordController,
                            obscureText: obscureNewPassword,
                            decoration: dialogInputDecoration(
                              hint: 'New password (min. 6 characters)',
                              icon: Icons.lock_outline,
                              suffix: IconButton(
                                onPressed: () => setDialogState(
                                  () => obscureNewPassword = !obscureNewPassword,
                                ),
                                icon: Icon(
                                  obscureNewPassword
                                      ? Icons.visibility_off_outlined
                                      : Icons.visibility_outlined,
                                  color: champagneGold,
                                ),
                              ),
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Please enter a new password';
                              }
                              if (value.length < 6) {
                                return 'Password must be at least 6 characters';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: confirmPasswordController,
                            obscureText: obscureConfirmPassword,
                            decoration: dialogInputDecoration(
                              hint: 'Confirm new password',
                              icon: Icons.lock_reset_outlined,
                              suffix: IconButton(
                                onPressed: () => setDialogState(
                                  () => obscureConfirmPassword =
                                      !obscureConfirmPassword,
                                ),
                                icon: Icon(
                                  obscureConfirmPassword
                                      ? Icons.visibility_off_outlined
                                      : Icons.visibility_outlined,
                                  color: champagneGold,
                                ),
                              ),
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Please confirm your password';
                              }
                              if (value != newPasswordController.text) {
                                return 'Passwords do not match';
                              }
                              return null;
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: isUpdating
                        ? null
                        : () => Navigator.pop(dialogContext),
                    child: const Text(
                      'CANCEL',
                      style: TextStyle(
                        color: mutedText,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1,
                      ),
                    ),
                  ),
                  ElevatedButton(
                    onPressed: isUpdating ? null : updatePassword,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: burgundy,
                      disabledBackgroundColor:
                          burgundy.withValues(alpha: 0.65),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: isUpdating
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text(
                            'UPDATE PASSWORD',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.6,
                            ),
                          ),
                  ),
                ],
              );
            },
          );
        },
      );
    } finally {
      emailController.dispose();
      oldPasswordController.dispose();
      newPasswordController.dispose();
      confirmPasswordController.dispose();
    }
  }

  // =====================================================
  // INPUT DECORATION
  // =====================================================

  InputDecoration _inputDecoration({
    required IconData icon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      prefixIcon:
      Icon(
        icon,

        color:
        champagneGold,

        size:
        20,
      ),

      suffixIcon:
      suffixIcon,

      hintStyle:
      const TextStyle(
        color:
        mutedText,

        fontSize:
        12,
      ),

      filled:
      true,

      fillColor:
      softIvory,

      contentPadding:
      const EdgeInsets.symmetric(
        horizontal:
        18,

        vertical:
        17,
      ),

      border:
      OutlineInputBorder(
        borderRadius:
        BorderRadius.circular(
          14,
        ),

        borderSide:
        BorderSide(
          color:
          champagneGold
              .withValues(
            alpha:
            0.25,
          ),
        ),
      ),

      enabledBorder:
      OutlineInputBorder(
        borderRadius:
        BorderRadius.circular(
          14,
        ),

        borderSide:
        BorderSide(
          color:
          champagneGold
              .withValues(
            alpha:
            0.25,
          ),
        ),
      ),

      focusedBorder:
      OutlineInputBorder(
        borderRadius:
        BorderRadius.circular(
          14,
        ),

        borderSide:
        const BorderSide(
          color:
          champagneGold,

          width:
          1.4,
        ),
      ),

      errorBorder:
      OutlineInputBorder(
        borderRadius:
        BorderRadius.circular(
          14,
        ),

        borderSide:
        const BorderSide(
          color:
          Colors.redAccent,
        ),
      ),

      focusedErrorBorder:
      OutlineInputBorder(
        borderRadius:
        BorderRadius.circular(
          14,
        ),

        borderSide:
        const BorderSide(
          color:
          Colors.redAccent,

          width:
          1.2,
        ),
      ),
    );
  }

  // =====================================================
  // DISPOSE
  // =====================================================

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();

    super.dispose();
  }

  // =====================================================
  // BUILD
  // =====================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:
      ivory,

      body:
      SafeArea(
        child:
        Stack(
          children: [

            // =================================================
            // TOP DECORATIVE LINE
            // =================================================

            Positioned(
              top:
              28,

              left:
              35,

              right:
              35,

              child:
              Container(
                height:
                1,

                color:
                champagneGold
                    .withValues(
                  alpha:
                  0.45,
                ),
              ),
            ),

            // =================================================
            // BOTTOM DECORATIVE LINE
            // =================================================

            Positioned(
              bottom:
              28,

              left:
              35,

              right:
              35,

              child:
              Container(
                height:
                1,

                color:
                champagneGold
                    .withValues(
                  alpha:
                  0.45,
                ),
              ),
            ),

            // =================================================
            // MAIN CONTENT
            // =================================================

            Center(
              child:
              SingleChildScrollView(
                physics:
                const BouncingScrollPhysics(),

                padding:
                const EdgeInsets.symmetric(
                  horizontal:
                  10,

                  vertical:
                  55,
                ),

                child:
                ConstrainedBox(
                  constraints:
                  const BoxConstraints(
                    maxWidth:
                    550,
                  ),

                  child:
                  Stack(
                    clipBehavior:
                    Clip.none,

                    alignment:
                    Alignment.center,

                    children: [

                      // =========================================
                      // DARK BACK CARD
                      // =========================================

                      Positioned(
                        left:
                        -9,

                        right:
                        -9,

                        top:
                        -9,

                        bottom:
                        -9,

                        child:
                        IgnorePointer(
                          child:
                          Container(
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
                                    alpha:
                                    0.18,
                                  ),

                                  blurRadius:
                                  22,

                                  spreadRadius:
                                  1,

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

                      // =========================================
                      // WHITE MAIN CARD
                      // =========================================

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
                          color:
                          Colors.white,

                          borderRadius:
                          BorderRadius
                              .circular(
                            29,
                          ),

                          border:
                          Border.all(
                            color:
                            champagneGold
                                .withValues(
                              alpha:
                              0.45,
                            ),

                            width:
                            1,
                          ),

                          boxShadow: [
                            BoxShadow(
                              color:
                              darkBurgundy
                                  .withValues(
                                alpha:
                                0.10,
                              ),

                              blurRadius:
                              30,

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
                                alpha:
                                0.08,
                              ),

                              blurRadius:
                              20,

                              spreadRadius:
                              1,
                            ),
                          ],
                        ),

                        child:
                        Form(
                          key:
                          _formKey,

                          child:
                          Column(
                            children: [

                              // =================================
                              // ESTABLISHED
                              // =================================

                              const Text(
                                'EST. 2024',

                                style:
                                TextStyle(
                                  color:
                                  champagneGold,

                                  fontSize:
                                  10,

                                  fontWeight:
                                  FontWeight.w600,

                                  letterSpacing:
                                  4,
                                ),
                              ),

                              const SizedBox(
                                height:
                                18,
                              ),

                              // =================================
                              // LOGO
                              // =================================

                              Image.asset(
                                'assets/jewells_logo.png',

                                width:
                                155,

                                height:
                                115,

                                fit:
                                BoxFit.contain,
                              ),

                              const SizedBox(
                                height:
                                4,
                              ),

                              // =================================
                              // BRAND
                              // =================================

                              const Text(
                                'GUL JEWELS',

                                style:
                                TextStyle(
                                  color:
                                  burgundy,

                                  fontSize:
                                  23,

                                  fontWeight:
                                  FontWeight.w600,

                                  letterSpacing:
                                  5,
                                ),
                              ),

                              const SizedBox(
                                height:
                                14,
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
                                    width:
                                    48,

                                    height:
                                    1,

                                    color:
                                    champagneGold,
                                  ),

                                  const Padding(
                                    padding:
                                    EdgeInsets
                                        .symmetric(
                                      horizontal:
                                      10,
                                    ),

                                    child:
                                    Icon(
                                      Icons
                                          .diamond_outlined,

                                      color:
                                      champagneGold,

                                      size:
                                      13,
                                    ),
                                  ),

                                  Container(
                                    width:
                                    48,

                                    height:
                                    1,

                                    color:
                                    champagneGold,
                                  ),
                                ],
                              ),

                              const SizedBox(
                                height:
                                25,
                              ),

                              // =================================
                              // WELCOME
                              // =================================

                              const Text(
                                'WELCOME',

                                style:
                                TextStyle(
                                  color:
                                  burgundy,

                                  fontSize:
                                  20,

                                  fontWeight:
                                  FontWeight.w600,

                                  letterSpacing:
                                  3,
                                ),
                              ),

                              const SizedBox(
                                height:
                                7,
                              ),

                              const Text(
                                'Sign in to continue to GUL Jewels',

                                textAlign:
                                TextAlign.center,

                                style:
                                TextStyle(
                                  color:
                                  mutedText,

                                  fontSize:
                                  12,

                                  letterSpacing:
                                  0.5,
                                ),
                              ),

                              const SizedBox(
                                height:
                                28,
                              ),

                              // =================================
                              // EMAIL LABEL
                              // =================================

                              const Align(
                                alignment:
                                Alignment
                                    .centerLeft,

                                child:
                                Text(
                                  'EMAIL ADDRESS',

                                  style:
                                  TextStyle(
                                    color:
                                    burgundy,

                                    fontSize:
                                    10,

                                    fontWeight:
                                    FontWeight
                                        .w600,

                                    letterSpacing:
                                    1.5,
                                  ),
                                ),
                              ),

                              const SizedBox(
                                height:
                                8,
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

                                textInputAction:
                                TextInputAction
                                    .next,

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
                                      .contains(
                                    '@',
                                  )) {
                                    return 'Please enter a valid email';
                                  }

                                  return null;
                                },
                              ),

                              const SizedBox(
                                height:
                                20,
                              ),

                              // =================================
                              // PASSWORD LABEL
                              // =================================

                              const Align(
                                alignment:
                                Alignment
                                    .centerLeft,

                                child:
                                Text(
                                  'PASSWORD',

                                  style:
                                  TextStyle(
                                    color:
                                    burgundy,

                                    fontSize:
                                    10,

                                    fontWeight:
                                    FontWeight
                                        .w600,

                                    letterSpacing:
                                    1.5,
                                  ),
                                ),
                              ),

                              const SizedBox(
                                height:
                                8,
                              ),

                              // =================================
                              // PASSWORD FIELD
                              // =================================

                              TextFormField(
                                controller:
                                _passwordController,

                                obscureText:
                                _obscurePassword,

                                textInputAction:
                                TextInputAction
                                    .done,

                                onFieldSubmitted:
                                    (_) {
                                  if (!_isLoading) {
                                    _loginUser();
                                  }
                                },

                                decoration:
                                _inputDecoration(
                                  icon:
                                  Icons
                                      .lock_outline,

                                  suffixIcon:
                                  IconButton(
                                    icon:
                                    Icon(
                                      _obscurePassword
                                          ? Icons
                                          .visibility_off_outlined
                                          : Icons
                                          .visibility_outlined,

                                      color:
                                      champagneGold,
                                    ),

                                    onPressed:
                                        () {
                                      setState(
                                            () {
                                          _obscurePassword =
                                          !_obscurePassword;
                                        },
                                      );
                                    },
                                  ),
                                ).copyWith(
                                  hintText:
                                  'Enter your password',
                                ),

                                validator:
                                    (value) {
                                  if (value ==
                                      null ||
                                      value
                                          .isEmpty) {
                                    return 'Please enter your password';
                                  }

                                  return null;
                                },
                              ),

                              const SizedBox(
                                height:
                                8,
                              ),

                              // =================================
                              // FORGOT PASSWORD
                              // =================================

                              Align(
                                alignment:
                                Alignment
                                    .centerRight,

                                child:
                                TextButton(
                                  onPressed:
                                  _isLoading
                                      ? null
                                      : _forgotPassword,

                                  style:
                                  TextButton
                                      .styleFrom(
                                    padding:
                                    const EdgeInsets
                                        .symmetric(
                                      horizontal:
                                      4,

                                      vertical:
                                      6,
                                    ),
                                  ),

                                  child:
                                  const Text(
                                    'Forgot Password?',

                                    style:
                                    TextStyle(
                                      color:
                                      burgundy,

                                      fontSize:
                                      11,

                                      fontWeight:
                                      FontWeight
                                          .w600,
                                    ),
                                  ),
                                ),
                              ),

                              const SizedBox(
                                height:
                                8,
                              ),

                              // =================================
                              // LOGIN BUTTON
                              // =================================

                              SizedBox(
                                width:
                                double.infinity,

                                height:
                                52,

                                child:
                                ElevatedButton(
                                  onPressed:
                                  _isLoading
                                      ? null
                                      : _loginUser,

                                  style:
                                  ElevatedButton
                                      .styleFrom(
                                    backgroundColor:
                                    burgundy,

                                    disabledBackgroundColor:
                                    burgundy
                                        .withValues(
                                      alpha:
                                      0.65,
                                    ),

                                    elevation:
                                    4,

                                    shadowColor:
                                    darkBurgundy
                                        .withValues(
                                      alpha:
                                      0.25,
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

                                  child:
                                  _isLoading
                                      ? const SizedBox(
                                    width:
                                    20,

                                    height:
                                    20,

                                    child:
                                    CircularProgressIndicator(
                                      strokeWidth:
                                      2,

                                      color:
                                      Colors.white,
                                    ),
                                  )
                                      : const Text(
                                    'LOGIN',

                                    style:
                                    TextStyle(
                                      color:
                                      Colors.white,

                                      fontSize:
                                      12,

                                      fontWeight:
                                      FontWeight
                                          .w600,

                                      letterSpacing:
                                      3,
                                    ),
                                  ),
                                ),
                              ),

                              const SizedBox(
                                height:
                                25,
                              ),

                              // =================================
                              // OR DIVIDER
                              // =================================

                              Row(
                                children: [
                                  Expanded(
                                    child:
                                    Container(
                                      height:
                                      1,

                                      color:
                                      champagneGold
                                          .withValues(
                                        alpha:
                                        0.25,
                                      ),
                                    ),
                                  ),

                                  const Padding(
                                    padding:
                                    EdgeInsets
                                        .symmetric(
                                      horizontal:
                                      14,
                                    ),

                                    child:
                                    Text(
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
                                      height:
                                      1,

                                      color:
                                      champagneGold
                                          .withValues(
                                        alpha:
                                        0.25,
                                      ),
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(
                                height:
                                22,
                              ),

                              // =================================
                              // SIGN UP
                              // =================================

                              Row(
                                mainAxisAlignment:
                                MainAxisAlignment
                                    .center,

                                children: [
                                  const Text(
                                    "Don't have an account? ",

                                    style:
                                    TextStyle(
                                      color:
                                      mutedText,

                                      fontSize:
                                      11,
                                    ),
                                  ),

                                  GestureDetector(
                                    onTap:
                                    _isLoading
                                        ? null
                                        : () {
                                      Navigator
                                          .push(
                                        context,

                                        MaterialPageRoute(
                                          builder:
                                              (context) =>
                                          const SignupScreen(),
                                        ),
                                      );
                                    },

                                    child:
                                    const Text(
                                      'Sign Up',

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
                                height:
                                10,
                              ),

                              // =================================
                              // TAGLINE
                              // =================================

                              const Text(
                                'LUXURY • ELEGANCE • TIMELESS',

                                style:
                                TextStyle(
                                  color:
                                  champagneGold,

                                  fontSize:
                                  8,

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