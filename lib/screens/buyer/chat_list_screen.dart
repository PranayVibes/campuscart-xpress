// lib/screens/buyer/chat_list_screen.dart
import 'package:flutter/material.dart';
import '../../providers/app_state.dart';
import '../../utils/app_theme.dart';
import '../../widgets/widgets.dart';
import '../../models/models.dart';
import 'chat_screen.dart';

class ChatListScreen extends StatelessWidget {
  const ChatListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppState();
    final user  = state.currentUser;
    if (user == null) return const Scaffold(body: Center(child: CircularProgressIndicator()));

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        flexibleSpace: Container(
          decoration: const BoxDecoration(gradient: AppColors.gradHeader)),
        title: const Text('Chats'),
      ),
      body: StreamBuilder<List<ChatRoom>>(
        stream: state.myChatRoomsStream(user.id),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: AppColors.primary));
          }
          final rooms = snap.data ?? [];
          if (rooms.isEmpty) {
            return const EmptyState(
              emoji: '💬', title: 'No Chats Yet',
              subtitle: 'Browse products and contact sellers to start chatting');
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: rooms.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (_, i) {
              final room = rooms[i];
              final isBuyer   = room.buyerId == user.id;
              final otherName = isBuyer ? room.sellerName : room.buyerName;
              return GestureDetector(
                onTap: () => Navigator.push(context, MaterialPageRoute(
                  builder: (_) => ChatScreen(
                    roomId: room.id,
                    otherName: otherName,
                    productName: room.productName))),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.divider),
                    boxShadow: [BoxShadow(
                      color: AppColors.primary.withOpacity(0.05),
                      blurRadius: 8, offset: const Offset(0, 2))]),
                  child: Row(children: [
                    CircleAvatar(
                      radius: 24,
                      backgroundColor: AppColors.primary,
                      child: Text(
                        otherName.isNotEmpty ? otherName[0].toUpperCase() : '?',
                        style: AppText.semi(18, color: Colors.white))),
                    const SizedBox(width: 12),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(otherName, style: AppText.semi(14)),
                      Text('Re: ${room.productName}', style: AppText.body(12),
                        maxLines: 1, overflow: TextOverflow.ellipsis),
                    ])),
                    const Icon(Icons.chevron_right, color: AppColors.textHint),
                  ]),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
