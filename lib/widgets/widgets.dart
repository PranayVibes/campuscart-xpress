// lib/widgets/widgets.dart
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/models.dart';
import '../utils/app_theme.dart';

// ── Gradient Button ────────────────────────────────────────────
class GradientButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool loading;
  final double? width;
  final IconData? icon;

  const GradientButton({
    super.key,
    required this.label,
    this.onPressed,
    this.loading = false,
    this.width,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width ?? double.infinity,
      height: 52,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: onPressed == null
              ? const LinearGradient(colors: [Colors.grey, Colors.grey])
              : AppColors.gradPrimary,
          borderRadius: BorderRadius.circular(14),
          boxShadow: onPressed == null ? [] : [
            BoxShadow(
              color: AppColors.primary.withOpacity(0.3),
              blurRadius: 10, offset: const Offset(0, 4)),
          ],
        ),
        child: ElevatedButton(
          onPressed: loading ? null : onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
          child: loading
              ? const SizedBox(
                  width: 22, height: 22,
                  child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5))
              : Row(mainAxisSize: MainAxisSize.min, children: [
                  if (icon != null) ...[
                    Icon(icon, size: 20, color: Colors.white),
                    const SizedBox(width: 8),
                  ],
                  Text(label, style: AppText.semi(15, color: Colors.white)),
                ]),
        ),
      ),
    );
  }
}

// ── Product Card ───────────────────────────────────────────────
class ProductCard extends StatelessWidget {
  final ProductModel product;
  final VoidCallback onTap;
  final VoidCallback? onAddToCart;
  final bool showStatus;

  const ProductCard({
    super.key,
    required this.product,
    required this.onTap,
    this.onAddToCart,
    this.showStatus = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.divider),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withOpacity(0.06),
              blurRadius: 10, offset: const Offset(0, 3)),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image Section
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(17)),
              child: Stack(children: [
                _ProductImage(url: product.imageUrl, height: 130),
                Positioned(
                  top: 8, left: 8,
                  child: _Chip(product.category, AppColors.primary)),
                Positioned(
                  top: 8, right: 8,
                  child: _Chip(product.condition, AppColors.success)),
                if (showStatus)
                  Positioned(
                    bottom: 8, right: 8,
                    child: _StatusBadge(product.status)),
              ]),
            ),
            // Info Section
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(product.title,
                  style: AppText.semi(13), maxLines: 1, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 2),
                Text(product.description,
                  style: AppText.body(11), maxLines: 2, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 8),
                Row(children: [
                  Text('₹${product.price.toStringAsFixed(0)}',
                    style: AppText.heading(16, color: AppColors.primary)),
                  const Spacer(),
                  if (onAddToCart != null)
                    GestureDetector(
                      onTap: onAddToCart,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text('Add', style: AppText.semi(11, color: Colors.white)),
                      ),
                    ),
                ]),
              ]),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProductImage extends StatelessWidget {
  final String url;
  final double height;
  const _ProductImage({required this.url, required this.height});

  @override
  Widget build(BuildContext context) {
    if (url.isNotEmpty) {
      return CachedNetworkImage(
        imageUrl: url,
        height: height,
        width: double.infinity,
        fit: BoxFit.cover,
        placeholder: (_, __) => _placeholder(height),
        errorWidget: (_, __, ___) => _placeholder(height),
      );
    }
    return _placeholder(height);
  }

  Widget _placeholder(double h) => Container(
    height: h,
    width: double.infinity,
    decoration: const BoxDecoration(
      gradient: LinearGradient(
        colors: [AppColors.primaryLight, AppColors.bgSecondary],
        begin: Alignment.topLeft, end: Alignment.bottomRight,
      ),
    ),
    child: const Center(child: Text('🛍️', style: TextStyle(fontSize: 38))),
  );
}

class _Chip extends StatelessWidget {
  final String label;
  final Color color;
  const _Chip(this.label, this.color);

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    decoration: BoxDecoration(
      color: color.withOpacity(0.85),
      borderRadius: BorderRadius.circular(8),
    ),
    child: Text(label, style: AppText.semi(10, color: Colors.white)),
  );
}

class _StatusBadge extends StatelessWidget {
  final String status;
  const _StatusBadge(this.status);

  @override
  Widget build(BuildContext context) {
    final (color, icon) = switch (status) {
      'approved' => (AppColors.success, '✅'),
      'rejected' => (AppColors.error,   '❌'),
      _          => (AppColors.warning,  '⏳'),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.9),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text('$icon ${status[0].toUpperCase()}${status.substring(1)}',
        style: AppText.semi(10, color: Colors.white)),
    );
  }
}

// ── App Drawer ─────────────────────────────────────────────────
class AppDrawer extends StatelessWidget {
  final String name, email, dept;
  final bool isAdmin;
  final VoidCallback onProfile, onOrders, onSell, onChats, onComplaints,
      onStats, onLogout;
  final VoidCallback? onAdminPanel;

