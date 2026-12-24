
import 'package:bizsoft_frontend_framework/app/bs_route_names.dart';
import 'package:bizsoft_frontend_framework/modules/Authentication/signup_page.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class UserLoginPage extends StatefulWidget {
  final Future<void> Function(String username, String password) onLogin;
  final Future<void> Function(CustomerSignupDetails details) onRegister;

  const UserLoginPage({
    super.key,
    required this.onLogin,
    required this.onRegister,
  });

  @override
  State<UserLoginPage> createState() => _UserLoginPageState();
}

class _UserLoginPageState extends State<UserLoginPage> {
  static const primary = Color(0xFF145DA0);
  static const darkBlue = Color(0xFF102A43);
  static const background = Color(0xFFF3F7FC);

  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _hidePassword = true;
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // Login function
  Future<void> _login() async {
    if (_isLoading || !_formKey.currentState!.validate()) {
      return;
    }

    FocusScope.of(context).unfocus();

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      await widget.onLogin(
        _emailController.text.trim(),
        _passwordController.text,
      );

      if (!mounted) return;

      context.goNamed(BsRouteNames.home);
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _errorMessage = _getErrorMessage(e);
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // Extract readable error message
  String _getErrorMessage(Object error) {
    final message = error.toString();

    if (message.contains('Invalid username or password')) {
      return 'Incorrect username or password.';
    }

    if (message.contains('inactive')) {
      return 'Your account is inactive. Please contact support.';
    }

    if (message.contains('SocketException') ||
        message.contains('Connection refused')) {
      return 'Cannot connect to the server. Please check your connection.';
    }

    return 'Unable to log in. Please check your username and password.';
  }

  // Open customer signup page
  void _openSignUp() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (signupContext) => UserSignupPage(
          onSignUp: widget.onRegister,
          onLogin: () {
            Navigator.of(signupContext).pop();
          },
        ),
      ),
    );
  }

  // Open merchant registration page
  void _openMerchantRegistration() {
    context.pushNamed('merchantRegistration');
  }

  // Text field decoration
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
    );
  }

  // Login form
  Widget _loginForm() {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 24),

          const Text(
            'Welcome back',
            style: TextStyle(
              color: darkBlue,
              fontSize: 34,
              fontWeight: FontWeight.w800,
              letterSpacing: -1.2,
            ),
          ),

          const SizedBox(height: 8),

          const Text(
            'Log in to your customer account to continue.',
            style: TextStyle(
              color: Color(0xFF627D98),
              fontSize: 16,
              height: 1.5,
            ),
            textAlign: TextAlign.center,
          ),

          const SizedBox(height: 28),

          // Email
          TextFormField(
            controller: _emailController,
            enabled: !_isLoading,
            textInputAction: TextInputAction.next,
            decoration: _decoration(
              label: 'Email',
              hint: 'Enter your email',
              icon: Icons.person_outline,
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Please enter your email';
              }
              return null;
            },
          ),

          const SizedBox(height: 18),

          // Password
          TextFormField(
            controller: _passwordController,
            enabled: !_isLoading,
            obscureText: _hidePassword,
            textInputAction: TextInputAction.done,
            onFieldSubmitted: (_) => _login(),
            decoration: _decoration(
              label: 'Password',
              hint: 'Enter your password',
              icon: Icons.lock_outline,
              suffix: IconButton(
                tooltip: _hidePassword
                    ? 'Show password'
                    : 'Hide password',
                onPressed: () {
                  setState(() {
                    _hidePassword = !_hidePassword;
                  });
                },
                icon: Icon(
                  _hidePassword
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                ),
              ),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter your password';
              }
              return null;
            },
          ),

          // Error message
          if (_errorMessage != null) ...[
            const SizedBox(height: 16),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFFFEBEE),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.error_outline,
                    color: Color(0xFFB71C1C),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      _errorMessage!,
                      style: const TextStyle(
                        color: Color(0xFFB71C1C),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 26),

          // Login button
          SizedBox(
            height: 56,
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _isLoading ? null : _login,
              style: ElevatedButton.styleFrom(
                backgroundColor: primary,
                foregroundColor: Colors.white,
                disabledBackgroundColor: primary.withOpacity(0.6),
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
                        Text(
                          'Log in',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(width: 10),
                        Icon(
                          Icons.arrow_forward_rounded,
                          size: 20,
                        ),
                      ],
                    ),
            ),
          ),

          const SizedBox(height: 24),

          // Customer signup navigation
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              const Text(
                "Don't have an account?",
                style: TextStyle(
                  color: Color(0xFF627D98),
                ),
              ),
              TextButton(
                onPressed: _isLoading ? null : _openSignUp,
                child: const Text(
                  'Sign up',
                  style: TextStyle(
                    color: primary,
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                ),
              ),
            ],
          ),

          // Merchant registration navigation (new)
          const SizedBox(height: 12),

          const Divider(),

          const SizedBox(height: 12),

          const Text(
            'Are you a merchant?',
            style: TextStyle(
              color: Color(0xFF627D98),
              fontSize: 15,
            ),
          ),

          const SizedBox(height: 8),

          SizedBox(
            width: double.infinity,
            height: 50,
            child: OutlinedButton.icon(
              onPressed:
                  _isLoading ? null : _openMerchantRegistration,
              icon: const Icon(Icons.store_outlined),
              label: const Text(
                'Register Your Shop',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                ),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: primary,
                side: const BorderSide(color: primary),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Login card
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
      child: _loginForm(),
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
              final cardWidth = constraints.maxWidth > 440
                  ? 440.0
                  : constraints.maxWidth;

              return Center(
                child: SingleChildScrollView(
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
