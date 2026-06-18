import 'package:flutter/material.dart';

class RequestCameraAccessButton extends StatelessWidget {
  const RequestCameraAccessButton({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Camera opened (mock)")),
          );
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF3E5879),
          foregroundColor: Colors.white,
          elevation: 8,
          shadowColor: const Color(0xFF3E5879).withOpacity(0.3),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        child: const Text(
          "Request Camera Access",
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}

