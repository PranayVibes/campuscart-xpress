// lib/providers/app_state.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import '../models/models.dart';

class AdminStats {
  final List<ProductModel>   products;
  final List<OrderModel>     orders;
  final List<UserModel>      users;
  final List<ComplaintModel> complaints;

  const AdminStats({
    this.products   = const [],
    this.orders     = const [],
    this.users      = const [],
    this.complaints = const [],
  });

  AdminStats copyWith({
    List<ProductModel>?   products,
    List<OrderModel>?     orders,
    List<UserModel>?      users,
    List<ComplaintModel>? complaints,
  }) => AdminStats(
    products:   products   ?? this.products,
    orders:     orders     ?? this.orders,
    users:      users      ?? this.users,
    complaints: complaints ?? this.complaints,
  );
}

class AppState extends ChangeNotifier {
  static final AppState _instance = AppState._();
  factory AppState() => _instance;
  AppState._();

  UserModel? currentUser;
  bool get isLoggedIn => currentUser != null;
  bool get isAdmin    => currentUser?.isAdmin == true;

  final List<CartItem> cart = [];
  int get cartCount => cart.fold(0, (sum, c) => sum + c.quantity);

  final _db = FirebaseFirestore.instance;

  // ── Auth ────────────────────────────────────────────────────
  void setAdminUser() {
    currentUser = UserModel(
      id: 'ADMIN_001',
      name: 'Admin',
      email: 'admin@campuscart.admin',
      isAdmin: true,
    );
    notifyListeners();
  }

  void setFirebaseUser(String uid, Map<String, dynamic> data) {
    currentUser = UserModel(
      id:            uid,
      name:          data['name']          ?? '',
      email:         data['email']         ?? '',
      phone:         data['phone']         ?? '',
      collegeName:   data['collegeName']   ?? '',
      department:    data['department']    ?? '',
      year:          data['year']          ?? '',
      photoUrl:      data['photoUrl']      ?? '',
      isBlocked:     data['isBlocked']     ?? false,
      totalOrders:   data['totalOrders']   ?? 0,
      totalListings: data['totalListings'] ?? 0,
    );
    notifyListeners();
  }

  void updateCurrentUser(UserModel updated) {
    currentUser = updated;
    notifyListeners();
  }

  Future<void> logout() async {
    await FirebaseAuth.instance.signOut();
    currentUser = null;
    cart.clear();
    notifyListeners();
  }

  // ── Cart ────────────────────────────────────────────────────
  void addToCart(ProductModel product) {
    final idx = cart.indexWhere((c) => c.product.id == product.id);
    if (idx >= 0) {
      cart[idx].quantity++;
    } else {
      cart.add(CartItem(product: product));
    }
    notifyListeners();
  }

  void removeFromCart(String productId) {
    cart.removeWhere((c) => c.product.id == productId);
    notifyListeners();
  }

  void updateQuantity(String productId, int qty) {
    final idx = cart.indexWhere((c) => c.product.id == productId);
    if (idx >= 0) {
      if (qty <= 0) {
        cart.removeAt(idx);
      } else {
        cart[idx].quantity = qty;
      }
      notifyListeners();
    }
  }

  void clearCart() {
    cart.clear();
    notifyListeners();
  }

  double get cartTotal => cart.fold(0.0, (s, c) => s + c.total);

  // ── Helper: safe stream that returns empty list on error ────
  Stream<List<T>> _safeStream<T>(
    Stream<List<T>> source,
    String label,
  ) =>
      source.handleError((e) {
        debugPrint('[$label] Stream error: $e');
      });

  // ── Product Streams ─────────────────────────────────────────
  Stream<List<ProductModel>> get approvedProductsStream => _safeStream(
    _db
        .collection('products')
        .where('status', isEqualTo: 'approved')
        .snapshots()
        .map((s) => s.docs.map(ProductModel.fromFirestore).toList()),
    'approvedProducts',
  );

