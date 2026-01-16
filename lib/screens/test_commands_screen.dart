import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/bluetooth_provider.dart';
import 'dart:typed_data';

class TestCommandsScreen extends ConsumerStatefulWidget {
  const TestCommandsScreen({super.key});

  @override
  ConsumerState<TestCommandsScreen> createState() => _TestCommandsScreenState();
}

class _TestCommandsScreenState extends ConsumerState<TestCommandsScreen> {
  final _customCommandController = TextEditingController();
  final _hexCommandController = TextEditingController();
  String _lastResult = '';

  @override
  void dispose() {
    _customCommandController.dispose();
    _hexCommandController.dispose();
    super.dispose();
  }

  Future<void> _sendCommand(String command, String description) async {
    try {
      final bluetoothNotifier = ref.read(bluetoothProvider.notifier);
      final bluetoothState = ref.read(bluetoothProvider);

      if (bluetoothState.connectedDevice == null) {
        _showResult('❌ ไม่ได้เชื่อมต่อเครื่องพิมพ์', Colors.red);
        return;
      }

      print('=== Sending: $description ===');
      print('Command: $command');
      print('Bytes: ${command.codeUnits}');
      
      bool success = await bluetoothNotifier.sendData(command);
      
      if (success) {
        _showResult('✅ ส่ง: $description\nคำสั่ง: $command', Colors.green);
      } else {
        _showResult('❌ ส่งไม่สำเร็จ: $description', Colors.red);
      }
    } catch (e) {
      _showResult('❌ Error: $e', Colors.red);
    }
  }

  Future<void> _sendHexCommand(String hex, String description) async {
    try {
      final bluetoothNotifier = ref.read(bluetoothProvider.notifier);
      final bluetoothState = ref.read(bluetoothProvider);

      if (bluetoothState.connectedDevice == null) {
        _showResult('❌ ไม่ได้เชื่อมต่อเครื่องพิมพ์', Colors.red);
        return;
      }

      // แปลง HEX string เป็น bytes
      String cleanHex = hex.replaceAll(' ', '').replaceAll(',', '');
      List<int> bytes = [];
      for (int i = 0; i < cleanHex.length; i += 2) {
        String hexByte = cleanHex.substring(i, i + 2);
        bytes.add(int.parse(hexByte, radix: 16));
      }

      print('=== Sending HEX: $description ===');
      print('HEX: $hex');
      print('Bytes: $bytes');

      // ส่งเป็น string (Kotlin จะแปลงเป็น bytes)
      String command = String.fromCharCodes(bytes);
      bool success = await bluetoothNotifier.sendData(command);
      
      if (success) {
        _showResult('✅ ส่ง HEX: $description\n$hex', Colors.green);
      } else {
        _showResult('❌ ส่งไม่สำเร็จ: $description', Colors.red);
      }
    } catch (e) {
      _showResult('❌ Error: $e', Colors.red);
    }
  }

