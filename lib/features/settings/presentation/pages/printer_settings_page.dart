import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/services/printer_service.dart';
import '../../../../core/di/injection.dart' as di;

class PrinterSettingsPage extends StatefulWidget {
  const PrinterSettingsPage({super.key});

  @override
  State<PrinterSettingsPage> createState() => _PrinterSettingsPageState();
}

class _PrinterSettingsPageState extends State<PrinterSettingsPage> {
  final PrinterService _printerService = di.locator<PrinterService>();
  List<Map<String, String>> _devices = [];
  bool _isScanning = false;

  @override
  void initState() {
    super.initState();
    _scanDevices();
  }

  Future<void> _scanDevices() async {
    setState(() {
      _isScanning = true;
      _devices = [];
    });
    
    final devices = await _printerService.getMockDevices();
    
    setState(() {
      _devices = devices;
      _isScanning = false;
    });
  }

  Future<void> _connectToDevice(Map<String, String> device) async {
    final name = device['name']!;
    final address = device['address']!;
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Connecting to $name...')),
    );
    
    await _printerService.connect(address, name: name);
    
    if (mounted) {
      setState(() {}); // Refresh UI
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Connected to $name Successfully!'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundSoft,
      appBar: AppBar(
        title: const Text('Printer Bluetooth'),
        actions: [
          if (!_isScanning)
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: _scanDevices,
            ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Current Status
          Container(
            padding: const EdgeInsets.all(24),
            color: Colors.white,
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: _printerService.connectedDeviceAddress != null 
                      ? Colors.green.withOpacity(0.1) 
                      : Colors.grey.withOpacity(0.1),
                  child: Icon(
                    _printerService.connectedDeviceAddress != null ? Icons.print : Icons.print_disabled,
                    color: _printerService.connectedDeviceAddress != null ? Colors.green : Colors.grey,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _printerService.connectedDeviceAddress != null 
                            ? 'Printer Connected' 
                            : 'No Printer Connected',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      if (_printerService.connectedDeviceName != null)
                        Text(
                          _printerService.connectedDeviceName!,
                          style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
                        ),
                    ],
                  ),
                ),
                if (_printerService.connectedDeviceAddress != null)
                  TextButton(
                    onPressed: () {
                      setState(() {
                        _printerService.connectedDeviceAddress = null;
                        _printerService.connectedDeviceName = null;
                      });
                    },
                    child: const Text('Disconnect', style: TextStyle(color: Colors.red)),
                  ),
              ],
            ),
          ),
          
          const Padding(
            padding: EdgeInsets.fromLTRB(24, 24, 24, 8),
            child: Text(
              'Available Devices',
              style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.textSecondary),
            ),
          ),
          
          Expanded(
            child: _isScanning 
              ? const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircularProgressIndicator(),
                      SizedBox(height: 16),
                      Text('Scanning for Bluetooth devices...', style: TextStyle(color: AppColors.textHint)),
                    ],
                  ),
                )
              : _devices.isEmpty
                ? const Center(child: Text('No devices found.'))
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: _devices.length,
                    itemBuilder: (context, index) {
                      final device = _devices[index];
                      final isConnected = _printerService.connectedDeviceAddress == device['address'];
                      
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        elevation: 0,
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                          leading: const Icon(Icons.bluetooth, color: AppColors.primary),
                          title: Text(device['name']!, style: const TextStyle(fontWeight: FontWeight.w600)),
                          subtitle: Text(device['address']!),
                          trailing: isConnected 
                              ? const Icon(Icons.check_circle, color: Colors.green)
                              : const Icon(Icons.chevron_right),
                          onTap: isConnected ? null : () => _connectToDevice(device),
                        ),
                      );
                    },
                  ),
          ),
          
          Padding(
            padding: const EdgeInsets.all(24.0),
            child: ElevatedButton(
              onPressed: _isScanning ? null : _scanDevices,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              child: const Text('Scan for Devices'),
            ),
          ),
        ],
      ),
    );
  }
}
