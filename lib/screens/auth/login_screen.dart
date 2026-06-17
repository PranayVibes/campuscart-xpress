// lib/screens/auth/login_screen.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../providers/app_state.dart';
import '../../utils/app_theme.dart';
import '../../widgets/widgets.dart';
import '../buyer/home_screen.dart';
import '../admin/admin_shell.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _form  = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _pass  = TextEditingController();
  bool _hide = true, _loading = false;
  String? _error;

  static const _adminEmail = 'pranay@campuscart.admin';
  static const _adminPass  = 'Pranay@Admin2024';

  @override
  void dispose() { _email.dispose(); _pass.dispose(); super.dispose(); }

  void _login() async {
    if (!_form.currentState!.validate()) return;
    setState(() { _loading = true; _error = null; });

    // Admin shortcut — no Firebase Auth needed
    if (_email.text.trim().toLowerCase() == _adminEmail &&
        _pass.text == _adminPass) {
      AppState().setAdminUser();
      if (!mounted) return;
      Navigator.pushAndRemoveUntil(context,
          MaterialPageRoute(builder: (_) => const AdminShell()), (_) => false);
      return;
    }

    try {
      final cred = await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: _email.text.trim(), password: _pass.text);

      if (!mounted) return;

      AppState().setFirebaseUser(cred.user!.uid, {
        'name': cred.user!.displayName ?? _email.text.split('@').first,
        'email': cred.user!.email ?? _email.text.trim(),
        'phone': '', 'collegeName': '', 'department': '', 'year': '',
        'photoUrl': '', 'isBlocked': false, 'totalOrders': 0, 'totalListings': 0,
      });

      Navigator.pushAndRemoveUntil(context,
          MaterialPageRoute(builder: (_) => const HomeScreen()), (_) => false);

      FirebaseFirestore.instance.collection('users').doc(cred.user!.uid)
          .get().then((doc) {
        if (doc.exists) AppState().setFirebaseUser(cred.user!.uid, doc.data()!);
      });

    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      setState(() { _loading = false; _error = _authError(e.code); });
    } catch (e) {
      if (!mounted) return;
      setState(() { _loading = false; _error = 'An error occurred. Try again.'; });
    }
  }

  String _authError(String code) => switch (code) {
    'user-not-found'     => 'No account found with this email.',
    'wrong-password'     => 'Incorrect password. Please try again.',
    'invalid-credential' => 'Invalid email or password.',
    'invalid-email'      => 'Please enter a valid email address.',
    'user-disabled'      => 'This account has been disabled.',
    'too-many-requests'  => 'Too many attempts. Please try later.',
    _                    => 'Login failed. Please try again.',
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SingleChildScrollView(
        child: Column(children: [
          // ── Header ──────────────────────────────────────────
          Container(
            height: 300,
            width: double.infinity,
            decoration: const BoxDecoration(
              gradient: AppColors.gradHeader,
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(40)),
            ),
            child: SafeArea(
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                // App icon
                Container(
                  width: 84, height: 84,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.18),
                    borderRadius: BorderRadius.circular(26),
                  ),
                  child: const Center(
                    child: Text('🛒', style: TextStyle(fontSize: 42))),
                ),
                const SizedBox(height: 18),
                Text('CampusCart', style: GoogleFonts.poppins(
                  fontSize: 28, fontWeight: FontWeight.w800, color: Colors.white,
                  letterSpacing: 0.5)),
                const SizedBox(height: 6),
                Text('Your campus marketplace', style: GoogleFonts.poppins(
                  fontSize: 13, color: Colors.white.withOpacity(0.8))),
              ]),
            ),
          ),

          // ── Form ─────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
            child: Form(
              key: _form,
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Welcome back 👋', style: AppText.heading(22)),
                const SizedBox(height: 4),
                Text('Sign in to continue', style: AppText.body(14)),
                const SizedBox(height: 24),

                // Error message
                if (_error != null)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: AppColors.error.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.error.withOpacity(0.25)),
                    ),
                    child: Row(children: [
                      const Icon(Icons.error_outline, color: AppColors.error, size: 18),
                      const SizedBox(width: 8),
                      Expanded(child: Text(_error!,
                        style: AppText.body(13, color: AppColors.error))),
                    ]),
                  ),

                // Email
                TextFormField(
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'Email Address',
                    prefixIcon: Icon(Icons.email_outlined, color: AppColors.primary)),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return 'Email is required';
                    if (!v.contains('@')) return 'Enter a valid email';
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // Password
                TextFormField(
                  controller: _pass,
                  obscureText: _hide,
                  decoration: InputDecoration(
                    labelText: 'Password',
                    prefixIcon: const Icon(Icons.lock_outlined, color: AppColors.primary),
                    suffixIcon: IconButton(
                      icon: Icon(_hide ? Icons.visibility_off : Icons.visibility,
                        color: AppColors.textSub),
                      onPressed: () => setState(() => _hide = !_hide),
                    ),
                  ),
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'Password is required';
                    if (v.length < 6) return 'Password must be at least 6 characters';
                    return null;
                  },
                ),
                const SizedBox(height: 28),

                // Login Button
                GradientButton(
                  label: 'Sign In',
                  icon: Icons.login,
                  onPressed: _login,
                  loading: _loading,
                ),
                const SizedBox(height: 24),

                // Register link
                Center(
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Text("Don't have an account? ", style: AppText.body(14)),
                    GestureDetector(
                      onTap: () => Navigator.push(context,
                          MaterialPageRoute(builder: (_) => const RegisterScreen())),
                      child: Text('Create Account',
                        style: AppText.semi(14, color: AppColors.primary)),
                    ),
                  ]),
                ),
                const SizedBox(height: 32),
              ]),
            ),
          ),
        ]),
      ),
    );
  }
}
