// lib/models/models.dart
import 'package:cloud_firestore/cloud_firestore.dart';

// ── Product ────────────────────────────────────────────────────
class ProductModel {
  final String id;
  String title;
  String description;
  double price;
  String category;
  String imageUrl;
  String sellerId;
  String sellerName;
  String condition;
  String status; // pending | approved | rejected
  final DateTime createdAt;

  ProductModel({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    required this.category,
    this.imageUrl = '',
    required this.sellerId,
    required this.sellerName,
    this.condition = 'Good',
    this.status = 'pending',
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  factory ProductModel.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return ProductModel(
      id:          doc.id,
      title:       d['title']       ?? '',
      description: d['description'] ?? '',
      price:       (d['price'] ?? 0).toDouble(),
      category:    d['category']    ?? '',
      imageUrl:    d['imageUrl']    ?? '',
      sellerId:    d['sellerId']    ?? '',
      sellerName:  d['sellerName']  ?? '',
      condition:   d['condition']   ?? 'Good',
      status:      d['status']      ?? 'pending',
      createdAt: d['createdAt'] != null
          ? (d['createdAt'] is Timestamp
              ? (d['createdAt'] as Timestamp).toDate()
              : DateTime.tryParse(d['createdAt'].toString()) ?? DateTime.now())
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() => {
    'title':       title,
    'description': description,
    'price':       price,
    'category':    category,
    'imageUrl':    imageUrl,
    'sellerId':    sellerId,
    'sellerName':  sellerName,
    'condition':   condition,
    'status':      status,
    'createdAt':   createdAt.toIso8601String(),
  };
}

// ── User ───────────────────────────────────────────────────────
class UserModel {
  final String id;
  String name, email, phone, collegeName, department, year, photoUrl;
  bool isBlocked, isAdmin;
  final DateTime joinedAt;
  int totalOrders, totalListings;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.phone = '',
    this.collegeName = '',
    this.department = '',
    this.year = '',
    this.photoUrl = '',
    this.isBlocked = false,
    this.isAdmin = false,
    DateTime? joinedAt,
    this.totalOrders = 0,
    this.totalListings = 0,
  }) : joinedAt = joinedAt ?? DateTime.now();

  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return UserModel(
      id:           doc.id,
      name:         d['name']         ?? '',
      email:        d['email']        ?? '',
      phone:        d['phone']        ?? '',
      collegeName:  d['collegeName']  ?? '',
      department:   d['department']   ?? '',
      year:         d['year']         ?? '',
      photoUrl:     d['photoUrl']     ?? '',
      isBlocked:    d['isBlocked']    ?? false,
      totalOrders:  d['totalOrders']  ?? 0,
      totalListings:d['totalListings']?? 0,
      joinedAt: d['joinedAt'] != null
          ? (d['joinedAt'] is Timestamp
              ? (d['joinedAt'] as Timestamp).toDate()
              : DateTime.tryParse(d['joinedAt'].toString()) ?? DateTime.now())
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() => {
    'name':          name,
    'email':         email,
    'phone':         phone,
    'collegeName':   collegeName,
    'department':    department,
    'year':          year,
    'photoUrl':      photoUrl,
    'isBlocked':     isBlocked,
    'totalOrders':   totalOrders,
    'totalListings': totalListings,
    'joinedAt':      joinedAt.toIso8601String(),
  };
}

// ── Order ──────────────────────────────────────────────────────
class OrderModel {
  final String id;
  final String orderId;
  final String productId, productName, productImage;
  final double amount;
  String status; // Pending | Shipped | Delivered
  final String buyerId, buyerName, sellerId, sellerName;
  final DateTime date;
  final DateTime? estimatedDelivery;

  OrderModel({
    required this.id,
    required this.orderId,
    required this.productId,
    required this.productName,
    this.productImage = '',
    required this.amount,
    required this.status,
    required this.buyerId,
    required this.buyerName,
    required this.sellerId,
    required this.sellerName,
    DateTime? date,
    this.estimatedDelivery,
  }) : date = date ?? DateTime.now();

  factory OrderModel.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return OrderModel(
      id:           doc.id,
      orderId:      d['orderId']      ?? doc.id,
      productId:    d['productId']    ?? '',
      productName:  d['productName']  ?? '',
      productImage: d['productImage'] ?? '',
      amount:       (d['amount']      ?? 0).toDouble(),
      status:       d['status']       ?? 'Pending',
      buyerId:      d['buyerId']      ?? '',
      buyerName:    d['buyerName']    ?? '',
      sellerId:     d['sellerId']     ?? '',
      sellerName:   d['sellerName']   ?? '',
      date: d['createdAt'] != null
          ? (d['createdAt'] is Timestamp
              ? (d['createdAt'] as Timestamp).toDate()
              : DateTime.tryParse(d['createdAt'].toString()) ?? DateTime.now())
          : DateTime.now(),
      estimatedDelivery: d['estimatedDelivery'] != null
          ? (d['estimatedDelivery'] is Timestamp
              ? (d['estimatedDelivery'] as Timestamp).toDate()
              : DateTime.tryParse(d['estimatedDelivery'].toString()))
          : null,
    );
  }

  Map<String, dynamic> toMap() => {
    'orderId':             orderId,
    'productId':           productId,
    'productName':         productName,
    'productImage':        productImage,
    'amount':              amount,
    'status':              status,
    'buyerId':             buyerId,
    'buyerName':           buyerName,
    'sellerId':            sellerId,
    'sellerName':          sellerName,
    'createdAt':           date.toIso8601String(),
    'estimatedDelivery':   estimatedDelivery?.toIso8601String(),
  };
}

// ── Cart Item ──────────────────────────────────────────────────
class CartItem {
  final ProductModel product;
  int quantity;
  CartItem({required this.product, this.quantity = 1});
  double get total => product.price * quantity;
}

// ── Chat Message ───────────────────────────────────────────────
class ChatMessage {
  final String id, senderId, senderName, text;
  final DateTime sentAt;

