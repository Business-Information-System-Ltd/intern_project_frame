
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../shared/header/bs_user_menu.dart';
import '../../data/repository/merchant_repository.dart';
import '../../domain/model/merchant.dart';

class MerchantProfilePage extends ConsumerStatefulWidget {
  final MerchantRepository repository;

  const MerchantProfilePage({
    super.key,
    required this.repository,
  });

  @override
  ConsumerState<MerchantProfilePage> createState() =>
      _MerchantProfilePageState();
}

class _MerchantProfilePageState
    extends ConsumerState<MerchantProfilePage> {
  static const Color primaryColor = Color(0xFF0D6EFD);
  static const Color darkColor = Color(0xFF172B4D);
  static const Color backgroundColor = Color(0xFFF5F7FB);
  static const Color borderColor = Color(0xFFE9EDF3);

  Merchant? merchant;

  bool isLoading = true;
  bool isSaving = false;
  String? errorMessage;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      loadProfile();
    });
  }

  // ============================================================
  // MERCHANT DATA TO JSON
  // ============================================================

  Map<String, dynamic> _merchantToJson(Merchant data) {
    return {
      'user_id': data.userId,
      'username': data.username,
      'email': data.email,
      'full_name': data.fullName,
      'phone': data.phone,
      'address': data.address,
      'role': data.role,
      'shop_id': data.shopId,
      'shop_name': data.shopName,
      'shop_description': data.shopDescription,
      'shop_phone': data.shopPhone,
      'shop_address': data.shopAddress,
      'wallet_phone': data.walletPhone,
      'shop_status': data.shopStatus,
      'account_type': 'merchant',
    };
  }

  // ============================================================
  // GET PROFILE FROM DJANGO API
  // Token is automatically retrieved by MerchantApiService.
  // ============================================================

  Future<void> loadProfile() async {
    if (!mounted) return;

    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      // GET /inventory/merchant/profile/
      final result = await widget.repository.getProfile();

      // Update local cache.
      final prefs = await SharedPreferences.getInstance();

      await prefs.setString(
        'merchant_data',
        jsonEncode(_merchantToJson(result)),
      );

      // Refresh header menu.
      ref.invalidate(bsLoggedInUserProvider);

      if (!mounted) return;

      setState(() {
        merchant = result;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = e.toString().replaceFirst(
          'Exception: ',
          '',
        );
        isLoading = false;
      });
    }
  }

  // ============================================================
  // GET FIELD
  // ============================================================

  String getField(
    String value, [
    String defaultValue = 'Not provided',
  ]) {
    if (value.trim().isNotEmpty) {
      return value.trim();
    }

    return defaultValue;
  }

  // ============================================================
  // EDIT PROFILE DIALOG
  // ============================================================

  Future<void> openEditProfile() async {
    final current = merchant;

    if (current == null) return;

    final fullNameController =
        TextEditingController(text: current.fullName);

    final phoneController =
        TextEditingController(text: current.phone);

    final addressController =
        TextEditingController(text: current.address);

    final shopNameController =
        TextEditingController(text: current.shopName);

    final shopDescriptionController =
        TextEditingController(text: current.shopDescription);

    final shopPhoneController =
        TextEditingController(text: current.shopPhone);

    final shopAddressController =
        TextEditingController(text: current.shopAddress);

    final walletPhoneController =
        TextEditingController(text: current.walletPhone);

    final formKey = GlobalKey<FormState>();

    bool saving = false;

    await showDialog<void>(
      context: context,
      barrierDismissible: !isSaving,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, dialogSetState) {
            return AlertDialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              title: const Row(
                children: [
                  Icon(
                    Icons.edit_outlined,
                    color: primaryColor,
                  ),
                  SizedBox(width: 10),
                  Text(
                    'Edit Merchant Profile',
                    style: TextStyle(
                      color: darkColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 19,
                    ),
                  ),
                ],
              ),
              content: SizedBox(
                width: 450,
                child: SingleChildScrollView(
                  child: Form(
                    key: formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _buildDialogSection(
                          'Personal Information',
                        ),

                        _buildEditField(
                          controller: fullNameController,
                          label: 'Full Name',
                          icon: Icons.person_outline,
                          validator: (value) {
                            if (value == null ||
                                value.trim().isEmpty) {
                              return 'Full name is required.';
                            }

                            if (value.trim().length > 100) {
                              return 'Maximum 100 characters.';
                            }

                            return null;
                          },
                        ),

                        const SizedBox(height: 14),

                        _buildEditField(
                          controller: phoneController,
                          label: 'Phone Number',
                          icon: Icons.phone_outlined,
                          keyboardType: TextInputType.phone,
                          validator: (value) {
                            if (value != null &&
                                value.trim().length > 12) {
                              return 'Maximum 12 characters.';
                            }

                            return null;
                          },
                        ),

                        const SizedBox(height: 14),

                        _buildEditField(
                          controller: addressController,
                          label: 'Personal Address',
                          icon: Icons.location_on_outlined,
                          maxLines: 2,
                          validator: (value) {
                            if (value != null &&
                                value.trim().length > 255) {
                              return 'Maximum 255 characters.';
                            }

                            return null;
                          },
                        ),

                        const SizedBox(height: 20),

                        _buildDialogSection(
                          'Shop Information',
                        ),

                        _buildEditField(
                          controller: shopNameController,
                          label: 'Shop Name',
                          icon: Icons.store_outlined,
                          validator: (value) {
                            if (value != null &&
                                value.trim().length > 150) {
                              return 'Maximum 150 characters.';
                            }

                            return null;
                          },
                        ),

                        const SizedBox(height: 14),

                        _buildEditField(
                          controller: shopDescriptionController,
                          label: 'Shop Description',
                          icon: Icons.description_outlined,
                          maxLines: 3,
                          validator: (value) {
                            if (value != null &&
                                value.trim().length > 500) {
                              return 'Maximum 500 characters.';
                            }

                            return null;
                          },
                        ),

                        const SizedBox(height: 14),

                        _buildEditField(
                          controller: shopPhoneController,
                          label: 'Shop Phone',
                          icon: Icons.phone_android_outlined,
                          keyboardType: TextInputType.phone,
                        ),

                        const SizedBox(height: 14),

                        _buildEditField(
                          controller: shopAddressController,
                          label: 'Shop Address',
                          icon: Icons.location_city_outlined,
                          maxLines: 2,
                        ),

                        const SizedBox(height: 14),

                        _buildEditField(
                          controller: walletPhoneController,
                          label: 'Wallet Phone',
                          icon: Icons.account_balance_wallet_outlined,
                          keyboardType: TextInputType.phone,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: saving
                      ? null
                      : () => Navigator.pop(dialogContext),
                  child: const Text(
                    'Cancel',
                    style: TextStyle(color: Colors.grey),
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: saving
                      ? null
                      : () async {
                          if (!formKey.currentState!.validate()) {
                            return;
                          }

                          dialogSetState(() {
                            saving = true;
                          });

                          final success = await saveProfile(
                            fullName: fullNameController.text.trim(),
                            phone: phoneController.text.trim(),
                            address: addressController.text.trim(),
                            shopName: shopNameController.text.trim(),
                            shopDescription:
                                shopDescriptionController.text.trim(),
                            shopPhone: shopPhoneController.text.trim(),
                            shopAddress: shopAddressController.text.trim(),
                            walletPhone: walletPhoneController.text.trim(),
                          );

                          if (!dialogContext.mounted) return;

                          if (success) {
                            Navigator.pop(dialogContext);
                          } else {
                            dialogSetState(() {
                              saving = false;
                            });
                          }
                        },
                  icon: saving
                      ? const SizedBox(
                          width: 15,
                          height: 15,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(
                          Icons.save_outlined,
                          size: 18,
                        ),
                  label: Text(
                    saving ? 'Saving...' : 'Save Changes',
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );

    fullNameController.dispose();
    phoneController.dispose();
    addressController.dispose();
    shopNameController.dispose();
    shopDescriptionController.dispose();
    shopPhoneController.dispose();
    shopAddressController.dispose();
    walletPhoneController.dispose();
  }

  // ============================================================
  // SAVE PROFILE TO DJANGO DATABASE
  // Token is automatically retrieved by MerchantApiService.
  // ============================================================

  Future<bool> saveProfile({
    required String fullName,
    required String phone,
    required String address,
    required String shopName,
    required String shopDescription,
    required String shopPhone,
    required String shopAddress,
    required String walletPhone,
  }) async {
    if (isSaving) return false;

    setState(() {
      isSaving = true;
    });

    try {
      final requestData = {
        'full_name': fullName,
        'phone': phone,
        'address': address,
        'shop_name': shopName,
        'shop_description': shopDescription,
        'shop_phone': shopPhone,
        'shop_address': shopAddress,
        'wallet_phone': walletPhone,
      };

      // PATCH /inventory/merchant/profile/
      final updatedMerchant =
          await widget.repository.updateProfile(requestData);

      final updatedData = _merchantToJson(updatedMerchant);

      // Update SharedPreferences cache.
      final prefs = await SharedPreferences.getInstance();

      await prefs.setString(
        'merchant_data',
        jsonEncode(updatedData),
      );

      // Refresh header menu.
      ref.invalidate(bsLoggedInUserProvider);

      if (!mounted) return false;

      setState(() {
        merchant = updatedMerchant;
        isSaving = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Merchant profile updated successfully!',
          ),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
        ),
      );

      return true;
    } catch (e) {
      if (!mounted) return false;

      setState(() {
        isSaving = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Update failed: ${e.toString().replaceFirst('Exception: ', '')}',
          ),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );

      return false;
    }
  }

  // ============================================================
  // DIALOG SECTION TITLE
  // ============================================================

  Widget _buildDialogSection(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          title,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: primaryColor,
          ),
        ),
      ),
    );
  }

  // ============================================================
  // EDIT TEXT FIELD
  // ============================================================

  Widget _buildEditField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(
          icon,
          color: primaryColor,
          size: 20,
        ),
        filled: true,
        fillColor: backgroundColor,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(9),
          borderSide: const BorderSide(
            color: borderColor,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(9),
          borderSide: const BorderSide(
            color: borderColor,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(9),
          borderSide: const BorderSide(
            color: primaryColor,
            width: 1.5,
          ),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 13,
        ),
      ),
    );
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(
        backgroundColor: backgroundColor,
        body: Center(
          child: CircularProgressIndicator(
            color: primaryColor,
          ),
        ),
      );
    }

    if (errorMessage != null) {
      return Scaffold(
        backgroundColor: backgroundColor,
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.error_outline,
                  color: Colors.red,
                  size: 45,
                ),
                const SizedBox(height: 12),
                const Text(
                  'Unable to Load Merchant Profile',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: darkColor,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  errorMessage!,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: loadProfile,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Try Again'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final current = merchant;

    if (current == null) {
      return const Scaffold(
        backgroundColor: backgroundColor,
        body: Center(
          child: Text('Merchant profile not found.'),
        ),
      );
    }

    final fullName = getField(current.fullName, 'Merchant');
    final email = getField(current.email);
    final username = getField(current.username ?? '');
    final phone = getField(current.phone);
    final address = getField(current.address);
    final role = getField(current.role, 'Merchant');

    final shopName = getField(current.shopName);
    final shopDescription = getField(current.shopDescription);
    final shopPhone = getField(current.shopPhone);
    final shopAddress = getField(current.shopAddress);
    final walletPhone = getField(current.walletPhone);
    final shopStatus = getField(current.shopStatus, 'Pending');

    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final screenWidth = constraints.maxWidth;

            final columns = screenWidth >= 900
                ? 3
                : screenWidth >= 550
                    ? 2
                    : 1;

            return Padding(
              padding: EdgeInsets.symmetric(
                horizontal: screenWidth < 600 ? 16 : 28,
                vertical: 14,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Merchant Profile',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: darkColor,
                    ),
                  ),
                  const SizedBox(height: 3),
                  const Text(
                    'View and manage your personal and shop information.',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey,
                    ),
                  ),

                  const SizedBox(height: 16),

                  _buildProfileCard(
                    fullName,
                    email,
                    role,
                    shopName,
                    screenWidth,
                  ),

                  const SizedBox(height: 16),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Merchant Information',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: darkColor,
                        ),
                      ),
                      TextButton.icon(
                        onPressed: openEditProfile,
                        icon: const Icon(
                          Icons.edit_outlined,
                          size: 17,
                        ),
                        label: const Text('Edit Profile'),
                        style: TextButton.styleFrom(
                          foregroundColor: primaryColor,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 8),

                  Expanded(
                    child: GridView.count(
                      crossAxisCount: columns,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 10,
                      childAspectRatio: columns == 3
                          ? 3.5
                          : columns == 2
                              ? 3.8
                              : 5.0,
                      children: [
                        _buildInfoCard(
                          Icons.person_outline,
                          'Full Name',
                          fullName,
                        ),
                        _buildInfoCard(
                          Icons.alternate_email,
                          'Username',
                          username,
                        ),
                        _buildInfoCard(
                          Icons.email_outlined,
                          'Email Address',
                          email,
                        ),
                        _buildInfoCard(
                          Icons.phone_outlined,
                          'Personal Phone',
                          phone,
                        ),
                        _buildInfoCard(
                          Icons.location_on_outlined,
                          'Personal Address',
                          address,
                        ),
                        _buildInfoCard(
                          Icons.badge_outlined,
                          'Account Role',
                          role,
                        ),
                        _buildInfoCard(
                          Icons.store_outlined,
                          'Shop Name',
                          shopName,
                        ),
                        _buildInfoCard(
                          Icons.description_outlined,
                          'Shop Description',
                          shopDescription,
                        ),
                        _buildInfoCard(
                          Icons.phone_android_outlined,
                          'Shop Phone',
                          shopPhone,
                        ),
                        _buildInfoCard(
                          Icons.location_city_outlined,
                          'Shop Address',
                          shopAddress,
                        ),
                        _buildInfoCard(
                          Icons.account_balance_wallet_outlined,
                          'Wallet Phone',
                          walletPhone,
                        ),
                        _buildInfoCard(
                          Icons.verified_outlined,
                          'Shop Status',
                          shopStatus,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 10),

                  SizedBox(
                    width: double.infinity,
                    height: 42,
                    child: OutlinedButton.icon(
                      onPressed: loadProfile,
                      icon: const Icon(
                        Icons.refresh,
                        size: 18,
                      ),
                      label: const Text('Refresh Profile'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: primaryColor,
                        side: const BorderSide(
                          color: primaryColor,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(9),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  // ============================================================
  // PROFILE HEADER CARD
  // ============================================================

  Widget _buildProfileCard(
    String fullName,
    String email,
    String role,
    String shopName,
    double screenWidth,
  ) {
    final initial = fullName.trim().isNotEmpty
        ? fullName.trim()[0].toUpperCase()
        : 'M';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 20,
        vertical: 16,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 31,
            backgroundColor: primaryColor.withValues(alpha: 0.12),
            child: Text(
              initial,
              style: const TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.bold,
                color: primaryColor,
              ),
            ),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  fullName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                    color: darkColor,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  email,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Colors.grey,
                  ),
                ),
                if (shopName != 'Not provided') ...[
                  const SizedBox(height: 4),
                  Text(
                    shopName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      color: primaryColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (screenWidth >= 400) ...[
            const SizedBox(width: 12),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 7,
              ),
              decoration: BoxDecoration(
                color: primaryColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                role.toUpperCase(),
                style: const TextStyle(
                  color: primaryColor,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ============================================================
  // INFORMATION CARD
  // ============================================================

  Widget _buildInfoCard(
    IconData icon,
    String title,
    String value,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 9,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: primaryColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(9),
            ),
            child: Icon(
              icon,
              color: primaryColor,
              size: 19,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: darkColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
