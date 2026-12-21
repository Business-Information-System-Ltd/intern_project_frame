import 'package:flutter/material.dart';

import '../../domain/model/user.dart';

class UserProfileCard extends StatelessWidget {
  final User user;
  final VoidCallback? onEdit;

  const UserProfileCard({
    super.key,
    required this.user,
    this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 32,
                  child: Text(
                    user.fullName.trim().isNotEmpty
                        ? user.fullName.trim()[0].toUpperCase()
                        : user.username.isNotEmpty
                            ? user.username[0].toUpperCase()
                            : '?',
                    style: theme.textTheme.headlineMedium,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user.fullName,
                        style: theme.textTheme.titleLarge,
                      ),
                      Text(
                        '@${user.username}',
                        style: theme.textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
                if (onEdit != null)
                  IconButton(
                    onPressed: onEdit,
                    icon: const Icon(Icons.edit),
                    tooltip: 'Edit profile',
                  ),
              ],
            ),
            const Divider(height: 32),
            _ProfileInfo(
              icon: Icons.email_outlined,
              label: 'Email',
              value: user.email,
            ),
            _ProfileInfo(
              icon: Icons.phone_outlined,
              label: 'Phone',
              value: user.phone,
            ),
            _ProfileInfo(
              icon: Icons.location_on_outlined,
              label: 'Address',
              value: user.address,
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileInfo extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _ProfileInfo({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: Theme.of(context).textTheme.labelMedium,
                ),
                Text(value.isEmpty ? 'Not provided' : value),
              ],
            ),
          ),
        ],
      ),
    );
  }
}