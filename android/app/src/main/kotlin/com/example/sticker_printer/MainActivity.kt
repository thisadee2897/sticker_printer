package com.example.sticker_printer

import android.Manifest
import android.bluetooth.BluetoothAdapter
import android.bluetooth.BluetoothDevice
import android.bluetooth.BluetoothManager
import android.bluetooth.BluetoothSocket
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.content.pm.PackageManager
import android.os.Build
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel
import java.io.IOException
import java.io.OutputStream
import java.util.UUID

class MainActivity : FlutterActivity() {
    private val CHANNEL = "com.example.sticker_printer/bluetooth"
    private val EVENT_CHANNEL = "com.example.sticker_printer/bluetooth_scan"
    
    private lateinit var bluetoothAdapter: BluetoothAdapter
    private var bluetoothSocket: BluetoothSocket? = null
    private var outputStream: OutputStream? = null
    private var connectedDevice: BluetoothDevice? = null
    
    private var scanEventSink: EventChannel.EventSink? = null
    private val foundDevices = mutableMapOf<String, BluetoothDevice>()
    
    // UUID for SPP (Serial Port Profile)
    private val SPP_UUID = UUID.fromString("00001101-0000-1000-8000-00805F9B34FB")
    
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        
        // Initialize Bluetooth Adapter
        val bluetoothManager = getSystemService(Context.BLUETOOTH_SERVICE) as BluetoothManager
        bluetoothAdapter = bluetoothManager.adapter
        
