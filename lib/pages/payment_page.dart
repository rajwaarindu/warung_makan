import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

import '../bindings/payment_binding.dart';
import '../bindings/profile_binding.dart';
import '../controllers/payment_controller.dart';
import '../controllers/profile_controller.dart';
import '../models/cart_model.dart';

class PaymentPage extends StatefulWidget {
  final PaymentController? paymentController;
  final ProfileController? profileController;
  final String? initialSelectedMethod;
  final LatLng? initialSelectedLatLng;
  final String? initialAddressText;
  final String? initialLocationSource;
  final String? initialGpsDebugInfo;
  final String? initialNetworkDebugInfo;
  final bool showMap;

  const PaymentPage({
    super.key,
    this.paymentController,
    this.profileController,
    this.initialSelectedMethod,
    this.initialSelectedLatLng,
    this.initialAddressText,
    this.initialLocationSource,
    this.initialGpsDebugInfo,
    this.initialNetworkDebugInfo,
    this.showMap = true,
  });

  @override
  State<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends State<PaymentPage> {
  String? _selectedMethod;
  bool _isProcessing = false;

  final MapController _mapController = MapController();
  LatLng? _selectedLatLng;
  String? _addressText;
  String? _locationSource; // 'GPS', 'Network', 'Manual'

  bool _isGettingLocation = false;
  String? _gpsDebugInfo;
  String? _networkDebugInfo;

  PaymentController get _paymentController =>
      widget.paymentController ?? PaymentBinding.controller;

  ProfileController get _profileController =>
      widget.profileController ?? ProfileBinding.controller;

  @override
  void initState() {
    super.initState();
    _selectedMethod = widget.initialSelectedMethod;
    _selectedLatLng = widget.initialSelectedLatLng;
    _addressText = widget.initialAddressText;
    _locationSource = widget.initialLocationSource;
    _gpsDebugInfo = widget.initialGpsDebugInfo;
    _networkDebugInfo = widget.initialNetworkDebugInfo;
  }

  @override
  void dispose() {
    // MapController tidak butuh dispose khusus di flutter_map v7,
    // tapi kalau suatu saat kamu menambahkan listener sendiri, letakkan di sini.
    super.dispose();
  }

  Future<bool> _ensureLocationPermission() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      if (!mounted) return false;
      await showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Lokasi nonaktif'),
          content: const Text(
            'Layanan lokasi tidak aktif. Aktifkan GPS atau lokasi jaringan di pengaturan.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('OK'),
            ),
          ],
        ),
      );
      return false;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return false;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      if (!mounted) return false;
      await showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Izin lokasi ditolak permanen'),
          content: const Text(
            'Aplikasi tidak dapat mengakses lokasi. '
            'Buka pengaturan sistem dan izinkan akses lokasi untuk aplikasi.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('OK'),
            ),
          ],
        ),
      );
      return false;
    }

    return true;
  }

  /// Ambil lokasi via GPS / Network.
  /// - Tidak mereset lokasi lama di awal (fallback kalau request gagal).
  /// - Update `_locationSource` untuk highlight tombol & spinner.
  Future<void> _getLocation({required bool useGps}) async {
    final hasPermission = await _ensureLocationPermission();
    if (!hasPermission) return;

    if (!mounted) return;
    setState(() {
      _isGettingLocation = true;
      _locationSource = useGps ? 'GPS' : 'Network';
    });

    try {
      final start = DateTime.now();

      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: useGps
            ? LocationAccuracy.bestForNavigation
            : LocationAccuracy.low,
        timeLimit: const Duration(seconds: 10),
      );

      final elapsedMs = DateTime.now().difference(start).inMilliseconds;
      final latLng = LatLng(position.latitude, position.longitude);

      if (!mounted) return;
      setState(() {
        _selectedLatLng = latLng;
        _addressText =
            'Lat: ${position.latitude.toStringAsFixed(6)}, '
            'Lng: ${position.longitude.toStringAsFixed(6)} '
            '(${useGps ? 'GPS' : 'Network'})';

        if (useGps) {
          _gpsDebugInfo =
              'Acc: ${position.accuracy.toStringAsFixed(1)} m, '
              'Time: ${elapsedMs} ms';
        } else {
          _networkDebugInfo =
              'Acc: ${position.accuracy.toStringAsFixed(1)} m, '
              'Time: ${elapsedMs} ms';
        }

        _isGettingLocation = false;
      });

      if (mounted) {
        _mapController.move(latLng, 16);
      }

      debugPrint(
        '[LOCATION][${useGps ? 'GPS' : 'Network'}] '
        'lat=${position.latitude}, lng=${position.longitude}, '
        'accuracy=${position.accuracy}, time=${elapsedMs}ms',
      );
    } catch (e) {
      // Kalau gagal, lokasi lama tetap dipertahankan sebagai fallback.
      if (!mounted) return;
      setState(() {
        _isGettingLocation = false;
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal mendapatkan lokasi: $e'),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  /// Reset lokasi ke kondisi "belum ada lokasi" tanpa menghapus debug info.
  void _resetLocation() {
    setState(() {
      _selectedLatLng = null;
      _addressText = null;
      _locationSource = null;
    });
  }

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

    if (_selectedLatLng == null || _addressText == null) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Alamat belum diisi'),
          content: const Text(
            'Silakan pilih alamat pengiriman dengan tombol lokasi '
            'atau dengan mengetuk peta.',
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
      final user = await _profileController.getCurrentUser();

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
      final address = _addressText!;

      await _paymentController.savePaymentHistory(
        username: user.username,
        email: user.email,
        orderedItems: orderedItems,
        cost: totalCost,
        paymentMethod: method,
        address: address,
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
      debugPrint("error saat menyimpan riwayat pembayaran: $e");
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
    final defaultCenter =
        _selectedLatLng ?? const LatLng(-6.1754, 106.8272); // Monas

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

            const SizedBox(height: 16),

            // Title "Alamat Pengiriman" + tombol Hapus lokasi (kalau ada lokasi)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Alamat Pengiriman',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                if (_selectedLatLng != null || _addressText != null)
                  TextButton.icon(
                    onPressed: _resetLocation,
                    icon: const Icon(Icons.clear, size: 16),
                    label: const Text(
                      'Hapus lokasi',
                      style: TextStyle(fontSize: 12),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),

            // Tombol GPS & Network – awalnya putih, yang aktif berwarna merah
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Color(0xFF8B0000)),
                      backgroundColor: _locationSource == 'GPS'
                          ? const Color(0xFF8B0000)
                          : Colors.white,
                      foregroundColor: _locationSource == 'GPS'
                          ? Colors.white
                          : const Color(0xFF8B0000),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                    ),
                    onPressed: _isGettingLocation
                        ? null
                        : () => _getLocation(useGps: true),
                    icon: _isGettingLocation && _locationSource == 'GPS'
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.gps_fixed),
                    label: const Text(
                      'Lokasi via GPS',
                      style: TextStyle(fontSize: 13),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Color(0xFF8B0000)),
                      backgroundColor: _locationSource == 'Network'
                          ? const Color(0xFF8B0000)
                          : Colors.white,
                      foregroundColor: _locationSource == 'Network'
                          ? Colors.white
                          : const Color(0xFF8B0000),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                    ),
                    onPressed: _isGettingLocation
                        ? null
                        : () => _getLocation(useGps: false),
                    icon: _isGettingLocation && _locationSource == 'Network'
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.wifi_tethering),
                    label: const Text(
                      'Lokasi via Network',
                      style: TextStyle(fontSize: 13),
                    ),
                  ),
                ),
              ],
            ),

            if (_gpsDebugInfo != null || _networkDebugInfo != null) ...[
              const SizedBox(height: 6),
              Text(
                'GPS: ${_gpsDebugInfo ?? '-'}',
                style: const TextStyle(fontSize: 11, color: Colors.grey),
              ),
              Text(
                'Network: ${_networkDebugInfo ?? '-'}',
                style: const TextStyle(fontSize: 11, color: Colors.grey),
              ),
            ],

            const SizedBox(height: 10),

            SizedBox(
              height: 200,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: widget.showMap
                    ? FlutterMap(
                        mapController: _mapController,
                        options: MapOptions(
                          initialCenter: defaultCenter,
                          initialZoom: _selectedLatLng != null ? 16 : 13,
                          onTap: (tapPosition, latLng) {
                            setState(() {
                              _selectedLatLng = latLng;
                              _locationSource = 'Manual';
                              _addressText =
                                  'Lat: ${latLng.latitude.toStringAsFixed(6)}, '
                                  'Lng: ${latLng.longitude.toStringAsFixed(6)} (Manual)';
                            });
                          },
                        ),
                        children: [
                          TileLayer(
                            urlTemplate:
                                'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                            userAgentPackageName: 'com.example.warung_makan',
                          ),
                          if (_selectedLatLng != null)
                            MarkerLayer(
                              markers: [
                                Marker(
                                  point: _selectedLatLng!,
                                  width: 40,
                                  height: 40,
                                  child: const Icon(
                                    Icons.location_pin,
                                    size: 40,
                                    color: Colors.red,
                                  ),
                                ),
                              ],
                            ),
                        ],
                      )
                    : Container(
                        color: const Color(0xFFF3F4F6),
                        alignment: Alignment.center,
                        child: const Text(
                          'Peta lokasi dinonaktifkan untuk pengujian',
                          textAlign: TextAlign.center,
                        ),
                      ),
              ),
            ),

            const SizedBox(height: 8),
            Text(
              _addressText ??
                  'Belum ada lokasi dipilih. Gunakan tombol di atas atau tap pada peta.',
              style: const TextStyle(fontSize: 13),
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
