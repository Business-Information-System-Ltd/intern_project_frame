/*
===============================================================================
 BizSoft Frontend Framework
===============================================================================

 File Name    : bs_menu_service.dart
 Purpose      : Mock menu service for the first role-sensitive side menu.
 Company      : BizSoft Systems
 Created By   : BizSoft Frontend Framework Team

 Notes        :
 - This is a common framework widget or source file.
 - Do not add FAR, HR, Partner, or module-specific business logic here unless this file is inside a module folder.
 - Use Theme.of(context) to support future theme changes where UI styling is needed.
 - Business screens should use BizSoft reusable widgets instead of raw Flutter widgets.

===============================================================================
*/
import 'package:flutter/material.dart';

import 'bs_menu_item.dart';

class BsMenuService {
  const BsMenuService();

  List<BsMenuItem> getMenuItems() {
    return const <BsMenuItem>[
      BsMenuItem(
        title: 'Dashboard',
        routePath: '/',
        icon: Icons.dashboard_outlined,
        permissionCode: 'DASHBOARD.VIEW',
      ),
     
      BsMenuItem(
        title: 'Settings',
        routePath: '/settings/profile',
        icon: Icons.manage_accounts_outlined,
        permissionCode: 'SETTINGS.VIEW',
        children: <BsMenuItem>[
          BsMenuItem(
            title: 'User Profile',
            routePath: '/settings/profile',
            icon: Icons.person_outline,
            permissionCode: 'SETTINGS.VIEW',
          ),
          BsMenuItem(
            title: 'System Settings',
            routePath: '/settings/system',
            icon: Icons.tune_outlined,
            permissionCode: 'SETTINGS.VIEW',
          ),
        ],
      ),
    ];
  }
}
