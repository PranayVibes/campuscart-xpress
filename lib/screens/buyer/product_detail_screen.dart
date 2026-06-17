// lib/screens/buyer/product_detail_screen.dart
import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../../providers/app_state.dart';
import '../../utils/app_theme.dart';
import '../../widgets/widgets.dart';
import '../../models/models.dart';
import 'chat_screen.dart';

class ProductDetailScreen extends StatefulWidget {
  final ProductModel product;
  const ProductDetailScreen({super.key, required this.product});
  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  final _state = AppState();
  bool _buying = false;

  Future<void> _buyNow() async {
    final user = _state.currentUser;
    if (user == null) return;
    setState(() => _buying = true);
    try {
      final orderId = 'ORD-${const Uuid().v4().substring(0, 8).toUpperCase()}';
      final p = widget.product;
      final deliveryDays = 5 + Random().nextInt(2);
      final estimatedDelivery = DateTime.now().add(Duration(days: deliveryDays));

      await FirebaseFirestore.instance.collection('orders').add({
        'orderId':           orderId,
        'productId':         p.id,
        'productName':       p.title,
        'productImage':      p.imageUrl,
        'amount':            p.price,
        'status':            'Pending',
        'buyerId':           user.id,
        'buyerName':         user.name,
        'sellerId':          p.sellerId,
        'sellerName':        p.sellerName,
        'createdAt':         DateTime.now().toIso8601String(),
        'estimatedDelivery': estimatedDelivery.toIso8601String(),
      });

      if (!mounted) return;
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          contentPadding: const EdgeInsets.fromLTRB(24, 28, 24, 8),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            const Text('🎉', style: TextStyle(fontSize: 52)),
            const SizedBox(height: 14),
            Text('Order Placed!', style: AppText.heading(22)),
            const SizedBox(height: 8),
            Text(p.title, style: AppText.semi(14), textAlign: TextAlign.center),
            Text('₹${p.price.toStringAsFixed(2)}',
              style: AppText.heading(20, color: AppColors.primary)),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.primaryLight,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(children: [
                Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  const Icon(Icons.local_shipping_outlined,
                    color: AppColors.primary, size: 18),
                  const SizedBox(width: 8),
                  Text('Estimated Delivery',
                    style: AppText.semi(13, color: AppColors.primary)),
                ]),
                const SizedBox(height: 6),
                Text('$deliveryDays–${deliveryDays + 1} days',
                  style: AppText.heading(18, color: AppColors.primary)),
                Text('By ${DateFormat('dd MMM yyyy').format(estimatedDelivery)}',
                  style: AppText.body(12, color: AppColors.primaryMid)),
              ]),
            ),
            const SizedBox(height: 8),
          ]),
          actions: [
            TextButton(
              onPressed: () { Navigator.pop(context); Navigator.pop(context); },
              child: Text('Done', style: AppText.semi(14, color: AppColors.primary))),
          ],
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Order failed: $e'), backgroundColor: AppColors.error));
    } finally {
      if (mounted) setState(() => _buying = false);
    }
  }

  Future<void> _openChat() async {
    final user = _state.currentUser;
    if (user == null) return;
    final p = widget.product;
    if (p.sellerId == user.id) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text("You can't chat with yourself!"),
        backgroundColor: AppColors.warning));
      return;
    }
    final roomId = [user.id, p.sellerId].toList()..sort();
    final chatRoomId = '${roomId.join('_')}_${p.id}';
    final db = FirebaseFirestore.instance;
    final doc = await db.collection('chats').doc(chatRoomId).get();
    if (!doc.exists) {
      await db.collection('chats').doc(chatRoomId).set({
        'productId':    p.id,
        'productName':  p.title,
        'buyerId':      user.id,
        'buyerName':    user.name,
        'sellerId':     p.sellerId,
        'sellerName':   p.sellerName,
        'participants': [user.id, p.sellerId],
        'createdAt':    DateTime.now().toIso8601String(),
      });
    }
    if (!mounted) return;
    Navigator.push(context, MaterialPageRoute(
      builder: (_) => ChatScreen(
        roomId: chatRoomId,
        otherName: p.sellerName,
        productName: p.title,
      )));
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.product;
    final user = _state.currentUser;
    final isOwner = user?.id == p.sellerId;

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: CustomScrollView(slivers: [
        // ── Image AppBar ──────────────────────────────────────
        SliverAppBar(
          expandedHeight: 280,
          pinned: true,
          flexibleSpace: FlexibleSpaceBar(
            background: Stack(fit: StackFit.expand, children: [
              productImageWidget(p.imageUrl, height: 280),
              Container(decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.transparent, Colors.black.withOpacity(0.25)],
                  begin: Alignment.topCenter, end: Alignment.bottomCenter))),
            ]),
          ),
          backgroundColor: AppColors.primary,
          leading: Container(
            margin: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.92), shape: BoxShape.circle),
            child: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new, size: 18, color: AppColors.primary),
              onPressed: () => Navigator.pop(context)),
          ),
        ),

        // ── Details ───────────────────────────────────────────
        SliverToBoxAdapter(
          child: Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            ),
            transform: Matrix4.translationValues(0, -20, 0),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                // Title & Price
                Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Expanded(child: Text(p.title, style: AppText.heading(22))),
                  Text('₹${p.price.toStringAsFixed(0)}',
                    style: AppText.heading(24, color: AppColors.primary)),
                ]),
                const SizedBox(height: 12),

                // Chips
                Wrap(spacing: 8, runSpacing: 8, children: [
                  _chip(p.category, AppColors.primary),
                  _chip(p.condition, AppColors.success),
                  _chip(
                    p.status[0].toUpperCase() + p.status.substring(1),
                    p.status == 'approved' ? AppColors.success :
                    p.status == 'rejected' ? AppColors.error : AppColors.warning),
                ]),
                const SizedBox(height: 20),

                // Description
                Text('Description', style: AppText.semi(15)),
                const SizedBox(height: 6),
                Text(p.description, style: AppText.body(14)),
                const SizedBox(height: 20),

                // Seller Info
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(children: [
                    CircleAvatar(
                      radius: 24,
                      backgroundColor: AppColors.primary,
                      child: Text(
                        p.sellerName.isNotEmpty ? p.sellerName[0].toUpperCase() : 'S',
                        style: AppText.semi(18, color: Colors.white)),
                    ),
                    const SizedBox(width: 12),
                    Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(p.sellerName, style: AppText.semi(14)),
                      Text('Seller', style: AppText.body(12)),
                    ]),
                  ]),
                ),
                const SizedBox(height: 28),

                // Action Buttons
                if (!isOwner && p.status == 'approved') ...[
                  Row(children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        icon: const Icon(Icons.chat_bubble_outline, size: 18),
                        label: const Text('Chat Seller'),
                        onPressed: _openChat,
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14)),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: GradientButton(
                        label: 'Buy Now',
                        icon: Icons.shopping_bag_outlined,
                        onPressed: _buyNow,
                        loading: _buying,
                      ),
                    ),
                  ]),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.add_shopping_cart_outlined, size: 18),
                      label: const Text('Add to Cart'),
                      onPressed: () {
                        _state.addToCart(p);
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                          content: Text('${p.title} added to cart'),
                          behavior: SnackBarBehavior.floating,
                          backgroundColor: AppColors.success));
                      },
                    ),
                  ),
                ] else if (isOwner)
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.primaryLight,
                      borderRadius: BorderRadius.circular(14)),
                    child: Row(children: [
                      const Icon(Icons.info_outline, color: AppColors.primary),
                      const SizedBox(width: 8),
                      Text('This is your listing',
                        style: AppText.semi(13, color: AppColors.primary)),
                    ]),
                  ),
              ]),
            ),
          ),
        ),
      ]),
    );
  }

  Widget _chip(String label, Color color) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
    decoration: BoxDecoration(
      color: color.withOpacity(0.12),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: color.withOpacity(0.3)),
    ),
    child: Text(label, style: AppText.semi(12, color: color)),
  );
}
