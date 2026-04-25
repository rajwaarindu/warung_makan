# warung_makan

Aplikasi Flutter sederhana untuk kebutuhan Warung Makan ataupun Restoran.

## Test Otomatis

Semua test memakai data palsu dan tidak memanggil Firebase, Supabase, API, WebSocket, atau internet.

| Status | File Test | Jenis | Cakupan |
| --- | --- | --- | --- |
| ✅  | `test/models/order_models_test.dart` | Unit | Pemetaan data pesanan dan histori pembayaran |
| ✅  | `test/models/food_and_cart_test.dart` | Unit | Data menu, keranjang, dan perhitungan harga |
| ⚠️  | `test/widgets/menu_detail_flow_test.dart` | Widget | Tampilan menu, detail menu, dan interaksi tambah ke keranjang |
| ⚠️  | `test/widgets/cart_and_recommendation_test.dart` | Widget | UI keranjang, rekomendasi menu favorit, dan kondisi kosong |
| ⚠️  | `test/widgets/payment_page_test.dart` | Widget | Pilihan ambil antar, validasi form, dan alur checkout |
| ⚠️  | `test/widgets/admin_dashboard_and_status_test.dart` | Widget | Dashboard admin, validasi data, dan perubahan status pesanan |

## Ringkasan Cakupan

- Tampilan UI utama berjalan dengan benar
- Interaksi pengguna pada menu, keranjang, pembayaran, dan admin bekerja sesuai harapan
- Validasi form untuk checkout dan admin sudah diuji
- Perhitungan keranjang dan pesanan diuji dengan data sederhana
- Perubahan status realtime menampilkan update UI
- Kondisi kosong dan error ditangani
