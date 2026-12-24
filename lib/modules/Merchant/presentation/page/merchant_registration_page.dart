
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../data/dto/merchant_dto.dart';
import '../../data/repository/merchant_repository.dart';
import '../../domain/model/merchant.dart';
import '../controller/merchant_registration_controller.dart';

class MerchantRegistrationPage extends StatefulWidget {
  final MerchantRepository repository;
  final ValueChanged<Merchant>? onRegistrationSuccess;

  const MerchantRegistrationPage({
    super.key,
    required this.repository,
    this.onRegistrationSuccess,
  });

  @override
  State<MerchantRegistrationPage> createState() =>
      _MerchantRegistrationPageState();
}

class _MerchantRegistrationPageState
    extends State<MerchantRegistrationPage> {
  final _formKey = GlobalKey<FormState>();

  late final MerchantRegistrationController _controller;

  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _fullNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();

  final _shopNameController = TextEditingController();
  final _shopDescriptionController = TextEditingController();
  final _shopPhoneController = TextEditingController();
  final _shopAddressController = TextEditingController();
  final _walletPhoneController = TextEditingController();

  bool _obscurePassword = true;

  @override
  void initState() {
    super.initState();

    _controller = MerchantRegistrationController(
      repository: widget.repository,
    );
  }

  @override
  void dispose() {
    _controller.dispose();

    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _fullNameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();

    _shopNameController.dispose();
    _shopDescriptionController.dispose();
    _shopPhoneController.dispose();
    _shopAddressController.dispose();
    _walletPhoneController.dispose();

    super.dispose();
  }

  // Navigate to merchant login page
  void _openMerchantLogin() {
    context.goNamed('merchantLogin');
  }

  InputDecoration _decoration(
    String label,
    IconData icon, {
    Widget? suffix,
  }) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon),
      suffixIcon: suffix,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade400),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: Color(0xFF3169D4),
          width: 2,
        ),
      ),
    );
  }

  Widget _field({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool requiredField = true,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
    Widget? suffix,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        enabled: !_controller.isLoading,
        keyboardType: keyboardType,
        maxLines: maxLines,
        decoration: _decoration(
          label,
          icon,
          suffix: suffix,
        ),
        validator: validator ??
            (value) {
              if (requiredField &&
                  (value == null || value.trim().isEmpty)) {
                return 'Please enter $label';
              }
              return null;
            },
      ),
    );
  }

  Widget _sectionTitle(String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 18),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF3169D4)),
          const SizedBox(width: 10),
          Text(
            title,
            style: const TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;

    final dto = MerchantRegistrationDto(
      username: _usernameController.text.trim(),
      email: _emailController.text.trim(),
      password: _passwordController.text,
      fullName: _fullNameController.text.trim(),
      phone: _phoneController.text.trim(),
      address: _addressController.text.trim(),
      shopName: _shopNameController.text.trim(),
      shopDescription: _shopDescriptionController.text.trim(),
      shopPhone: _shopPhoneController.text.trim(),
      shopAddress: _shopAddressController.text.trim(),
      walletPhone: _walletPhoneController.text.trim(),
    );

    final Merchant? result = await _controller.register(dto);

    if (!mounted || result == null) return;

    widget.onRegistrationSuccess?.call(result);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Registration successful! Your shop is waiting for approval.',
        ),
        backgroundColor: Colors.green,
      ),
    );

    if (widget.onRegistrationSuccess == null) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),
      appBar: AppBar(
        title: const Text('Merchant Registration'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 1,
      ),
      body: SafeArea(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            return SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 650),
                  child: Card(
                    color: Colors.white,
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const Text(
                              'Create Merchant Account',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 25,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Enter your account and shop information.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.grey.shade600,
                              ),
                            ),

                            // USER TABLE INFORMATION
                            _sectionTitle(
                              'Account Information',
                              Icons.person_outline,
                            ),

                            _field(
                              controller: _usernameController,
                              label: 'Username',
                              icon: Icons.account_circle_outlined,
                            ),

                            _field(
                              controller: _emailController,
                              label: 'Email',
                              icon: Icons.email_outlined,
                              keyboardType: TextInputType.emailAddress,
                              validator: (value) {
                                if (value == null ||
                                    value.trim().isEmpty) {
                                  return 'Please enter your email';
                                }

                                if (!RegExp(
                                  r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
                                ).hasMatch(value.trim())) {
                                  return 'Enter a valid email address';
                                }

                                return null;
                              },
                            ),

                            _field(
                              controller: _passwordController,
                              label: 'Password',
                              icon: Icons.lock_outline,
                              suffix: IconButton(
                                onPressed: () {
                                  setState(() {
                                    _obscurePassword =
                                        !_obscurePassword;
                                  });
                                },
                                icon: Icon(
                                  _obscurePassword
                                      ? Icons.visibility_off
                                      : Icons.visibility,
                                ),
                              ),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Please enter a password';
                                }
                                if (value.length < 8) {
                                  return 'Password must be at least 8 characters';
                                }
                                return null;
                              },
                            ),

                            _field(
                              controller: _fullNameController,
                              label: 'Full Name',
                              icon: Icons.person_outline,
                            ),

                            _field(
                              controller: _phoneController,
                              label: 'Personal Phone',
                              icon: Icons.phone_outlined,
                              keyboardType: TextInputType.phone,
                              requiredField: false,
                            ),

                            _field(
                              controller: _addressController,
                              label: 'Personal Address',
                              icon: Icons.location_on_outlined,
                              requiredField: false,
                            ),

                            // SHOP TABLE INFORMATION
                            _sectionTitle(
                              'Shop Information',
                              Icons.store_outlined,
                            ),

                            _field(
                              controller: _shopNameController,
                              label: 'Shop Name',
                              icon: Icons.storefront_outlined,
                            ),

                            _field(
                              controller: _shopDescriptionController,
                              label: 'Shop Description',
                              icon: Icons.description_outlined,
                              requiredField: false,
                              maxLines: 3,
                            ),

                            _field(
                              controller: _shopPhoneController,
                              label: 'Shop Phone',
                              icon: Icons.phone_outlined,
                              keyboardType: TextInputType.phone,
                              requiredField: false,
                            ),

                            _field(
                              controller: _shopAddressController,
                              label: 'Shop Address',
                              icon: Icons.location_on_outlined,
                              requiredField: false,
                            ),

                            _field(
                              controller: _walletPhoneController,
                              label: 'Wallet Phone',
                              icon: Icons.account_balance_wallet_outlined,
                              keyboardType: TextInputType.phone,
                            ),

                            if (_controller.errorMessage != null) ...[
                              const SizedBox(height: 8),
                              Text(
                                _controller.errorMessage!,
                                style: const TextStyle(
                                  color: Colors.red,
                                ),
                              ),
                              const SizedBox(height: 12),
                            ],

                            const SizedBox(height: 12),

                            // REGISTER BUTTON
                            SizedBox(
                              height: 52,
                              child: ElevatedButton(
                                onPressed: _controller.isLoading
                                    ? null
                                    : _register,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor:
                                      const Color(0xFF3169D4),
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: _controller.isLoading
                                    ? const CircularProgressIndicator(
                                        color: Colors.white,
                                      )
                                    : const Text(
                                        'REGISTER MERCHANT',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                              ),
                            ),

                            // MERCHANT LOGIN NAVIGATION (NEW)
                            const SizedBox(height: 20),

                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Flexible(
                                  child: Text(
                                    'Already have a merchant account?',
                                    style: TextStyle(
                                      color: Colors.grey,
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                                TextButton(
                                  onPressed: _controller.isLoading
                                      ? null
                                      : _openMerchantLogin,
                                  child: const Text(
                                    'Login',
                                    style: TextStyle(
                                      color: Color(0xFF3169D4),
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
