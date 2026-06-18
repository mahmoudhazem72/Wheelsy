import 'package:flutter/material.dart';

class CustomGenderDropDown extends StatefulWidget {
  final ValueChanged<String?> onChanged;
  const CustomGenderDropDown({super.key, required this.onChanged});

  @override
  State<CustomGenderDropDown> createState() => _CustomGenderDropDown();
}

// ---------- Gender Dropdown State ----------
class _CustomGenderDropDown extends State<CustomGenderDropDown> {
  String? selectedGender; // null = no gender selected yet

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: DropdownButtonFormField<String>(
        value: selectedGender,
        hint: Text(
          "Gender",
          style: TextStyle(color: Colors.grey.shade400, fontSize: 16),
        ),
        // Dropdown menu options
        items: ['Male', 'Female', 'Other'].map((g) {
          return DropdownMenuItem(
            value: g,
            child: Text(
              g,
              style: const TextStyle(
                fontSize: 16,
                color: Color(0xFF3E5879),
                fontWeight: FontWeight.w500,
              ),
            ),
          );
        }).toList(),
        // Update UI and send event on change
        onChanged: (v) {
          setState(() => selectedGender = v);
          widget.onChanged(v);
        },
        icon: const Icon(
          Icons.keyboard_arrow_down_rounded,
          color: Color(0xFF3E5879),
          size: 24,
        ),
        dropdownColor: Colors.white,
        decoration: InputDecoration(
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(
            vertical: 18,
            horizontal: 20,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFF3E5879), width: 2),
          ),
        ),
      ),
    );
  }
}
