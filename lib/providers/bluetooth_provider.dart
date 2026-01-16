import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';
import '../utils/bluetooth_channel.dart';

// State classes
class BluetoothState {
  final bool isScanning;
  final List<BluetoothDevice> devices;
  final BluetoothDevice? connectedDevice;
  final String? errorMessage;

  BluetoothState({
    this.isScanning = false,
    this.devices = const [],
    this.connectedDevice,
    this.errorMessage,
  });

  BluetoothState copyWith({
    bool? isScanning,
    List<BluetoothDevice>? devices,
    BluetoothDevice? connectedDevice,
    String? errorMessage,
    bool clearError = false,
  }) {
    return BluetoothState(
      isScanning: isScanning ?? this.isScanning,
      devices: devices ?? this.devices,
      connectedDevice: connectedDevice ?? this.connectedDevice,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

// Bluetooth Provider
class BluetoothNotifier extends StateNotifier<BluetoothState> {
  BluetoothNotifier() : super(BluetoothState()) {
    _bluetoothChannel = BluetoothChannel();
  }

  late BluetoothChannel _bluetoothChannel;
  StreamSubscription<BluetoothDevice>? _scanSubscription;

  // Request Bluetooth permissions
  Future<bool> requestPermissions() async {
    try {
      Map<Permission, PermissionStatus> statuses = await [
        Permission.bluetoothScan,
        Permission.bluetoothConnect,
        Permission.location,
      ].request();

      bool granted = statuses.values.every((status) => status.isGranted);
      
      if (granted) {
        // Also request permissions through native channel
        await _bluetoothChannel.requestPermissions();
      }

      return granted;
    } catch (e) {
      state = state.copyWith(errorMessage: 'ขออนุญาตไม่สำเร็จ: $e');
      return false;
    }
  }

  // Start scanning for Bluetooth devices
  Future<void> startScan() async {
    try {
      // Request permissions first
      bool hasPermissions = await requestPermissions();
      if (!hasPermissions) {
        state = state.copyWith(errorMessage: 'ไม่ได้รับอนุญาตใช้ Bluetooth');
        return;
      }

      // Check if Bluetooth is enabled
      bool isEnabled = await _bluetoothChannel.isBluetoothEnabled();
      if (!isEnabled) {
        state = state.copyWith(errorMessage: 'กรุณาเปิด Bluetooth');
        return;
      }

      state = state.copyWith(isScanning: true, devices: [], clearError: true);

      // Cancel previous subscription if exists
      await _scanSubscription?.cancel();

      // Start discovery
      _scanSubscription = _bluetoothChannel.startScan().listen(
        (device) {
          // Add device to list if not already present
          if (!state.devices.any((d) => d.address == device.address)) {
            state = state.copyWith(
              devices: [...state.devices, device],
            );
          }
        },
        onError: (error) {
          state = state.copyWith(
            isScanning: false,
            errorMessage: 'เกิดข้อผิดพลาดในการสแกน: $error',
          );
        },
        onDone: () {
          state = state.copyWith(isScanning: false);
        },
      );
    } catch (e) {
      state = state.copyWith(
        isScanning: false,
        errorMessage: 'ไม่สามารถเริ่มสแกนได้: $e',
      );
    }
  }

  // Stop scanning
  Future<void> stopScan() async {
    try {
      await _scanSubscription?.cancel();
      await _bluetoothChannel.stopScan();
      state = state.copyWith(isScanning: false);
    } catch (e) {
      state = state.copyWith(errorMessage: 'ไม่สามารถหยุดสแกนได้: $e');
    }
  }

  // Connect to a device
  Future<void> connect(BluetoothDevice device) async {
    try {
      state = state.copyWith(clearError: true);

      // Disconnect if already connected
      if (state.connectedDevice != null) {
        await disconnect();
      }

      // Connect to device
      BluetoothDevice? connectedDevice = await _bluetoothChannel.connect(device.address);

      if (connectedDevice != null) {
        state = state.copyWith(connectedDevice: connectedDevice);
      } else {
        state = state.copyWith(errorMessage: 'ไม่สามารถเชื่อมต่อได้');
      }
    } catch (e) {
      state = state.copyWith(
        errorMessage: 'ไม่สามารถเชื่อมต่อได้: $e',
      );
    }
  }

  // Disconnect from device
  Future<void> disconnect() async {
    try {
      await _bluetoothChannel.disconnect();
      state = state.copyWith(
        connectedDevice: null,
      );
    } catch (e) {
      state = state.copyWith(errorMessage: 'ไม่สามารถตัดการเชื่อมต่อได้: $e');
    }
  }

  // Send data to printer
  Future<bool> sendData(String data) async {
    try {
      bool isConnected = await _bluetoothChannel.isConnected();
      if (!isConnected) {
        state = state.copyWith(errorMessage: 'ไม่ได้เชื่อมต่อกับเครื่องพิมพ์');
        return false;
      }

      bool success = await _bluetoothChannel.sendData(data);
      return success;
    } catch (e) {
      state = state.copyWith(errorMessage: 'ไม่สามารถส่งข้อมูลได้: $e');
      return false;
    }
  }

  // Get bonded devices
  Future<void> getBondedDevices() async {
    try {
      List<BluetoothDevice> bondedDevices = await _bluetoothChannel.getBondedDevices();
      state = state.copyWith(devices: bondedDevices);
    } catch (e) {
      state = state.copyWith(errorMessage: 'ไม่สามารถดึงรายการอุปกรณ์ที่จับคู่ได้: $e');
    }
  }

  // Clear error message
  void clearError() {
    state = state.copyWith(clearError: true);
  }

  @override
  void dispose() {
    _scanSubscription?.cancel();
    super.dispose();
  }
}

// Provider
final bluetoothProvider = StateNotifierProvider<BluetoothNotifier, BluetoothState>(
  (ref) => BluetoothNotifier(),
);
