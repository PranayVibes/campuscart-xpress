// lib/screens/admin/admin_users.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../providers/app_state.dart';
import '../../utils/app_theme.dart';
import '../../widgets/widgets.dart';
import '../../models/models.dart';

class AdminUsersScreen extends StatelessWidget {
  const AdminUsersScreen({super.key});

  Future<void> _toggleBlock(BuildContext context, UserModel user) async {
    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.id)
          .update({'isBlocked': !user.isBlocked});
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content:
              Text(user.isBlocked ? 'User unblocked' : 'User blocked'),
          backgroundColor:
              user.isBlocked ? AppColors.success : AppColors.warning,
        ));
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Failed: $e'),
          backgroundColor: AppColors.error,
        ));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<UserModel>>(
      stream: AppState().allUsersStream,
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting &&
            snap.data == null) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.primary));
        }

        final users = snap.data ?? [];

        if (users.isEmpty) {
          return const EmptyState(
            emoji: '👥',
            title: 'No Users Yet',
            subtitle: 'Registered users will appear here');
        }

        return Column(
          children: [
            // Summary strip
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              color: AppColors.primaryLight,
              child: Row(children: [
                const Text('👥', style: TextStyle(fontSize: 18)),
                const SizedBox(width: 8),
                Text('${users.length} registered users',
                    style: AppText.semi(14, color: AppColors.primary)),
              ]),
            ),

            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: users.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (_, i) {
                  final u = users[i];
                  return Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: u.isBlocked
                            ? AppColors.error.withOpacity(0.3)
                            : AppColors.divider),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withOpacity(0.04),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(children: [
                      CircleAvatar(
                        radius: 22,
                        backgroundColor: AppColors.primary,
                        child: Text(
                          u.name.isNotEmpty
                              ? u.name[0].toUpperCase()
                              : 'U',
                          style: AppText.semi(16, color: Colors.white))),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(children: [
                              Flexible(
                                child: Text(u.name,
                                    style: AppText.semi(13),
                                    overflow: TextOverflow.ellipsis)),
                              if (u.isBlocked) ...[
                                const SizedBox(width: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 7, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: AppColors.error.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(10)),
                                  child: Text('Blocked',
                                      style: AppText.semi(9,
                                          color: AppColors.error))),
                              ],
                            ]),
                            Text(u.email,
                                style: AppText.body(11),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis),
                            if (u.department.isNotEmpty)
                              Text(u.department, style: AppText.body(11)),
                            Text(
                              'Joined ${DateFormat('MMM yyyy').format(u.joinedAt)}',
                              style: AppText.body(10)),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('Orders', style: AppText.body(9)),
                          Text('${u.totalOrders}',
                              style: AppText.semi(14,
                                  color: AppColors.primary)),
                          const SizedBox(height: 8),
                          GestureDetector(
                            onTap: () => _toggleBlock(context, u),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 5),
                              decoration: BoxDecoration(
                                color: u.isBlocked
                                    ? AppColors.success.withOpacity(0.1)
                                    : AppColors.error.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(10)),
                              child: Text(
                                u.isBlocked ? 'Unblock' : 'Block',
                                style: AppText.semi(11,
                                    color: u.isBlocked
                                        ? AppColors.success
                                        : AppColors.error)),
                            ),
                          ),
                        ],
                      ),
                    ]),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}
