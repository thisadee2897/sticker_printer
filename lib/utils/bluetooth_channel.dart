import 'dart:async';
import 'package:flutter/services.dart';

class BluetoothDevice {
  final String name;
  final String address;
  final int type;

  BluetoothDevice({
    required this.name,
    required this.address,
    this.type = 0,
  });

  factory BluetoothDevice.fromMap(Map<dynamic, dynamic> map) {
    return BluetoothDevice(
      name: map['name'] as String? ?? 'Unknown',
      address: map['address'] as String,
      type: map['type'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'address': address,
      'type': type,
    };
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is BluetoothDevice && other.address == address;
  }

  @override
  int get hashCode => address.hashCode;
}

class BluetoothChannel {
  static const MethodChannel _methodChannel = MethodChannel('com.example.sticker_printer/bluetooth');
  static const EventChannel _eventChannel = EventChannel('com.example.sticker_printer/bluetooth_scan');

  // Check if Bluetooth is enabled
  Future<bool> isBluetoothEnabled() async {
    try {
      final bool result = await _methodChannel.invokeMethod('isBluetoothEnabled');
      return result;
    } catch (e) {
      print('Error checking Bluetooth status: $e');
      return false;
    }
  }

  // Request Bluetooth permissions
  Future<bool> requestPermissions() async {
    try {
      await _methodChannel.invokeMethod('requestPermissions');
      return true;
    } catch (e) {
      print('Error requesting permissions: $e');
      return false;
    }
  }

  // Start Bluetooth scan and listen for devices
  Stream<BluetoothDevice> startScan() {
    final StreamController<BluetoothDevice> controller = StreamController<BluetoothDevice>();

    // Start the scan
    _methodChannel.invokeMethod('startScan').then((_) {
      // Listen to device discovery events
      _eventChannel.receiveBroadcastStream().listen(
        (dynamic event) {
          if (event is Map) {
            final device = BluetoothDevice.fromMap(event);
            controller.add(device);
          }
        },
        onError: (error) {
          controller.addError(error);
        },
        onDone: () {
          controller.close();
        },
        cancelOnError: false,
      );
    }).catchError((error) {
      controller.addError(error);
      controller.close();
    });

    return controller.stream;
  }

  // Stop Bluetooth scan
  Future<void> stopScan() async {
    try {
      await _methodChannel.invokeMethod('stopScan');
    } catch (e) {
      print('Error stopping scan: $e');
    }
  }

  // Get bonded (paired) devices
  Future<List<BluetoothDevice>> getBondedDevices() async {
    try {
      final List<dynamic> result = await _methodChannel.invokeMethod('getBondedDevices');
      return result.map((device) => BluetoothDevice.fromMap(device as Map)).toList();
    } catch (e) {
      print('Error getting bonded devices: $e');
      return [];
    }
  }

  // Connect to a device
  Future<BluetoothDevice?> connect(String address) async {
    try {
      final Map<dynamic, dynamic>? result = await _methodChannel.invokeMethod(
        'connect',
        {'address': address},
      );
      if (result != null) {
        return BluetoothDevice.fromMap(result);
      }
      return null;
    } catch (e) {
      print('Error connecting to device: $e');
      rethrow;
    }
  }

  // Disconnect from device
  Future<void> disconnect() async {
    try {
      await _methodChannel.invokeMethod('disconnect');
    } catch (e) {
      print('Error disconnecting: $e');
    }
  }

  // Send data to connected device
  Future<bool> sendData(String data) async {
    try {
      final bool result = await _methodChannel.invokeMethod(
        'sendData',
        {'data': data},
      );
      return result;
    } catch (e) {
      print('Error sending data: $e');
      rethrow;
    }
  }

  // Check if connected
  Future<bool> isConnected() async {
    try {
      final bool result = await _methodChannel.invokeMethod('isConnected');
      return result;
    } catch (e) {
      print('Error checking connection: $e');
      return false;
    }
  }

  // Get currently connected device
  Future<BluetoothDevice?> getConnectedDevice() async {
    try {
      final Map<dynamic, dynamic>? result = await _methodChannel.invokeMethod('getConnectedDevice');
      if (result != null) {
        return BluetoothDevice.fromMap(result);
      }
      return null;
    } catch (e) {
      print('Error getting connected device: $e');
      return null;
    }
  }
}