        // Setup Method Channel
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "isBluetoothEnabled" -> {
                    result.success(bluetoothAdapter.isEnabled)
                }
                "requestPermissions" -> {
                    requestBluetoothPermissions()
                    result.success(true)
                }
                "startScan" -> {
                    startBluetoothScan(result)
                }
                "stopScan" -> {
                    stopBluetoothScan()
                    result.success(true)
                }
                "getBondedDevices" -> {
                    getBondedDevices(result)
                }
                "connect" -> {
                    val address = call.argument<String>("address")
                    if (address != null) {
                        connectToDevice(address, result)
                    } else {
                        result.error("INVALID_ARGUMENT", "Device address is required", null)
                    }
                }
                "disconnect" -> {
                    disconnect()
                    result.success(true)
                }
                "sendData" -> {
                    val data = call.argument<String>("data")
                    if (data != null) {
                        sendData(data, result)
                    } else {
                        result.error("INVALID_ARGUMENT", "Data is required", null)
                    }
                }
                "isConnected" -> {
                    result.success(bluetoothSocket?.isConnected ?: false)
                }
                "getConnectedDevice" -> {
                    if (connectedDevice != null) {
                        result.success(mapOf(
                            "name" to connectedDevice!!.name,
                            "address" to connectedDevice!!.address
                        ))
                    } else {
                        result.success(null)
                    }
                }
                else -> {
                    result.notImplemented()
                }
            }
        }
        
        // Setup Event Channel for device discovery
        EventChannel(flutterEngine.dartExecutor.binaryMessenger, EVENT_CHANNEL).setStreamHandler(
            object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                    scanEventSink = events
                }
                
                override fun onCancel(arguments: Any?) {
                    scanEventSink = null
                }
            }
        )
    }
    
    private fun requestBluetoothPermissions() {
        val permissions = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            arrayOf(
                Manifest.permission.BLUETOOTH_SCAN,
                Manifest.permission.BLUETOOTH_CONNECT,
                Manifest.permission.ACCESS_FINE_LOCATION
            )
        } else {
            arrayOf(
                Manifest.permission.BLUETOOTH,
                Manifest.permission.BLUETOOTH_ADMIN,
                Manifest.permission.ACCESS_FINE_LOCATION
            )
        }
        
        ActivityCompat.requestPermissions(this, permissions, 1)
    }
    
    private fun checkBluetoothPermission(): Boolean {
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            ContextCompat.checkSelfPermission(this, Manifest.permission.BLUETOOTH_SCAN) == PackageManager.PERMISSION_GRANTED &&
            ContextCompat.checkSelfPermission(this, Manifest.permission.BLUETOOTH_CONNECT) == PackageManager.PERMISSION_GRANTED
        } else {
            ContextCompat.checkSelfPermission(this, Manifest.permission.BLUETOOTH) == PackageManager.PERMISSION_GRANTED &&
            ContextCompat.checkSelfPermission(this, Manifest.permission.BLUETOOTH_ADMIN) == PackageManager.PERMISSION_GRANTED
        }
    }
    
    private val receiver = object : BroadcastReceiver() {
        override fun onReceive(context: Context?, intent: Intent?) {
            when (intent?.action) {
                BluetoothDevice.ACTION_FOUND -> {
                    if (!checkBluetoothPermission()) return
                    
                    val device: BluetoothDevice? = intent.getParcelableExtra(BluetoothDevice.EXTRA_DEVICE)
                    device?.let {
                        if (!foundDevices.containsKey(it.address)) {
                            foundDevices[it.address] = it
                            scanEventSink?.success(mapOf(
                                "name" to (it.name ?: "Unknown"),
                                "address" to it.address,
                                "type" to it.type
                            ))
                        }
                    }
                }
                BluetoothAdapter.ACTION_DISCOVERY_FINISHED -> {
                    scanEventSink?.endOfStream()
                }
            }
        }
    }
    
    private fun startBluetoothScan(result: MethodChannel.Result) {
        if (!checkBluetoothPermission()) {
            result.error("PERMISSION_DENIED", "Bluetooth permissions not granted", null)
            return
        }
        
        if (!bluetoothAdapter.isEnabled) {
            result.error("BLUETOOTH_DISABLED", "Bluetooth is not enabled", null)
            return
        }
        
        foundDevices.clear()
        
        // Register receiver for device discovery
        val filter = IntentFilter().apply {
            addAction(BluetoothDevice.ACTION_FOUND)
            addAction(BluetoothAdapter.ACTION_DISCOVERY_FINISHED)
        }
        registerReceiver(receiver, filter)
        
        // Start discovery
        if (bluetoothAdapter.isDiscovering) {
            bluetoothAdapter.cancelDiscovery()
        }
        
        val started = bluetoothAdapter.startDiscovery()
        if (started) {
            result.success(true)
        } else {
            result.error("SCAN_FAILED", "Failed to start Bluetooth scan", null)
        }
    }
    
    private fun stopBluetoothScan() {
        if (checkBluetoothPermission() && bluetoothAdapter.isDiscovering) {
            bluetoothAdapter.cancelDiscovery()
        }
        try {
            unregisterReceiver(receiver)
        } catch (e: Exception) {
            // Receiver not registered
        }
    }
    
    private fun getBondedDevices(result: MethodChannel.Result) {
        if (!checkBluetoothPermission()) {
            result.error("PERMISSION_DENIED", "Bluetooth permissions not granted", null)
            return
        }
        
        val bondedDevices = bluetoothAdapter.bondedDevices
        val deviceList = bondedDevices.map { device ->
            mapOf(
                "name" to (device.name ?: "Unknown"),
                "address" to device.address,
                "type" to device.type
            )
        }
        result.success(deviceList)
    }
    
    private fun connectToDevice(address: String, result: MethodChannel.Result) {
        if (!checkBluetoothPermission()) {
            android.util.Log.e("Bluetooth", "Permission denied")
            result.error("PERMISSION_DENIED", "Bluetooth permissions not granted", null)
            return
        }
        
        Thread {
            try {
                android.util.Log.d("Bluetooth", "Connecting to device: $address")
                
                // Disconnect if already connected
                disconnect()
                
                // Get device by address
                val device = bluetoothAdapter.getRemoteDevice(address)
                android.util.Log.d("Bluetooth", "Device found: ${device.name}")
                
                // Stop discovery for better connection
                if (bluetoothAdapter.isDiscovering) {
                    bluetoothAdapter.cancelDiscovery()
                }
                
                // Create socket and connect
                bluetoothSocket = device.createRfcommSocketToServiceRecord(SPP_UUID)
                android.util.Log.d("Bluetooth", "Socket created, connecting...")
                bluetoothSocket?.connect()
                outputStream = bluetoothSocket?.outputStream
                connectedDevice = device
                
                android.util.Log.d("Bluetooth", "Connected successfully!")
                runOnUiThread {
                    result.success(mapOf(
                        "name" to (device.name ?: "Unknown"),
                        "address" to device.address
                    ))
                }
            } catch (e: IOException) {
                android.util.Log.e("Bluetooth", "Connection failed", e)
                disconnect()
                runOnUiThread {
                    result.error("CONNECTION_FAILED", "Failed to connect: ${e.message}", null)
                }
            } catch (e: Exception) {
                android.util.Log.e("Bluetooth", "Connection error", e)
                disconnect()
                runOnUiThread {
                    result.error("CONNECTION_ERROR", "Error: ${e.message}", null)
                }
            }
        }.start()
    }
    
    private fun disconnect() {
        try {
            outputStream?.close()
            bluetoothSocket?.close()
        } catch (e: IOException) {
            // Ignore
        } finally {
            outputStream = null
            bluetoothSocket = null
            connectedDevice = null
        }
    }
    
    private fun sendData(data: String, result: MethodChannel.Result) {
        if (bluetoothSocket == null || bluetoothSocket?.isConnected != true) {
            android.util.Log.e("Bluetooth", "NOT CONNECTED - Socket is null or not connected")
            result.error("NOT_CONNECTED", "Not connected to any device", null)
            return
        }
        
        Thread {
            try {
                android.util.Log.d("Bluetooth", "Sending data (${data.length} bytes)")
                android.util.Log.d("Bluetooth", "Data: ${data.take(100)}...") // Log first 100 chars
                
                val bytes = data.toByteArray(Charsets.UTF_8)
                outputStream?.write(bytes)
                outputStream?.flush()
                
                // Small delay to ensure data is sent
                Thread.sleep(100)
                
                android.util.Log.d("Bluetooth", "Data sent successfully")
                runOnUiThread {
                    result.success(true)
                }
            } catch (e: IOException) {
                android.util.Log.e("Bluetooth", "Failed to send data", e)
                runOnUiThread {
                    result.error("SEND_FAILED", "Failed to send data: ${e.message}", null)
                }
            } catch (e: Exception) {
                android.util.Log.e("Bluetooth", "Unexpected error", e)
                runOnUiThread {
                    result.error("ERROR", "Error: ${e.message}", null)
                }
            }
        }.start()
    }
    
    override fun onDestroy() {
        super.onDestroy()
        disconnect()
        stopBluetoothScan()
    }
}
