import 'dart:async';
import 'package:flutter/material.dart';

class CustomerSignupDetails {
  final String fullName;
  final String username;
  final String email;
  final String phone;
  final String address;
  final String password;

  const CustomerSignupDetails({
    required this.fullName,
    required this.username,
    required this.email,
    required this.phone,
    required this.address,
    required this.password,
  });

  Map<String, dynamic> toJson() {
    return {
      'full_name': fullName,
      'username': username,
      'email': email,
      'phone': phone,
      'address': address,
      'password': password,
    };
  }
}

class UserSignupPage extends StatefulWidget {
  final Future<void> Function(CustomerSignupDetails details) onSignUp;
  final VoidCallback onLogin;

  const UserSignupPage({
    super.key,
    required this.onSignUp,
    required this.onLogin,
  });

  @override
  State<UserSignupPage> createState() => _UserSignupPageState();
}

class _UserSignupPageState extends State<UserSignupPage> {
  static const primary = Color(0xFF145DA0);
  static const darkBlue = Color(0xFF102A43);
  static const background = Color(0xFFF3F7FC);

  final _formKey = GlobalKey<FormState>();

  final _fullNameController = TextEditingController();
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _hidePassword = true;
  bool _hideConfirmPassword = true;
  bool _isLoading = false;

  String? _errorMessage;

  @override
  void dispose() {
    _fullNameController.dispose();
    _usernameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();

    super.dispose();
  }

  Future<void> _signUp() async {
    if (_isLoading) return;

    if (!_formKey.currentState!.validate()) return;

    FocusScope.of(context).unfocus();

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final details = CustomerSignupDetails(
      fullName: _fullNameController.text.trim(),
      username: _usernameController.text.trim(),
      email: _emailController.text.trim(),
      phone: _phoneController.text.trim(),
      address: _addressController.text.trim(),
      password: _passwordController.text,
    );

    try {
      await widget.onSignUp(details);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Account created successfully'),
          backgroundColor: Color(0xFF237A48),
        ),
      );

