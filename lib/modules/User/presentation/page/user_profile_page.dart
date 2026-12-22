
import 'dart:convert';

import '../../../../shared/header/bs_user_menu.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/mapper/user_provider.dart';
import '../../data/dto/user_update_request.dart';

class UserProfilePage extends ConsumerStatefulWidget {
  const UserProfilePage({super.key});

  @override
  ConsumerState<UserProfilePage> createState() =>
      _UserProfilePageState();
}

class _UserProfilePageState extends ConsumerState<UserProfilePage> {
  static const Color primaryColor = Color(0xFF0D6EFD);
  static const Color darkColor = Color(0xFF172B4D);
  static const Color backgroundColor = Color(0xFFF5F7FB);
  static const Color borderColor = Color(0xFFE9EDF3);

  Map<String, dynamic> customer = {};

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
  // GET PROFILE FROM DJANGO API
  // ============================================================

  Future<void> loadProfile() async {
    if (!mounted) return;

    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final userApi = ref.read(userApiServiceProvider);

      // GET /inventory/users/me/
      final user = await userApi.getProfile();

      final userData = <String, dynamic>{
        'id': user.id,
        'username': user.username,
        'email': user.email,
        'full_name': user.fullName,
        'phone': user.phone,
        'address': user.address,
        'role': user.role,
        'date_joined': user.dateJoined?.toIso8601String(),
      };

      // Update local cache.
      final prefs = await SharedPreferences.getInstance();

      await prefs.setString(
        'customer_data',
        jsonEncode(userData),
      );

      if (!mounted) return;

      setState(() {
        customer = userData;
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
    List<String> keys, [
    String defaultValue = 'Not provided',
  ]) {
    for (final key in keys) {
      final value = customer[key];

      if (value != null && value.toString().trim().isNotEmpty) {
        return value.toString().trim();
      }
    }

    return defaultValue;
  }

  // ============================================================
  // EDIT PROFILE DIALOG
  // ============================================================

  Future<void> openEditProfile() async {
    final fullNameController = TextEditingController(
      text: getField(['full_name'], ''),
    );

    final phoneController = TextEditingController(
      text: getField(['phone'], ''),
    );

    final addressController = TextEditingController(
      text: getField(['address'], ''),
    );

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
                    'Edit Profile',
                    style: TextStyle(
                      color: darkColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 19,
                    ),
                  ),
                ],
              ),
              content: SizedBox(
                width: 420,
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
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
                        label: 'Address',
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
                    ],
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
                      : const Icon(Icons.save_outlined, size: 18),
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
  }

  // ============================================================
  // SAVE PROFILE TO DJANGO DATABASE
  // ============================================================

  Future<bool> saveProfile({
    required String fullName,
    required String phone,
    required String address,
  }) async {
    if (isSaving) return false;

    setState(() {
      isSaving = true;
    });

    try {
      final userApi = ref.read(userApiServiceProvider);

      final request = UserUpdateRequest(
        fullName: fullName,
        phone: phone,
        address: address,
      );

      // PATCH /inventory/users/update-me/
      final updatedUser = await userApi.updateProfile(request);

      final updatedData = <String, dynamic>{
        'id': updatedUser.id,
        'username': updatedUser.username,
        'email': updatedUser.email,
        'full_name': updatedUser.fullName,
        'phone': updatedUser.phone,
        'address': updatedUser.address,
        'role': updatedUser.role,
        'date_joined': updatedUser.dateJoined?.toIso8601String(),
      };

      // Refresh Header Bar user information
      ref.invalidate(bsLoggedInUserProvider);

      // Update SharedPreferences cache.
      final prefs = await SharedPreferences.getInstance();

      await prefs.setString(
        'customer_data',
        jsonEncode(updatedData),
      );

      if (!mounted) return false;

      setState(() {
        customer = updatedData;
        isSaving = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profile updated successfully!'),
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
          borderSide: const BorderSide(color: borderColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(9),
          borderSide: const BorderSide(color: borderColor),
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
                  'Unable to Load Profile',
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

    final fullName = getField(
      ['full_name', 'username'],
      'Customer',
    );

    final email = getField(['email']);
    final username = getField(['username']);
    final phone = getField(['phone']);
    final address = getField(['address']);
    final role = getField(['role'], 'Customer');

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
                    'My Profile',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: darkColor,
                    ),
                  ),
                  const SizedBox(height: 3),
                  const Text(
                    'View and manage your personal account information.',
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
                    screenWidth,
                  ),

                  const SizedBox(height: 16),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Personal Information',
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
                      physics:
                          const NeverScrollableScrollPhysics(),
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
                          'Phone Number',
                          phone,
                        ),
                        _buildInfoCard(
                          Icons.location_on_outlined,
                          'Address',
                          address,
                        ),
                        _buildInfoCard(
                          Icons.badge_outlined,
                          'Account Role',
                          role,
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
    double screenWidth,
  ) {
    final initial = fullName.trim().isNotEmpty
        ? fullName.trim()[0].toUpperCase()
        : 'C';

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
            backgroundColor:
                primaryColor.withValues(alpha: 0.12),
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
  // PERSONAL INFORMATION CARD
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