  Stream<List<ProductModel>> get allProductsStream => _safeStream(
    _db
        .collection('products')
        .snapshots()
        .map((s) => s.docs.map(ProductModel.fromFirestore).toList()),
    'allProducts',
  );

  Stream<List<ProductModel>> myListingsStream(String uid) => _safeStream(
    _db
        .collection('products')
        .where('sellerId', isEqualTo: uid)
        .snapshots()
        .map((s) => s.docs.map(ProductModel.fromFirestore).toList()),
    'myListings',
  );

  // ── Order Streams ───────────────────────────────────────────
  Stream<List<OrderModel>> myPurchasesStream(String uid) => _safeStream(
    _db
        .collection('orders')
        .where('buyerId', isEqualTo: uid)
        .snapshots()
        .map((s) => s.docs.map(OrderModel.fromFirestore).toList()),
    'myPurchases',
  );

  Stream<List<OrderModel>> mySalesStream(String uid) => _safeStream(
    _db
        .collection('orders')
        .where('sellerId', isEqualTo: uid)
        .snapshots()
        .map((s) => s.docs.map(OrderModel.fromFirestore).toList()),
    'mySales',
  );

  Stream<List<OrderModel>> get allOrdersStream => _safeStream(
    _db
        .collection('orders')
        .snapshots()
        .map((s) => s.docs.map(OrderModel.fromFirestore).toList()),
    'allOrders',
  );

  // ── Chat Streams ────────────────────────────────────────────
  Stream<List<ChatRoom>> myChatRoomsStream(String uid) => _safeStream(
    _db
        .collection('chats')
        .where('participants', arrayContains: uid)
        .snapshots()
        .map((s) => s.docs.map(ChatRoom.fromFirestore).toList()),
    'chatRooms',
  );

  Stream<List<ChatMessage>> chatMessagesStream(String roomId) => _safeStream(
    _db
        .collection('chats')
        .doc(roomId)
        .collection('messages')
        .orderBy('sentAt', descending: false)
        .snapshots()
        .map((s) => s.docs.map(ChatMessage.fromFirestore).toList()),
    'chatMessages',
  );

  // ── Complaint Streams ───────────────────────────────────────
  Stream<List<ComplaintModel>> get complaintsStream => _safeStream(
    _db
        .collection('complaints')
        .snapshots()
        .map((s) => s.docs.map(ComplaintModel.fromFirestore).toList()),
    'complaints',
  );

  Stream<List<ComplaintModel>> myComplaintsStream(String uid) => _safeStream(
    _db
        .collection('complaints')
        .where('fromUserId', isEqualTo: uid)
        .snapshots()
        .map((s) => s.docs.map(ComplaintModel.fromFirestore).toList()),
    'myComplaints',
  );

  // ── User Stream ─────────────────────────────────────────────
  Stream<List<UserModel>> get allUsersStream => _safeStream(
    _db
        .collection('users')
        .snapshots()
        .map((s) => s.docs.map(UserModel.fromFirestore).toList()),
    'allUsers',
  );

  // ── Admin combined stream ───────────────────────────────────
  Stream<AdminStats> get adminStatsStream {
    return _db.collection('products').snapshots().asyncMap((productSnap) async {
      try {
        final products = productSnap.docs
            .map(ProductModel.fromFirestore)
            .toList();

        final results = await Future.wait([
          _db.collection('orders').get(),
          _db.collection('users').get(),
          _db.collection('complaints').get(),
        ]);

        return AdminStats(
          products:   products,
          orders:     results[0].docs.map(OrderModel.fromFirestore).toList(),
          users:      results[1].docs.map(UserModel.fromFirestore).toList(),
          complaints: results[2].docs.map(ComplaintModel.fromFirestore).toList(),
        );
      } catch (e) {
        debugPrint('[adminStatsStream] Error: $e');
        return const AdminStats();
      }
    });
  }
}
