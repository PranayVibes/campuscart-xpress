// lib/screens/auth/register_screen.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../providers/app_state.dart';
import '../../utils/app_theme.dart';
import '../../widgets/widgets.dart';
import '../buyer/home_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _form       = GlobalKey<FormState>();
  final _name       = TextEditingController();
  final _email      = TextEditingController();
  final _pass       = TextEditingController();
  final _phone      = TextEditingController();
  final _college    = TextEditingController();
  bool _hide = true, _loading = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose(); _email.dispose(); _pass.dispose();
    _phone.dispose(); _college.dispose();
    super.dispose();
  }

  void _register() async {
    if (!_form.currentState!.validate()) return;
    setState(() { _loading = true; _error = null; });

    try {
      final cred = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: _email.text.trim(), password: _pass.text);

      await cred.user?.updateDisplayName(_name.text.trim());

      final userData = {
        'name':          _name.text.trim(),
        'email':         _email.text.trim(),
        'phone':         _phone.text.trim(),
        'collegeName':   _college.text.trim(),
        'department':    '',
        'year':          '',
        'photoUrl':      '',
        'isBlocked':     false,
        'role':          'user',
        'totalOrders':   0,
        'totalListings': 0,
        'joinedAt':      DateTime.now().toIso8601String(),
      };

      await FirebaseFirestore.instance
          .collection('users').doc(cred.user!.uid).set(userData);

      AppState().setFirebaseUser(cred.user!.uid, userData);

      if (!mounted) return;
      Navigator.pushAndRemoveUntil(context,
          MaterialPageRoute(builder: (_) => const HomeScreen()), (_) => false);

    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      setState(() { _loading = false; _error = _authError(e.code); });
    } catch (e) {
      if (!mounted) return;
      setState(() { _loading = false; _error = 'Registration failed. Try again.'; });
    }
  }

  String _authError(String code) => switch (code) {
    'email-already-in-use' => 'An account with this email already exists.',
    'invalid-email'        => 'Please enter a valid email address.',
    'weak-password'        => 'Password is too weak. Use at least 6 characters.',
    _                      => 'Registration failed. Please try again.',
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SingleChildScrollView(
        child: Column(children: [
          // ── Header ───────────────────────────────────────────
          Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(24, MediaQuery.of(context).padding.top + 16, 24, 28),
            decoration: const BoxDecoration(
              gradient: AppColors.gradHeader,
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(36)),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              IconButton(
                icon: const Icon(Icons.arrow_back_ios, color: Colors.white, size: 20),
                onPressed: () => Navigator.pop(context),
                padding: EdgeInsets.zero,
              ),
              const SizedBox(height: 12),
              Text('Create Account', style: GoogleFonts.poppins(
                fontSize: 26, fontWeight: FontWeight.w800, color: Colors.white)),
              const SizedBox(height: 4),
              Text('Join your campus marketplace', style: GoogleFonts.poppins(
                fontSize: 13, color: Colors.white.withOpacity(0.8))),
            ]),
          ),

          // ── Form ─────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 28, 24, 32),
            child: Form(
              key: _form,
              child: Column(children: [
                // Error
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

                // Full Name
                TextFormField(
                  controller: _name,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Full Name',
                    prefixIcon: Icon(Icons.person_outline, color: AppColors.primary)),
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Name is required' : null,
                ),
                const SizedBox(height: 14),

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
                const SizedBox(height: 14),

                // College Name
                TextFormField(
                  controller: _college,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'College Name',
                    prefixIcon: Icon(Icons.school_outlined, color: AppColors.primary)),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'College name is required' : null,
                ),
                const SizedBox(height: 14),

                // Phone Number
                TextFormField(
                  controller: _phone,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'Phone Number',
                    prefixIcon: Icon(Icons.phone_outlined, color: AppColors.primary)),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return 'Phone is required';
                    if (v.trim().length < 10) return 'Enter a valid phone number';
                    return null;
                  },
                ),
                const SizedBox(height: 14),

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
                    if (v.length < 6) return 'Minimum 6 characters required';
                    return null;
                  },
                ),
                const SizedBox(height: 28),

                GradientButton(
                  label: 'Create Account',
                  icon: Icons.person_add,
                  onPressed: _register,
                  loading: _loading,
                ),
                const SizedBox(height: 20),

                Center(
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Text('Already have an account? ', style: AppText.body(14)),
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Text('Sign In',
                        style: AppText.semi(14, color: AppColors.primary)),
                    ),
                  ]),
                ),
              ]),
            ),
          ),
        ]),
      ),
    );
  }
}
