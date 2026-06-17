// lib/screens/admin/admin_shell.dart
import 'package:flutter/material.dart';
import '../../providers/app_state.dart';
import '../../utils/app_theme.dart';
import '../auth/login_screen.dart';
import 'admin_dashboard.dart';
import 'admin_products.dart';
import 'admin_orders.dart';
import 'admin_users.dart';
import 'admin_complaints.dart';

class AdminShell extends StatefulWidget {
  const AdminShell({super.key});
  @override
  State<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends State<AdminShell> {
  int _tab = 0;
  final _state = AppState();

  static const _tabs = [
    (icon: Icons.dashboard_outlined,    active: Icons.dashboard,    label: 'Dashboard'),
    (icon: Icons.inventory_2_outlined,  active: Icons.inventory_2,  label: 'Products'),
    (icon: Icons.shopping_bag_outlined, active: Icons.shopping_bag, label: 'Orders'),
    (icon: Icons.people_outline,        active: Icons.people,       label: 'Users'),
    (icon: Icons.support_agent_outlined,active: Icons.support_agent,label: 'Support'),
  ];

  Widget get _currentScreen => switch (_tab) {
    1 => const AdminProductsScreen(),
    2 => const AdminOrdersScreen(),
    3 => const AdminUsersScreen(),
    4 => const AdminComplaintsScreen(),
    _ => const AdminDashboard(),
  };

  void _logout() async {
    await _state.logout();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(context,
        MaterialPageRoute(builder: (_) => const LoginScreen()), (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        flexibleSpace: Container(decoration: const BoxDecoration(gradient: AppColors.gradHeader)),
        title: Row(mainAxisSize: MainAxisSize.min, children: [
          const Text('⭐', style: TextStyle(fontSize: 20)),
          const SizedBox(width: 6),
          Text(_tabs[_tab].label),
        ]),
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white70),
            onPressed: _logout,
            tooltip: 'Logout'),
        ],
      ),
      body: _currentScreen,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: AppColors.divider)),
          boxShadow: [BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 12, offset: const Offset(0, -2))]),
        child: BottomNavigationBar(
          currentIndex: _tab,
          onTap: (i) => setState(() => _tab = i),
          elevation: 0,
          backgroundColor: Colors.transparent,
          selectedItemColor: AppColors.primary,
          unselectedItemColor: AppColors.textHint,
          type: BottomNavigationBarType.fixed,
          selectedLabelStyle: AppText.semi(10),
          unselectedLabelStyle: AppText.body(10),
          items: _tabs.map((t) => BottomNavigationBarItem(
            icon:       Icon(t.icon),
            activeIcon: Icon(t.active),
            label:      t.label,
          )).toList(),
        ),
      ),
    );
  }
}