  ChatMessage({
    required this.id,
    required this.senderId,
    required this.senderName,
    required this.text,
    DateTime? sentAt,
  }) : sentAt = sentAt ?? DateTime.now();

  factory ChatMessage.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return ChatMessage(
      id:         doc.id,
      senderId:   d['senderId']   ?? '',
      senderName: d['senderName'] ?? '',
      text:       d['text']       ?? '',
      sentAt: d['sentAt'] != null
          ? (d['sentAt'] is Timestamp
              ? (d['sentAt'] as Timestamp).toDate()
              : DateTime.tryParse(d['sentAt'].toString()) ?? DateTime.now())
          : DateTime.now(),
    );
  }
}

class ChatRoom {
  final String id, productId, productName,
      buyerId, buyerName, sellerId, sellerName;

  ChatRoom({
    required this.id,
    required this.productId,
    required this.productName,
    required this.buyerId,
    required this.buyerName,
    required this.sellerId,
    required this.sellerName,
  });

  factory ChatRoom.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return ChatRoom(
      id:          doc.id,
      productId:   d['productId']   ?? '',
      productName: d['productName'] ?? '',
      buyerId:     d['buyerId']     ?? '',
      buyerName:   d['buyerName']   ?? '',
      sellerId:    d['sellerId']    ?? '',
      sellerName:  d['sellerName']  ?? '',
    );
  }
}

// ── Complaint ──────────────────────────────────────────────────
class ComplaintModel {
  final String id, fromUserId, fromUserName, subject, description;
  String status, adminReply;
  final DateTime createdAt;

  ComplaintModel({
    required this.id,
    required this.fromUserId,
    required this.fromUserName,
    required this.subject,
    required this.description,
    this.status = 'open',
    this.adminReply = '',
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  factory ComplaintModel.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return ComplaintModel(
      id:           doc.id,
      fromUserId:   d['fromUserId']   ?? '',
      fromUserName: d['fromUserName'] ?? '',
      subject:      d['subject']      ?? '',
      description:  d['description']  ?? '',
      status:       d['status']       ?? 'open',
      adminReply:   d['adminReply']   ?? '',
      createdAt: d['createdAt'] != null
          ? (d['createdAt'] is Timestamp
              ? (d['createdAt'] as Timestamp).toDate()
              : DateTime.tryParse(d['createdAt'].toString()) ?? DateTime.now())
          : DateTime.now(),
    );
  }
}
