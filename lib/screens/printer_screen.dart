import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:barcode_widget/barcode_widget.dart';
import '../models/sticker_data.dart';
import '../providers/bluetooth_provider.dart';
import '../utils/escpos_commands.dart';

// Sample data provider
final stickerDataProvider = StateProvider<StickerData>(
  (ref) => StickerData(
    productName: 'ปลา',
    weight: 1.25,
    barcode: '1234567890',
  ),
);

class PrinterScreen extends ConsumerStatefulWidget {
  const PrinterScreen({super.key});

  @override
  ConsumerState<PrinterScreen> createState() => _PrinterScreenState();
}

class _PrinterScreenState extends ConsumerState<PrinterScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _productNameController;
  late TextEditingController _weightController;
  late TextEditingController _barcodeController;
  bool _isPrinting = false;

  @override
  void initState() {
    super.initState();
    final data = ref.read(stickerDataProvider);
    _productNameController = TextEditingController(text: data.productName);
    _weightController = TextEditingController(text: data.weight.toString());
    _barcodeController = TextEditingController(text: data.barcode);
  }

  @override
  void dispose() {
    _productNameController.dispose();
    _weightController.dispose();
    _barcodeController.dispose();
    super.dispose();
  }

  void _updateData() {
    if (_formKey.currentState!.validate()) {
      ref.read(stickerDataProvider.notifier).state = StickerData(
        productName: _productNameController.text,
        weight: double.parse(_weightController.text),
        barcode: _barcodeController.text,
      );
    }
  }

  Future<void> _printSticker() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isPrinting = true;
    });

    try {
      final data = ref.read(stickerDataProvider);
      final bluetoothNotifier = ref.read(bluetoothProvider.notifier);
      final bluetoothState = ref.read(bluetoothProvider);

      // Check connection first
      if (bluetoothState.connectedDevice == null) {
        throw Exception('ไม่ได้เชื่อมต่อกับเครื่องพิมพ์');
      }

      // Generate ESC/POS commands
      String tsplCommands = ESCPOSCommands.generateStickerCommands(data);
      
      // Debug: Show commands
      print('=== ESC/POS Commands ===');
      print(tsplCommands);
      print('=== End Commands ===');

      // Send to printer
      bool success = await bluetoothNotifier.sendData(tsplCommands);

      if (mounted) {
        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Row(
                children: [
                  Icon(Icons.check_circle, color: Colors.white),
                  SizedBox(width: 8),
                  Text('ส่งคำสั่งพิมพ์สำเร็จ'),
                ],
              ),
              backgroundColor: Colors.green,
              duration: Duration(seconds: 2),
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Row(
                children: [
                  Icon(Icons.error, color: Colors.white),
                  SizedBox(width: 8),
                  Text('ไม่สามารถพิมพ์ได้'),
                ],
              ),
              backgroundColor: Colors.red,
              duration: Duration(seconds: 2),
            ),
          );
        }
      }
    } catch (e) {
      print('Print error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.error_outline, color: Colors.white),
                const SizedBox(width: 8),
                Expanded(child: Text('เกิดข้อผิดพลาด: $e')),
              ],
            ),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isPrinting = false;
        });
      }
    }
  }

  Future<void> _testPrint() async {
    setState(() {
      _isPrinting = true;
    });

    try {
      final bluetoothNotifier = ref.read(bluetoothProvider.notifier);
      final bluetoothState = ref.read(bluetoothProvider);

      // Check connection first
      if (bluetoothState.connectedDevice == null) {
        throw Exception('ไม่ได้เชื่อมต่อกับเครื่องพิมพ์');
      }

      String testCommands = ESCPOSCommands.generateTestPrint();
      
      // Debug: Show commands
      print('=== Test ESC/POS Commands ===');
      print(testCommands);
      print('=== End Test Commands ===');
      
      bool success = await bluetoothNotifier.sendData(testCommands);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                Icon(
                  success ? Icons.check_circle : Icons.error,
                  color: Colors.white,
                ),
                const SizedBox(width: 8),
                Text(success ? 'ส่งคำสั่งทดสอบสำเร็จ' : 'ไม่สามารถพิมพ์ได้'),
              ],
            ),
            backgroundColor: success ? Colors.green : Colors.red,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      print('Test print error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.error_outline, color: Colors.white),
                const SizedBox(width: 8),
                Expanded(child: Text('เกิดข้อผิดพลาด: $e')),
              ],
            ),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isPrinting = false;
        });
      }
    }
  }

  Future<void> _feedPaper() async {
    try {
      final bluetoothNotifier = ref.read(bluetoothProvider.notifier);
      await bluetoothNotifier.sendData(ESCPOSCommands.feedLines(5));
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('ส่งคำสั่ง Feed 5 บรรทัดสำเร็จ'),
            backgroundColor: Colors.blue,
            duration: Duration(seconds: 1),
          ),
        );
      }
    } catch (e) {
      print('Feed error: $e');
    }
  }

  Future<void> _initializePrinter() async {
    try {
      final bluetoothNotifier = ref.read(bluetoothProvider.notifier);
      await bluetoothNotifier.sendData(ESCPOSCommands.initializePrinter());
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Initialize เครื่องพิมพ์สำเร็จ (ESC/POS)'),
            backgroundColor: Colors.blue,
            duration: Duration(seconds: 1),
          ),
        );
      }
    } catch (e) {
      print('Initialize error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(stickerDataProvider);
    final bluetoothState = ref.watch(bluetoothProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('พิมพ์สติ๊กเกอร์'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: _initializePrinter,
            tooltip: 'Initialize เครื่องพิมพ์',
          ),
          IconButton(
            icon: const Icon(Icons.feed),
            onPressed: _feedPaper,
            tooltip: 'Feed กระดาษ',
          ),
          IconButton(
            icon: const Icon(Icons.science),
            onPressed: _isPrinting ? null : _testPrint,
            tooltip: 'พิมพ์ทดสอบ',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Connection Status
            if (bluetoothState.connectedDevice == null)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.orange.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.orange),
                ),
                child: Row(
                  children: [
                    Icon(Icons.warning_amber, color: Colors.orange.shade700),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'ยังไม่ได้เชื่อมต่อเครื่องพิมพ์',
                        style: TextStyle(color: Colors.orange.shade700),
                      ),
                    ),
                  ],
                ),
              ),

            // Form Section
            const Text(
              'ข้อมูลสินค้า',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Form(
              key: _formKey,
              child: Column(
                children: [
                  TextFormField(
                    controller: _productNameController,
                    decoration: const InputDecoration(
                      labelText: 'ชื่อสินค้า',
                      prefixIcon: Icon(Icons.shopping_bag),
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'กรุณากรอกชื่อสินค้า';
                      }
                      return null;
                    },
                    onChanged: (_) => _updateData(),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _weightController,
                    decoration: const InputDecoration(
                      labelText: 'น้ำหนัก (kg)',
                      prefixIcon: Icon(Icons.scale),
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'กรุณากรอกน้ำหนัก';
                      }
                      if (double.tryParse(value) == null) {
                        return 'กรุณากรอกตัวเลขที่ถูกต้อง';
                      }
                      return null;
                    },
                    onChanged: (_) => _updateData(),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _barcodeController,
                    decoration: const InputDecoration(
                      labelText: 'บาร์โค้ด',
                      prefixIcon: Icon(Icons.qr_code),
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'กรุณากรอกบาร์โค้ด';
                      }
                      return null;
                    },
                    onChanged: (_) => _updateData(),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Preview Section
            const Text(
              'ตัวอย่างสติ๊กเกอร์',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),

            // Sticker Preview (60mm x 40mm aspect ratio)
            Container(
              width: double.infinity,
              height: 320,
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: Colors.grey.shade300, width: 2),
                borderRadius: BorderRadius.circular(8),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.shade300,
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Product Name Section
                    const Text(
                      'ชื่อสินค้า:',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      data.productName,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Weight Section
                    const Text(
                      'น้ำหนัก:',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${data.weight.toStringAsFixed(2)} kg',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Barcode Section
                    Expanded(
                      child: Center(
                        child: BarcodeWidget(
                          barcode: Barcode.code128(),
                          data: data.barcode,
                          width: 280,
                          height: 100,
                          drawText: true,
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Print Button
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton.icon(
                onPressed: (_isPrinting || bluetoothState.connectedDevice == null)
                    ? null
                    : _printSticker,
                icon: _isPrinting
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : const Icon(Icons.print, size: 28),
                label: Text(
                  _isPrinting ? 'กำลังพิมพ์...' : 'พิมพ์สติ๊กเกอร์',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 4,
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Paper Size Info
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.blue.shade200),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline, color: Colors.blue.shade700),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'ขนาดกระดาษ: 60mm x 40mm (TSPL)',
                      style: TextStyle(
                        color: Colors.blue.shade700,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
