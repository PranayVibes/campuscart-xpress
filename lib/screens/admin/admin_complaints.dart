// lib/screens/admin/admin_complaints.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../providers/app_state.dart';
import '../../utils/app_theme.dart';
import '../../widgets/widgets.dart';
import '../../models/models.dart';

class AdminComplaintsScreen extends StatelessWidget {
  const AdminComplaintsScreen({super.key});

  void _reply(BuildContext context, ComplaintModel complaint) {
    final ctrl = TextEditingController(text: complaint.adminReply);
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20)),
        title: Text('Reply to: ${complaint.subject}',
            style: AppText.semi(15)),
        content: TextField(
          controller: ctrl,
          maxLines: 4,
          decoration: const InputDecoration(
            hintText: 'Type your reply...',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              final reply = ctrl.text.trim();
              if (reply.isEmpty) return;
              try {
                await FirebaseFirestore.instance
                    .collection('complaints')
                    .doc(complaint.id)
                    .update({
                  'adminReply': reply,
                  'status': 'resolved',
                });
                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Reply sent!'),
                      backgroundColor: AppColors.success));
                }
              } catch (e) {
                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                    content: Text('Failed: $e'),
                    backgroundColor: AppColors.error));
                }
              }
            },
            child: const Text('Send Reply'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<ComplaintModel>>(
      stream: AppState().complaintsStream,
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting &&
            snap.data == null) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.primary));
        }

        final all      = snap.data ?? [];
        final open     = all.where((c) => c.status == 'open').toList();
        final resolved = all.where((c) => c.status != 'open').toList();
        final sorted   = [...open, ...resolved];

        if (sorted.isEmpty) {
          return const EmptyState(
            emoji: '🛡️',
            title: 'No Complaints',
            subtitle: 'All clear — no support tickets yet');
        }

        return Column(
          children: [
            // Summary strip
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                  horizontal: 16, vertical: 10),
              color: AppColors.primaryLight,
              child: Row(children: [
                const Text('🚨', style: TextStyle(fontSize: 18)),
                const SizedBox(width: 8),
                Text(
                  '${open.length} open · ${resolved.length} resolved',
                  style: AppText.semi(14, color: AppColors.primary)),
              ]),
            ),

            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: sorted.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (_, i) {
                  final c      = sorted[i];
                  final isOpen = c.status == 'open';

                  return Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isOpen
                            ? AppColors.warning.withOpacity(0.3)
                            : AppColors.divider)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(children: [
                                Expanded(
                                  child: Text(c.subject,
                                      style: AppText.semi(14),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis)),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: isOpen
                                        ? AppColors.warning.withOpacity(0.1)
                                        : AppColors.success.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(20)),
                                  child: Text(
                                    c.status[0].toUpperCase() +
                                        c.status.substring(1),
                                    style: AppText.semi(11,
                                        color: isOpen
                                            ? AppColors.warning
                                            : AppColors.success))),
                              ]),
                              const SizedBox(height: 6),
                              Row(children: [
                                const Icon(Icons.person_outline,
                                    size: 14,
                                    color: AppColors.textSub),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(c.fromUserName,
                                      style: AppText.body(12),
                                      overflow: TextOverflow.ellipsis)),
                                Text(
                                  DateFormat('dd MMM yy')
                                      .format(c.createdAt),
                                  style: AppText.body(11)),
                              ]),
                              const SizedBox(height: 8),
                              Text(c.description,
                                  style: AppText.body(13),
                                  maxLines: 3,
                                  overflow: TextOverflow.ellipsis),
                              if (c.adminReply.isNotEmpty) ...[
                                const Divider(height: 14),
                                Row(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    const Text('⭐ ',
                                        style: TextStyle(fontSize: 14)),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text('Your reply:',
                                              style: AppText.semi(11,
                                                  color: AppColors.primary)),
                                          Text(c.adminReply,
                                              style: AppText.body(12)),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                        ),
                        const Divider(height: 1),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 8),
                          child: GestureDetector(
                            onTap: () => _reply(context, c),
                            child: Container(
                              width: double.infinity,
                              padding:
                                  const EdgeInsets.symmetric(vertical: 9),
                              decoration: BoxDecoration(
                                color: AppColors.primaryLight,
                                borderRadius: BorderRadius.circular(10)),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(Icons.reply,
                                      color: AppColors.primary, size: 16),
                                  const SizedBox(width: 6),
                                  Text(
                                    c.adminReply.isEmpty
                                        ? 'Reply'
                                        : 'Edit Reply',
                                    style: AppText.semi(13,
                                        color: AppColors.primary)),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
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
