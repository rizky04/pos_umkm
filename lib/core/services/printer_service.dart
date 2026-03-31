import 'dart:developer';

/// Berfungsi sebagai Service terpusat peladen cetak struk Thermal Bluetooth (ESC/POS).
/// Paket seperti 'blue_thermal_printer' atau 'esc_pos_utils' bisa diinjeksi ke sini
/// ketika Anda membangun aplikasi ini untuk target Android/iOS.
class PrinterService {
  String? connectedDeviceName;
  String? connectedDeviceAddress;

  Future<List<Map<String, String>>> getMockDevices() async {
    await Future.delayed(const Duration(seconds: 1)); // Simulasi scanning
    return [
      {'name': 'Thermal Printer 58mm', 'address': '00:11:22:33:44:55'},
      {'name': 'RPP02N Bluetooth Printer', 'address': 'AA:BB:CC:DD:EE:FF'},
      {'name': 'Mini Printer Pro', 'address': '12:34:56:78:90:AB'},
    ];
  }

  Future<bool> connect(String deviceAddress, {String? name}) async {
    log('Memulai koneksi imajinatif ke Printer: $deviceAddress ($name)');
    await Future.delayed(const Duration(milliseconds: 800));
    connectedDeviceAddress = deviceAddress;
    connectedDeviceName = name ?? 'Unknown Device';
    return true;
  }

  Future<void> printReceipt({
    required int invoiceId,
    required double totalAmount,
    required List<dynamic> items,
  }) async {
    if (connectedDeviceAddress == null) {
      log('GAGAL: Printer belum terhubung.');
      return;
    }
    
    log('--- MULAI CETAK STRUK #$invoiceId ---');
    log('Printer: $connectedDeviceName ($connectedDeviceAddress)');
    log('Menginisialisasi format kertas 58mm...');
    await Future.delayed(const Duration(seconds: 1));
    log('Mencetak header UMKM...');
    for (var item in items) {
      log('Item: ${item.productName} x${item.quantity} = Rp ${item.subtotal}');
    }
    log('Mencetak baris total Rp $totalAmount');
    log('Selesai. Memotong kertas (Cut).');
  }
}
