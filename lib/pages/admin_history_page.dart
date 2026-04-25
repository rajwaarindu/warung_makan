import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../controllers/admin_history_controller.dart';
import '../models/admin_history_model.dart';

class AdminHistoryPage extends StatefulWidget {
  final AdminHistoryController? controller;

  const AdminHistoryPage({super.key, this.controller});

  @override
  State<AdminHistoryPage> createState() => _AdminHistoryPageState();
}

class _AdminHistoryPageState extends State<AdminHistoryPage> {
  static const Color _primary = Color(0xFF8B0000);

  late final AdminHistoryController controller;

  @override
  void initState() {
    super.initState();
    controller = widget.controller ?? Get.put(AdminHistoryController());
  }

  @override
  Widget build(BuildContext context) {
    final money = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );

    return Obx(() {
      if (controller.isLoading.value) {
        return const Center(child: CircularProgressIndicator());
      }

      final err = controller.errorMessage.value;
      if (err != null && controller.orders.isEmpty) {
        return Center(
          child: Text(err, style: const TextStyle(color: Colors.red)),
        );
      }

      if (controller.orders.isEmpty) {
        return RefreshIndicator(
          onRefresh: controller.fetchOrders,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
            children: [
              Container(
                padding: const EdgeInsets.all(18),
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
                child: Column(
                  children: const [
                    Icon(
                      Icons.receipt_long,
                      size: 46,
                      color: Color(0xFF6B7280),
                    ),
                    SizedBox(height: 10),
                    Text(
                      'Belum ada pesanan',
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 16,
                      ),
                    ),
                    SizedBox(height: 6),
                    Text(
                      'Tarik ke bawah untuk refresh.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Color(0xFF6B7280)),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      }

      return RefreshIndicator(
        onRefresh: controller.fetchOrders,
        child: ListView.separated(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          itemCount: controller.orders.length,
          separatorBuilder: (_, __) => const SizedBox(height: 10),
          itemBuilder: (context, i) {
            final o = controller.orders[i];
            return _OrderCard(
              order: o,
              money: money,
              statuses: controller.statuses,
              onChangeStatus: (status) async {
                final ok = await controller.updateStatus(
                  uuid: o.uuid,
                  status: status,
                );
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      ok ? 'Status diperbarui' : 'Gagal memperbarui status',
                    ),
                    backgroundColor: ok ? Colors.green : Colors.redAccent,
                    behavior: SnackBarBehavior.floating,
                    margin: const EdgeInsets.all(16),
                  ),
                );
              },
            );
          },
        ),
      );
    });
  }
}

class _OrderCard extends StatelessWidget {
  static const Color _primary = Color(0xFF8B0000);

  final AdminOrder order;
  final NumberFormat money;
  final List<String> statuses;
  final Future<void> Function(String status) onChangeStatus;

  const _OrderCard({
    required this.order,
    required this.money,
    required this.statuses,
    required this.onChangeStatus,
  });

  Color _chipColor(String status) {
    if (status == 'pesanan diterima') return const Color(0xFF2563EB);
    if (status == 'pesanan dimasak') return const Color(0xFFF59E0B);
    if (status == 'pesanan selesai') return const Color(0xFF16A34A);
    return const Color(0xFF6B7280);
  }

  @override
  Widget build(BuildContext context) {
    final dt = DateFormat(
      'dd MMM yyyy • HH:mm',
      'id_ID',
    ).format(order.paidWhen.toLocal());

    return Container(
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
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    order.username.isEmpty ? 'Pelanggan' : order.username,
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 15,
                      color: Color(0xFF111827),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: _chipColor(order.status).withOpacity(0.12),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: _chipColor(order.status).withOpacity(0.28),
                    ),
                  ),
                  child: Text(
                    order.status,
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 12,
                      color: _chipColor(order.status),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              dt,
              style: const TextStyle(color: Color(0xFF6B7280), fontSize: 12),
            ),
            const SizedBox(height: 10),
            Text(
              order.foodOrdered,
              style: const TextStyle(
                color: Color(0xFF111827),
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Text(
                    money.format(order.cost),
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      color: _primary,
                      fontSize: 14,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF3F4F6),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    order.paymentMethod,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 12,
                      color: Color(0xFF111827),
                    ),
                  ),
                ),
              ],
            ),
            if (order.address != null && order.address!.trim().isNotEmpty) ...[
              const SizedBox(height: 10),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.place, size: 16, color: Color(0xFF6B7280)),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      order.address!.trim(),
                      style: const TextStyle(
                        color: Color(0xFF6B7280),
                        height: 1.25,
                      ),
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(
                  Icons.swap_horiz,
                  size: 18,
                  color: Color(0xFF6B7280),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF9FAFB),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0x11000000)),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: statuses.contains(order.status)
                            ? order.status
                            : statuses.first,
                        isExpanded: true,
                        borderRadius: BorderRadius.circular(14),
                        items: statuses
                            .map(
                              (s) => DropdownMenuItem<String>(
                                value: s,
                                child: Text(
                                  s,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (v) {
                          if (v == null || v == order.status) return;
                          onChangeStatus(v);
                        },
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              order.email,
              style: const TextStyle(color: Color(0xFF6B7280), fontSize: 12),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
