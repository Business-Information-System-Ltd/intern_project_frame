import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Read logged-in customer or merchant information.
final bsLoggedInUserProvider =
    FutureProvider<Map<String, dynamic>?>((ref) async {
  final prefs = await SharedPreferences.getInstance();

  // Check merchant login first.
  final merchantJson = prefs.getString('merchant_data');

  if (merchantJson != null && merchantJson.isNotEmpty) {
    try {
      final decoded = jsonDecode(merchantJson);

      if (decoded is Map) {
        return {
          ...Map<String, dynamic>.from(decoded),
          'account_type': 'merchant',
        };
      }
    } catch (_) {
      // Continue to check customer data.
    }
  }

  // Check customer login.
  final customerJson = prefs.getString('customer_data');

  if (customerJson == null || customerJson.isEmpty) {
    return null;
  }

  try {
    final decoded = jsonDecode(customerJson);

    if (decoded is Map) {
      return {
        ...Map<String, dynamic>.from(decoded),
        'account_type': 'customer',
      };
    }

    return null;
  } catch (_) {
    return null;
  }
});

class BsUserMenu extends ConsumerWidget {
  const BsUserMenu({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(bsLoggedInUserProvider);

    return userAsync.when(
      loading: () => const Padding(
        padding: EdgeInsets.symmetric(horizontal: 12),
        child: SizedBox(
          width: 18,
          height: 18,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      ),

      error: (error, stack) => _buildGuestMenu(),

      data: (user) {
        if (user == null) {
          return _buildGuestMenu();
        }

        final name = _getValue(
          user,
          ['full_name', 'name', 'username'],
          'User',
        );

        final email = _getValue(
          user,
          ['email'],
          'No email',
        );

        final role = _getValue(
          user,
          ['role'],
          'User',
        );

        final accountType = _getValue(
          user,
          ['account_type'],
          'customer',
        );

        final shopName = _getValue(
          user,
          ['shop_name', 'shopName'],
          '',
        );

        final String firstLetter = name.trim().isNotEmpty
            ? name.trim()[0].toUpperCase()
            : 'U';

        return PopupMenuButton<String>(
          tooltip: 'User menu',
          offset: const Offset(0, 44),

          onSelected: (value) async {
            switch (value) {
              case 'Profile':
                context.go('/settings/profile');
                break;

              case 'Change Password':
                context.go('/settings/change-password');
                break;

              case 'Preferences':
                context.go('/settings/system');
                break;

              case 'Sign Out':
                await _signOut(context, ref);
                break;
            }
          },

          itemBuilder: (context) => [
            PopupMenuItem<String>(
              enabled: false,
              child: SizedBox(
                width: 230,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: Theme.of(context).textTheme.titleSmall,
                    ),

                    const SizedBox(height: 5),

                    Text(
                      email,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),

                    const SizedBox(height: 4),

                    Text(
                      'Role: $role',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),

                    // Show shop name only for merchant accounts.
                    if (accountType == 'merchant' &&
                        shopName.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        'Shop: $shopName',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ],
                ),
              ),
            ),

            const PopupMenuDivider(),

            const PopupMenuItem<String>(
              value: 'Profile',
              child: Row(
                children: [
                  Icon(Icons.person_outline, size: 20),
                  SizedBox(width: 10),
                  Text('Profile'),
                ],
              ),
            ),

            const PopupMenuItem<String>(
              value: 'Change Password',
              child: Row(
                children: [
                  Icon(Icons.lock_outline, size: 20),
                  SizedBox(width: 10),
                  Text('Change Password'),
                ],
              ),
            ),

            const PopupMenuItem<String>(
              value: 'Preferences',
              child: Row(
                children: [
                  Icon(Icons.settings_outlined, size: 20),
                  SizedBox(width: 10),
                  Text('Preferences'),
                ],
              ),
            ),

            const PopupMenuDivider(),

            const PopupMenuItem<String>(
              value: 'Sign Out',
              child: Row(
                children: [
                  Icon(
                    Icons.logout,
                    size: 20,
                    color: Colors.red,
                  ),
                  SizedBox(width: 10),
                  Text(
                    'Sign Out',
                    style: TextStyle(color: Colors.red),
                  ),
                ],
              ),
            ),
          ],

          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircleAvatar(
                  radius: 15,
                  backgroundColor: const Color(0xFF0D6EFD),
                  child: Text(
                    firstLetter,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                const SizedBox(width: 8),

                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 150),
                  child: Text(
                    name,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),

                const Icon(
                  Icons.keyboard_arrow_down,
                  size: 18,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // Get a value from the available JSON keys.
  String _getValue(
    Map<String, dynamic> user,
    List<String> keys,
    String defaultValue,
  ) {
    for (final key in keys) {
      final value = user[key];

      if (value != null && value.toString().trim().isNotEmpty) {
        return value.toString().trim();
      }
    }

    return defaultValue;
  }

  // Guest menu.
  Widget _buildGuestMenu() {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircleAvatar(
            radius: 15,
            backgroundColor: Color(0xFF0D6EFD),
            child: Text(
              'G',
              style: TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          SizedBox(width: 8),
          Text('Guest'),
        ],
      ),
    );
  }

  // Sign out customer or merchant.
  Future<void> _signOut(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Sign out'),
          content: const Text(
            'Are you sure you want to sign out?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text(
                'Sign out',
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !context.mounted) {
      return;
    }

    final prefs = await SharedPreferences.getInstance();

    // Clear customer session.
    await prefs.remove('customer_auth_token');
    await prefs.remove('customer_data');

    // Clear merchant session.
    await prefs.remove('merchant_auth_token');
    await prefs.remove('merchant_data');

    // Refresh the user menu.
    ref.invalidate(bsLoggedInUserProvider);

    if (!context.mounted) {
      return;
    }

    context.go('/login');
  }
}