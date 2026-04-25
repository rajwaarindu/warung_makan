import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../controllers/admin_controller.dart';
import '../controllers/admin_history_controller.dart';
import 'admin_history_page.dart';
import 'admin_menu_page.dart';

class AdminPage extends StatefulWidget {
  final AdminController? controller;
  final AdminController? menuController;
  final AdminHistoryController? historyController;

  const AdminPage({
    super.key,
    this.controller,
    this.menuController,
    this.historyController,
  });

  @override
  State<AdminPage> createState() => _AdminPageState();
}

class _AdminPageState extends State<AdminPage> {
  static const Color _primary = Color(0xFF8B0000);
  static const Color _bg = Color(0xFFF6F6F8);

  late final AdminController controller;

  int _pageIndex = 0;

  @override
  void initState() {
    super.initState();
    controller =
        widget.controller ??
        (Get.isRegistered<AdminController>()
            ? Get.find<AdminController>()
            : Get.put(AdminController()));
  }

  Future<void> _showLogoutDialog() async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Keluar dari Admin'),
          content: const Text('Anda yakin ingin logout dari akun admin?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Batal'),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Logout', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );

    if (shouldLogout == true) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('is_admin_logged_in', false);
      AdminController.isAdminLoggedIn = false;
      if (!mounted) return;
      Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
    }
  }

  Widget _buildSwitcher() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: const [
            BoxShadow(
              blurRadius: 18,
              offset: Offset(0, 10),
              color: Color(0x14000000),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: _ScaleTap(
                onTap: () => setState(() => _pageIndex = 0),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.easeOutCubic,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color: _pageIndex == 0 ? _primary : const Color(0xFFF3F4F6),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    'Kelola Menu',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      color: _pageIndex == 0
                          ? Colors.white
                          : const Color(0xFF111827),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _ScaleTap(
                onTap: () => setState(() => _pageIndex = 1),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.easeOutCubic,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color: _pageIndex == 1 ? _primary : const Color(0xFFF3F4F6),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    'Kelola Pesanan',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      color: _pageIndex == 1
                          ? Colors.white
                          : const Color(0xFF111827),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!controller.isAdmin) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Dashboard Admin'),
          backgroundColor: _primary,
          foregroundColor: Colors.white,
        ),
        body: const Center(
          child: Text(
            'Anda tidak memiliki akses admin.',
            style: TextStyle(fontSize: 16, color: Colors.redAccent),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: _showLogoutDialog,
        ),
        title: const Text('Dashboard Admin'),
        backgroundColor: _primary,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          _buildSwitcher(),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeOutCubic,
              child: _pageIndex == 0
                  ? AdminMenuPage(
                      key: const ValueKey('menu'),
                      controller: widget.menuController,
                    )
                  : AdminHistoryPage(
                      key: const ValueKey('history'),
                      controller: widget.historyController,
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ScaleTap extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;

  const _ScaleTap({required this.child, this.onTap});

  @override
  State<_ScaleTap> createState() => _ScaleTapState();
}

class _ScaleTapState extends State<_ScaleTap> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _down = true),
      onTapUp: (_) => setState(() => _down = false),
      onTapCancel: () => setState(() => _down = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _down ? 0.97 : 1,
        duration: const Duration(milliseconds: 140),
        curve: Curves.easeOutCubic,
        child: widget.child,
      ),
    );
  }
}
