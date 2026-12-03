import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class RegStepExtra {
  static Widget step3(bool am, double plan, ValueChanged<double> onPlan, TextEditingController benName, String? benRel, ValueChanged<String?> onRel) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(am ? "ወርሐዊ ቁጠባ እቅድ፦ ${plan.toStringAsFixed(0)} ብር" : "Monthly Plan: ${plan.toStringAsFixed(0)} ETB", style: const TextStyle(fontWeight: FontWeight.bold)),
      Slider(value: plan, min: 500, max: 10000, divisions: 19, onChanged: onPlan),
      const Divider(),
      Text(am ? "የሕጋዊ ወራሽ (Beneficiary) መረጃ *" : "Beneficiary Info *", style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF0B6E4F))),
      const SizedBox(height: 8),
      TextField(controller: benName, decoration: InputDecoration(labelText: am ? "የወራሽ ሙሉ ስም *" : "Beneficiary Name *", border: const OutlineInputBorder())),
      const SizedBox(height: 8),
      DropdownButtonFormField<String>(
        value: benRel,
        hint: Text(am ? "ዝምድና ይምረጡ *" : "Relationship *"),
        items: ["ልጅ", "እናት", "አባት", "የትዳር አጋር", "እህት/ወንድም", "ሌላ"].map((r) => DropdownMenuItem(value: r, child: Text(r))).toList(),
        onChanged: onRel,
        decoration: const InputDecoration(border: OutlineInputBorder()),
      ),
    ]);
  }

  static Widget step5(String phone, VoidCallback onResend, TextEditingController otp, TextEditingController pin, bool hidePin, VoidCallback onTogglePin) {
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text("ወደ +251$phone የተላከውን ባለ 4 አሃዝ OTP ያስገቡ፦", style: const TextStyle(fontWeight: FontWeight.bold)),
      TextButton.icon(onPressed: onResend, icon: const Icon(Icons.sms), label: const Text("OTP ድጋሚ ላክ")),
      TextField(controller: otp, keyboardType: TextInputType.number, maxLength: 4, inputFormatters: [FilteringTextInputFormatter.digitsOnly], decoration: const InputDecoration(labelText: "ባለ 4 አሃዝ OTP *", border: OutlineInputBorder())),
      const SizedBox(height: 10),
      TextField(
        controller: pin, keyboardType: TextInputType.number, obscureText: hidePin, maxLength: 4,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        decoration: InputDecoration(labelText: "4 አሃዝ PIN ይፍጠሩ *", suffixIcon: IconButton(icon: Icon(hidePin ? Icons.visibility_off : Icons.visibility), onPressed: onTogglePin), border: const OutlineInputBorder()),
      ),
    ]);
  }
}
// END_STEPS