  void _showResult(String message, Color color) {
    setState(() {
      _lastResult = message;
    });
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bluetoothState = ref.watch(bluetoothProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('ทดสอบคำสั่งเครื่องพิมพ์'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Connection Status
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: bluetoothState.connectedDevice != null 
                    ? Colors.green.shade50 
                    : Colors.red.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: bluetoothState.connectedDevice != null 
                      ? Colors.green 
                      : Colors.red,
                ),
              ),
              child: Text(
                bluetoothState.connectedDevice != null
                    ? '✅ เชื่อมต่อ: ${bluetoothState.connectedDevice!.name}'
                    : '❌ ไม่ได้เชื่อมต่อ',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: bluetoothState.connectedDevice != null 
                      ? Colors.green.shade700 
                      : Colors.red.shade700,
                ),
              ),
            ),

            // Last Result
            if (_lastResult.isNotEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.blue.shade200),
                ),
                child: Text(
                  _lastResult,
                  style: const TextStyle(fontSize: 12),
                ),
              ),

            const Text(
              '🧪 ทดสอบคำสั่ง FEED',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),

            // ESC/POS Commands
            const Text(
              'ESC/POS (เครื่องพิมพ์ทั่วไป)',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            
            _buildCommandButton(
              'ESC/POS: LF',
              '0A',
              () => _sendHexCommand('0A', 'LF (Line Feed)'),
              Colors.blue,
            ),
            _buildCommandButton(
              'ESC/POS: FF',
              '0C',
              () => _sendHexCommand('0C', 'FF (Form Feed)'),
              Colors.blue,
            ),
            _buildCommandButton(
              'ESC/POS: Feed n lines',
              '1B 64 05',
              () => _sendHexCommand('1B 64 05', 'Feed 5 lines'),
              Colors.blue,
            ),
            _buildCommandButton(
              'ESC/POS: Cut',
              '1D 56 00',
              () => _sendHexCommand('1D 56 00', 'Cut paper'),
              Colors.blue,
            ),

            const Divider(height: 32),

            // TSPL Commands
            const Text(
              'TSPL (Label Printer)',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            
            _buildCommandButton(
              'TSPL: FORMFEED',
              'FORMFEED\\r\\n',
              () => _sendCommand('FORMFEED\r\n', 'TSPL FORMFEED'),
              Colors.orange,
            ),
            _buildCommandButton(
              'TSPL: PRINT 1',
              'PRINT 1\\r\\n',
              () => _sendCommand('PRINT 1\r\n', 'TSPL PRINT 1'),
              Colors.orange,
            ),
            _buildCommandButton(
              'TSPL: Simple Text',
              'CLS+TEXT+PRINT',
              () => _sendCommand('SIZE 60 mm,40 mm\r\nCLS\r\nTEXT 10,10,"3",0,1,1,"HELLO"\r\nPRINT 1\r\n', 'TSPL Simple Text'),
              Colors.orange,
            ),
            _buildCommandButton(
              'TSPL: EOT',
              '04',
              () => _sendHexCommand('04', 'EOT (End of Transmission)'),
              Colors.orange,
            ),

            const Divider(height: 32),

            // CPCL Commands
            const Text(
              'CPCL (Zebra/Intermec)',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            
            _buildCommandButton(
              'CPCL: FORM',
              'FORM\\r\\n',
              () => _sendCommand('FORM\r\n', 'CPCL FORM'),
              Colors.purple,
            ),
            _buildCommandButton(
              'CPCL: PRINT',
              'PRINT\\r\\n',
              () => _sendCommand('PRINT\r\n', 'CPCL PRINT'),
              Colors.purple,
            ),

            const Divider(height: 32),

            // Raw Commands
            const Text(
              'คำสั่งพื้นฐาน',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            
            _buildCommandButton(
              'ASCII: Space (20)',
              '20',
              () => _sendHexCommand('20', 'Space character'),
              Colors.teal,
            ),
            _buildCommandButton(
              'ASCII: Bell (07)',
              '07',
              () => _sendHexCommand('07', 'Bell/Beep'),
              Colors.teal,
            ),
            _buildCommandButton(
              'CR+LF',
              '0D 0A',
              () => _sendHexCommand('0D 0A', 'Carriage Return + Line Feed'),
              Colors.teal,
            ),

            const Divider(height: 32),

            // Custom Text Command
            const Text(
              'คำสั่งกำหนดเอง (Text)',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _customCommandController,
              decoration: const InputDecoration(
                labelText: 'พิมพ์คำสั่ง (เช่น FEED หรือ SIZE 480,320)',
                border: OutlineInputBorder(),
                hintText: 'FORMFEED',
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  if (_customCommandController.text.isNotEmpty) {
                    _sendCommand(
                      _customCommandController.text + '\r\n',
                      'Custom: ${_customCommandController.text}',
                    );
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.indigo,
                  foregroundColor: Colors.white,
                ),
                child: const Text('ส่งคำสั่ง Text'),
              ),
            ),

            const SizedBox(height: 16),

            // Custom HEX Command
            const Text(
              'คำสั่งกำหนดเอง (HEX)',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _hexCommandController,
              decoration: const InputDecoration(
                labelText: 'พิมพ์ HEX (เช่น 0A หรือ 1B 64 05)',
                border: OutlineInputBorder(),
                hintText: '0A',
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  if (_hexCommandController.text.isNotEmpty) {
                    _sendHexCommand(
                      _hexCommandController.text,
                      'Custom HEX: ${_hexCommandController.text}',
                    );
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepOrange,
                  foregroundColor: Colors.white,
                ),
                child: const Text('ส่งคำสั่ง HEX'),
              ),
            ),

            const SizedBox(height: 24),

            // Info
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.amber.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.amber),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '💡 คำแนะนำ:',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 8),
                  Text('1. ลองกดปุ่มต่างๆ ทีละปุ่ม'),
                  Text('2. ดูว่าปุ่มไหนทำให้กระดาษเลื่อน'),
                  Text('3. บันทึกคำสั่งที่ทำงานได้'),
                  Text('4. HEX format: 0A หรือ 1B 64 05'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCommandButton(
    String label,
    String command,
    VoidCallback onPressed,
    Color color,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: color,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 12),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              Text(
                command.length > 20 
                    ? '${command.substring(0, 20)}...' 
                    : command,
                style: const TextStyle(fontSize: 11, fontFamily: 'monospace'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
