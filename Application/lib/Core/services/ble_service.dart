import 'dart:async';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';

const String _serviceUuid        = "0000ffe0-0000-1000-8000-00805f9b34fb";
const String _characteristicUuid = "0000ffe1-0000-1000-8000-00805f9b34fb";
const String _targetDeviceName   = "Wheelsy_ESP32";

// flutter_blue_plus may return UUIDs in short form (e.g. "ffe0") or full
// 128-bit form. This helper matches either representation.
bool _uuidMatches(String deviceUuid, String targetFullUuid) {
  final d = deviceUuid.toLowerCase().trim();
  final t = targetFullUuid.toLowerCase().trim();
  if (d == t) return true;                          // full match
  // Short form: extract "0000xxxx" part and compare the 4-char hex segment
  final shortHex = t.substring(4, 8);               // e.g. "ffe0" from "0000ffe0-..."
  return d == shortHex || d == "0000$shortHex" || d == "0000$shortHex-0000-1000-8000-00805f9b34fb";
}

class BleService {
  // ── Singleton ──────────────────────────────────────────────────
  static final BleService _instance = BleService._internal();
  factory BleService() => _instance;
  BleService._internal();

  // ── Private state ──────────────────────────────────────────────
  BluetoothDevice?         _device;
  BluetoothCharacteristic? _characteristic;
  StreamSubscription?      _scanSubscription;
  StreamSubscription?      _connectionSubscription;

  // ── Public streams ─────────────────────────────────────────────
  final _connectionController = StreamController<bool>.broadcast();
  final _logController        = StreamController<String>.broadcast();

  Stream<bool>   get connectionStream => _connectionController.stream;
  Stream<String> get logStream        => _logController.stream;

  bool get isConnected => _device != null && _characteristic != null;

  // ── Internal logger ────────────────────────────────────────────
  void _log(String msg) {
    print('[BleService] $msg');
    _logController.add(msg);
  }

  // ── Connect ────────────────────────────────────────────────────
  Future<void> connect() async {
    if (isConnected) {
      _log('Already connected.');
      return;
    }

    _log('Starting BLE scan for "$_targetDeviceName"...');

    // Cancel any leftover scan
    await _scanSubscription?.cancel();

    // Start scanning — no UUID filter so we catch the device by name
    // Removed 10 seconds timeout, it will seek until found.
    await FlutterBluePlus.startScan(
      withServices: [Guid.fromString(_serviceUuid)],
    );

    _scanSubscription = FlutterBluePlus.scanResults.listen((results) async {
      for (final r in results) {
        final name = r.device.platformName;
        // _log('Found device: "$name"'); // Optional: comment out to reduce spam

        if (name == _targetDeviceName) {
          _log('Target found! Stopping scan...');
          await FlutterBluePlus.stopScan();
          await _scanSubscription?.cancel();
          _scanSubscription = null;
          await _connectToDevice(r.device);
          break;
        }
      }
    });
  }

  // ── Internal: connect + discover services ──────────────────────
  Future<void> _connectToDevice(BluetoothDevice device) async {
    try {
      _log('Connecting to ${device.platformName}...');
      await device.connect(timeout: const Duration(seconds: 10));
      _device = device;

      // Listen for disconnection
      _connectionSubscription = device.connectionState.listen((state) {
        _log('Connection state changed: $state');
        if (state == BluetoothConnectionState.disconnected) {
          _characteristic = null;
          _device = null;
          _connectionController.add(false);
          _log('Device disconnected.');
          // Automatically try to reconnect by scanning again
          connect();
        }
      });

      _log('Connected! Discovering services...');

      // ⚠️ CRITICAL: must call discoverServices() or nothing works
      final services = await device.discoverServices();
      for (final service in services) {
        if (_uuidMatches(service.uuid.toString(), _serviceUuid)) {
          _log('Found target service: ${service.uuid}');

          for (final char in service.characteristics) {
            if (_uuidMatches(char.uuid.toString(), _characteristicUuid)) {
              _characteristic = char;
              _log('Found target characteristic: $_characteristicUuid');
              _connectionController.add(true);
              return;
            }
          }
        }
      }

      // Service or characteristic not found
      _log('ERROR: Service/Characteristic not found on device!');
      _log('Available services: ${services.map((s) => s.uuid.toString()).toList()}');
      await device.disconnect();
      _connectionController.add(false);

    } catch (e) {
      _log('Connection error: $e');
      _device = null;
      _characteristic = null;
      _connectionController.add(false);
    }
  }

  // ── Send payload ───────────────────────────────────────────────
  /// Sends list of bytes (e.g. chars) to characteristic
  Future<void> sendPayload(List<int> payload) async {
    if (_characteristic == null) {
      _log('Cannot send — not connected or characteristic missing.');
      return;
    }
    try {
      // withoutResponse: true matches ESP32's PROPERTY_WRITE_NR
      await _characteristic!.write(payload, withoutResponse: true);
      _log('Sent payload: $payload');
    } catch (e) {
      _log('Write error: $e');
    }
  }

  // ── Disconnect ─────────────────────────────────────────────────
  Future<void> disconnect() async {
    await _scanSubscription?.cancel();
    _scanSubscription = null;
    await _connectionSubscription?.cancel();
    _connectionSubscription = null;

    if (_device != null) {
      _log('Disconnecting...');
      await _device!.disconnect();
      _device = null;
      _characteristic = null;
      _connectionController.add(false);
    }
  }

  // ── Cleanup ────────────────────────────────────────────────────
  void dispose() {
    _scanSubscription?.cancel();
    _connectionSubscription?.cancel();
    _connectionController.close();
    _logController.close();
  }
}
