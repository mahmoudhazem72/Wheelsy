import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:wheelsy_version1_app/core/routing/app_routes.dart';

class CameraScanner extends StatefulWidget {
  const CameraScanner({super.key});

  @override
  State<CameraScanner> createState() => _CameraScannerState();
}

class _CameraScannerState extends State<CameraScanner> {
  bool _isScanned = false;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SizedBox(
        width: 300, 
        height: 300, 
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: MobileScanner(
            onDetect: (capture) {
              if (_isScanned) return;

              final barcode = capture.barcodes.first;
              if (barcode.rawValue != null) {
                setState(() {
                  _isScanned = true;
                });
                debugPrint('Found OTP from QR: ${barcode.rawValue}');
                // Navigate and pass the OTP!
                context.go(AppRoutes.patientRegistration, extra: barcode.rawValue);
              }
            },
          ),
        ),
      ),
    );
  }
}