  const AppDrawer({
    super.key,
    required this.name, required this.email, required this.dept,
    this.isAdmin = false,
    required this.onProfile, required this.onOrders, required this.onSell,
    required this.onChats, required this.onComplaints, required this.onStats,
    required this.onLogout, this.onAdminPanel,
  });

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: Colors.white,
      child: Column(children: [
        // Header
        Container(
          width: double.infinity,
          padding: EdgeInsets.fromLTRB(20, MediaQuery.of(context).padding.top + 20, 20, 24),
          decoration: const BoxDecoration(gradient: AppColors.gradHeader),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(
              width: 60, height: 60,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  name.isNotEmpty ? name[0].toUpperCase() : 'U',
                  style: const TextStyle(fontSize: 26, color: Colors.white, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(name, style: AppText.semi(16, color: Colors.white)),
            Text(email, style: AppText.body(12, color: Colors.white70)),
            if (dept.isNotEmpty)
              Text(dept, style: AppText.body(11, color: Colors.white60)),
            if (isAdmin) ...[
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.gold.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text('⭐ Admin', style: AppText.semi(11, color: Colors.white)),
              ),
            ],
          ]),
        ),
        // Menu Items
        Expanded(
          child: ListView(padding: const EdgeInsets.symmetric(vertical: 8), children: [
            if (isAdmin && onAdminPanel != null)
              _Item(icon: Icons.admin_panel_settings, label: 'Admin Panel',
                color: AppColors.gold, onTap: onAdminPanel!),
            _Item(icon: Icons.person_outline, label: 'My Profile', onTap: onProfile),
            _Item(icon: Icons.shopping_bag_outlined, label: 'My Orders', onTap: onOrders),
            _Item(icon: Icons.sell_outlined, label: 'Sell an Item', onTap: onSell),
            _Item(icon: Icons.chat_bubble_outline, label: 'Chats', onTap: onChats),
            _Item(icon: Icons.support_agent_outlined, label: 'Support / Complaints', onTap: onComplaints),
            _Item(icon: Icons.bar_chart_outlined, label: 'My Stats', onTap: onStats),
            const Divider(indent: 16, endIndent: 16, height: 24),
            _Item(icon: Icons.logout, label: 'Logout',
              color: AppColors.error, onTap: onLogout),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.all(12),
          child: Text('CampusCart Xpress v1.0',
            style: AppText.body(11), textAlign: TextAlign.center),
        ),
      ]),
    );
  }
}

class _Item extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _Item({required this.icon, required this.label, required this.onTap,
    this.color = AppColors.textPrimary});

  @override
  Widget build(BuildContext context) => ListTile(
    leading: Icon(icon, color: color, size: 22),
    title: Text(label, style: AppText.semi(14, color: color)),
    onTap: onTap,
    horizontalTitleGap: 4,
    dense: true,
  );
}

// ── Section Header ─────────────────────────────────────────────
class SectionHeader extends StatelessWidget {
  final String title;
  final String? action;
  final VoidCallback? onAction;

  const SectionHeader({super.key, required this.title, this.action, this.onAction});

  @override
  Widget build(BuildContext context) => Row(children: [
    Text(title, style: AppText.semi(16)),
    const Spacer(),
    if (action != null)
      GestureDetector(
        onTap: onAction,
        child: Text(action!, style: AppText.semi(13, color: AppColors.primary))),
  ]);
}

// ── Empty State ────────────────────────────────────────────────
class EmptyState extends StatelessWidget {
  final String emoji, title, subtitle;
  const EmptyState({super.key, required this.emoji, required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Text(emoji, style: const TextStyle(fontSize: 60)),
        const SizedBox(height: 16),
        Text(title, style: AppText.semi(18), textAlign: TextAlign.center),
        const SizedBox(height: 8),
        Text(subtitle, style: AppText.body(14), textAlign: TextAlign.center),
      ]),
    ),
  );
}

// ── Product image helper (public) ──────────────────────────────
Widget productImageWidget(String url, {double height = 160}) =>
    _ProductImage(url: url, height: height);

// ── Status Badge (public) ──────────────────────────────────────
Widget statusBadge(String status) => _StatusBadge(status);

// ── Stat Card for Admin ────────────────────────────────────────
class StatCard extends StatelessWidget {
  final String title, value, emoji;
  final Color color;

  const StatCard({
    super.key,
    required this.title, required this.value, required this.emoji,
    required this.color,
  });

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: color.withOpacity(0.08),
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: color.withOpacity(0.2)),
    ),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(emoji, style: const TextStyle(fontSize: 28)),
      const SizedBox(height: 8),
      Text(value, style: AppText.heading(22, color: color)),
      const SizedBox(height: 2),
      Text(title, style: AppText.body(12)),
    ]),
  );
}

// ── Order Status Tracker Widget ────────────────────────────────
class OrderStatusTracker extends StatelessWidget {
  final String status;
  const OrderStatusTracker({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final steps = ['Pending', 'Shipped', 'Delivered'];
    final idx = steps.indexWhere((s) => s.toLowerCase() == status.toLowerCase());
    final current = idx < 0 ? 0 : idx;

    return Row(
      children: List.generate(steps.length * 2 - 1, (i) {
        if (i.isOdd) {
          // Connector line
          final filled = (i ~/ 2) < current;
          return Expanded(
            child: Container(
              height: 2,
              color: filled ? AppColors.primary : AppColors.divider,
            ),
          );
        }
        final stepIdx = i ~/ 2;
        final done = stepIdx <= current;
        return Column(children: [
          Container(
            width: 28, height: 28,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: done ? AppColors.primary : AppColors.divider,
            ),
            child: Center(
              child: done
                  ? const Icon(Icons.check, size: 14, color: Colors.white)
                  : Text('${stepIdx + 1}',
                      style: AppText.semi(11, color: Colors.white)),
            ),
          ),
          const SizedBox(height: 4),
          Text(steps[stepIdx], style: AppText.label(9,
            color: done ? AppColors.primary : AppColors.textSub)),
        ]);
      }),
    );
  }
}
