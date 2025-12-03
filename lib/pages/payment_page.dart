import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../bindings/payment_binding.dart';
import '../bindings/profile_binding.dart';
import '../models/cart_model.dart';

class PaymentPage extends StatefulWidget {
  const PaymentPage({super.key});

  @override
  State<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends State<PaymentPage> {
  String? _selectedMethod;
  bool _isProcessing = false;

  Future<void> _handlePayment() async {
    final cart = Provider.of<CartModel>(context, listen: false);

    if (cart.items.isEmpty) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Keranjang kosong'),
          content: const Text('Tidak ada makanan yang dipesan.'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(ctx);
              },
              child: const Text('OK'),
            ),
          ],
        ),
      );
      return;
    }

    if (_selectedMethod == null) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Metode pembayaran'),
          content: const Text(
            'Silakan pilih metode pembayaran terlebih dahulu.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(ctx);
              },
              child: const Text('OK'),
            ),
          ],
        ),
      );
      return;
    }

    setState(() {
      _isProcessing = true;
    });

    try {
      final user = await ProfileBinding.controller.getCurrentUser();

      if (user == null) {
        if (!mounted) return;
        setState(() {
          _isProcessing = false;
        });
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('User tidak ditemukan'),
            content: const Text(
              'Silakan login kembali sebelum melakukan pembayaran.',
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(ctx);
                },
                child: const Text('OK'),
              ),
            ],
          ),
        );
        return;
      }

      final orderedItems = cart.items.map((f) => f.name).join(', ');
      final totalCost = cart.totalPrice;
      final method = _selectedMethod!;

      await PaymentBinding.controller.savePaymentHistory(
        username: user.username,
        email: user.email,
        orderedItems: orderedItems,
        cost: totalCost,
        paymentMethod: method,
      );

      cart.clearCart();

      if (!mounted) return;

      setState(() {
        _isProcessing = false;
      });

      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Pembayaran Berhasil'),
          content: const Text('Terima kasih! Pesanan Anda sedang diproses.'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(ctx);
                Navigator.pop(context);
                Navigator.pop(context);
              },
              child: const Text('OK'),
            ),
          ],
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isProcessing = false;
      });
      print("error saat menyimpan riwayat pembayaran: $e");
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Terjadi kesalahan'),
          content: const Text(
            'Gagal menyimpan riwayat pembayaran. Coba lagi nanti.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(ctx);
              },
              child: const Text('OK'),
            ),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pembayaran'),
        backgroundColor: const Color(0xFF8B0000),
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Metode Pembayaran',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            ListTile(
              leading: const Icon(
                Icons.account_balance_wallet,
                color: Color(0xFF8B0000),
              ),
              title: const Text('Transfer Bank'),
              trailing: _selectedMethod == 'Transfer Bank'
                  ? const Icon(Icons.check, color: Color(0xFF8B0000))
                  : null,
              onTap: () {
                setState(() {
                  _selectedMethod = 'Transfer Bank';
                });
              },
            ),
            ListTile(
              leading: const Icon(Icons.qr_code, color: Color(0xFF8B0000)),
              title: const Text('QRIS'),
              trailing: _selectedMethod == 'QRIS'
                  ? const Icon(Icons.check, color: Color(0xFF8B0000))
                  : null,
              onTap: () {
                setState(() {
                  _selectedMethod = 'QRIS';
                });
              },
            ),
            ListTile(
              leading: const Icon(Icons.money, color: Color(0xFF8B0000)),
              title: const Text('Tunai di Tempat'),
              trailing: _selectedMethod == 'Tunai di Tempat'
                  ? const Icon(Icons.check, color: Color(0xFF8B0000))
                  : null,
              onTap: () {
                setState(() {
                  _selectedMethod = 'Tunai di Tempat';
                });
              },
            ),
            const Spacer(),
            Center(
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF8B0000),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 50,
                    vertical: 14,
                  ),
                ),
                onPressed: _isProcessing ? null : _handlePayment,
                icon: _isProcessing
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.check_circle_outline),
                label: Text(_isProcessing ? 'Memproses...' : 'Bayar Sekarang'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