      widget.onLogin();
    } catch (e) {
      if (!mounted) return;
    debugPrint('Signup error: ${e.runtimeType}');
      setState(() {
        _errorMessage =
            'Could not create your account. Check your details and try again.';
      });
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  InputDecoration _decoration({
    required String label,
    required String hint,
    required IconData icon,
    Widget? suffix,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: Icon(icon, color: primary),
      suffixIcon: suffix,
      filled: true,
      fillColor: const Color(0xFFF8FAFD),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 18,
        vertical: 20,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(
          color: Color(0xFFD9E3EE),
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(
          color: Color(0xFFD9E3EE),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(
          color: primary,
          width: 2,
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(
          color: Colors.red,
        ),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(
          color: Colors.red,
          width: 2,
        ),
      ),
    );
  }

  String? _requiredField(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'This field is required';
    }

    return null;
  }

  Widget _textField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    required String? Function(String?) validator,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextFormField(
      controller: controller,
      enabled: !_isLoading,
      keyboardType: keyboardType,
      textInputAction: TextInputAction.next,
      decoration: _decoration(
        label: label,
        hint: hint,
        icon: icon,
      ),
      validator: validator,
    );
  }

  Widget _passwordField({
    required TextEditingController controller,
    required String label,
    required bool hidden,
    required VoidCallback onToggle,
    required String? Function(String?) validator,
    bool isConfirm = false,
  }) {
    return TextFormField(
      controller: controller,
      enabled: !_isLoading,
      obscureText: hidden,
      textInputAction: isConfirm
          ? TextInputAction.done
          : TextInputAction.next,
      onFieldSubmitted: isConfirm ? (_) => _signUp() : null,
      decoration: _decoration(
        label: label,
        hint: isConfirm
            ? 'Enter your password again'
            : 'Enter your password',
        icon: Icons.lock_outline,
        suffix: IconButton(
          onPressed: onToggle,
          tooltip: hidden ? 'Show password' : 'Hide password',
          icon: Icon(
            hidden
                ? Icons.visibility_off_outlined
                : Icons.visibility_outlined,
          ),
        ),
      ),
      validator: validator,
    );
  }

  Widget _signupForm() {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Full name
          _textField(
            controller: _fullNameController,
            label: 'Full name',
            hint: 'Enter your full name',
            icon: Icons.person_outline,
            validator: (value) {
              if ((value?.trim().length ?? 0) > 100) {
                return 'Maximum 100 characters';
              }

              return _requiredField(value);
            },
          ),

          const SizedBox(height: 12),

          // Username
          _textField(
            controller: _usernameController,
            label: 'Username',
            hint: 'Choose your username',
            icon: Icons.account_circle_outlined,
            validator: _requiredField,
          ),

          const SizedBox(height: 12),

          // Email
          _textField(
            controller: _emailController,
            label: 'Email',
            hint: 'Enter your email',
            icon: Icons.email_outlined,
            keyboardType: TextInputType.emailAddress,
            validator: (value) {
              final email = value?.trim() ?? '';

              if (email.isEmpty) {
                return 'Enter your email';
              }

              if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                  .hasMatch(email)) {
                return 'Enter a valid email';
              }

              return null;
            },
          ),

          const SizedBox(height: 12),

          // Phone
          _textField(
            controller: _phoneController,
            label: 'Phone number',
            hint: '09xxxxxxxxx',
            icon: Icons.phone_outlined,
            keyboardType: TextInputType.phone,
            validator: (value) {
              if ((value?.trim().length ?? 0) > 12) {
                return 'Maximum 12 characters';
              }

              return null;
            },
          ),

          const SizedBox(height: 12),

          // Address
          _textField(
            controller: _addressController,
            label: 'Address',
            hint: 'Enter your address',
            icon: Icons.location_on_outlined,
            validator: (value) {
              if ((value?.trim().length ?? 0) > 255) {
                return 'Maximum 255 characters';
              }

              return null;
            },
          ),

          const SizedBox(height: 12),

          // Password
          _passwordField(
            controller: _passwordController,
            label: 'Password',
            hidden: _hidePassword,
            onToggle: () {
              setState(() {
                _hidePassword = !_hidePassword;
              });
            },
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Enter a password';
              }

              return null;
            },
          ),

          const SizedBox(height: 12),

          // Confirm password
          _passwordField(
            controller: _confirmPasswordController,
            label: 'Confirm password',
            hidden: _hideConfirmPassword,
            isConfirm: true,
            onToggle: () {
              setState(() {
                _hideConfirmPassword = !_hideConfirmPassword;
              });
            },
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Confirm your password';
              }

              if (value != _passwordController.text) {
                return 'Passwords do not match';
              }

              return null;
            },
          ),

          // Error message
          if (_errorMessage != null) ...[
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFFFEBEE),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                _errorMessage!,
                style: const TextStyle(
                  color: Color(0xFFB71C1C),
                ),
              ),
            ),
          ],

          const SizedBox(height: 26),

          // Create account button
          SizedBox(
            height: 56,
            child: ElevatedButton(
              onPressed: _isLoading ? null : _signUp,
              style: ElevatedButton.styleFrom(
                backgroundColor: primary,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: _isLoading
                  ? const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: Colors.white,
                      ),
                    )
                  : const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.person_add_alt_1_outlined),
                        SizedBox(width: 10),
                        Text(
                          'Create account',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
            ),
          ),

          const SizedBox(height: 22),

          // Login navigation
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              const Text(
                'Already have an account?',
                style: TextStyle(
                  color: Color(0xFF627D98),
                ),
              ),
              TextButton(
                onPressed: _isLoading ? null : widget.onLogin,
                child: const Text(
                  'Log in',
                  style: TextStyle(
                    color: primary,
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _formCard() {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14102A43),
            blurRadius: 28,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Header icon
          

          

          // Title
          const Text(
            'Create account',
            style: TextStyle(
              color: darkBlue,
              fontSize: 34,
              fontWeight: FontWeight.w800,
              letterSpacing: -1.2,
            ),
          ),

          const SizedBox(height: 8),

          const Text(
            'Enter your details to create your customer account.',
            style: TextStyle(
              color: Color(0xFF627D98),
              fontSize: 16,
              height: 1.5,
            ),
          ),

          const SizedBox(height: 25),

          _signupForm(),
        ],
      ),
    );
  }
@override
Widget build(BuildContext context) {
  return Scaffold(
    backgroundColor: background,
    body: SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final cardWidth = constraints.maxWidth > 480
                ? 480.0
                : constraints.maxWidth;

            return Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.center,
                child: SizedBox(
                  width: cardWidth,
                  child: _formCard(),
                ),
              ),
            );
          },
        ),
      ),
    ),
  );
}
}