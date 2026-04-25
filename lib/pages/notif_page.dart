import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../controllers/notif_controller.dart';

class NotifPage extends StatelessWidget {
  final NotifController? controller;

  const NotifPage({super.key, this.controller});

  static const Color _primary = Color(0xFF8B0000);
  static const Color _bg = Color(0xFFF6F6F8);

  @override
  Widget build(BuildContext context) {
    final money = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );
    final dateFmt = DateFormat('dd MMM yyyy, HH:mm', 'id_ID');
    final NotifController notifController =
        controller ??
        (Get.isRegistered<NotifController>()
            ? Get.find<NotifController>()
            : Get.put(NotifController()));

    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        title: const Text('Notifikasi'),
        backgroundColor: _primary,
        foregroundColor: Colors.white,
      ),
      body: Obx(() {
        if (notifController.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        final err = notifController.errorMessage.value;
        if (err != null && notifController.orders.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(err, textAlign: TextAlign.center),
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: notifController.refresh,
          child: notifController.orders.isEmpty
              ? ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(14),
                  children: const [_EmptyCard()],
                )
              : ListView.builder(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(14),
                  itemCount:
                      notifController.orders.length +
                      (notifController.fcmInbox.isEmpty
                          ? 0
                          : (1 + notifController.fcmInbox.length)),
                  itemBuilder: (context, i) {
                    final orderLen = notifController.orders.length;

                    // 1) Bagian notif pesanan (Supabase payment_history)
                    if (i < orderLen) {
                      final o = notifController.orders[i];

                      final title = 'Status: ${o.status}';
                      final subtitle =
                          '${o.foodOrdered}\n${money.format(o.cost)} • ${o.paymentMethod}\n${dateFmt.format(o.paidWhen.toLocal())}'
                          '${(o.address != null && o.address!.trim().isNotEmpty) ? '\nAlamat: ${o.address}' : ''}';

                      return _notifCard(
                        title: title,
                        subtitle: subtitle,
                        icon: Icons.receipt_long_rounded,
                      );
                    }

                    // 2) Bagian inbox FCM (dibawah notif pesanan)
                    if (notifController.fcmInbox.isNotEmpty) {
                      final idx = i - orderLen;

                      // header section
                      if (idx == 0) {
                        return const _SectionHeader(
                          title: 'Notifikasi lainnya',
                        );
                      }

                      final n = notifController.fcmInbox[idx - 1];
                      final subtitle = [
                        if (n.body.trim().isNotEmpty) n.body.trim(),
                        dateFmt.format(n.receivedAt.toLocal()),
                      ].join('\n');

                      return _notifCard(
                        title: n.title,
                        subtitle: subtitle,
                        icon: Icons.notifications_rounded,
                      );
                    }

                    return const SizedBox.shrink();
                  },
                ),
        );
      }),
    );
  }

  Widget _notifCard({
    required String title,
    required String subtitle,
    required IconData icon,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 44,
            width: 44,
            decoration: BoxDecoration(
              color: const Color(0xFFF3F4F6),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: const Color(0xFF6B7280)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 15,
                    color: Color(0xFF111827),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: Color(0xFF6B7280),
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyCard extends StatelessWidget {
  const _EmptyCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: const [
          BoxShadow(
            blurRadius: 18,
            offset: Offset(0, 10),
            color: Color(0x14000000),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            height: 54,
            width: 54,
            decoration: BoxDecoration(
              color: const Color(0xFFF3F4F6),
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Icon(
              Icons.notifications_off_rounded,
              color: Color(0xFF6B7280),
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Belum ada notifikasi.',
            style: TextStyle(
              fontWeight: FontWeight.w900,
              fontSize: 16,
              color: Color(0xFF111827),
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Tarik ke bawah untuk refresh.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Color(0xFF6B7280), height: 1.35),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 6, bottom: 10, left: 6, right: 6),
      child: Text(
        title,
        style: const TextStyle(
          fontWeight: FontWeight.w900,
          fontSize: 13,
          color: Color(0xFF6B7280),
        ),
      ),
    );
  }
}
