import 'package:flutter/material.dart';
import 'store.dart';
import 'home.dart';

class RegisterFlowPage extends StatefulWidget {
  final bool am;
  const RegisterFlowPage({super.key, required this.am});
  @override
  State<RegisterFlowPage> createState() => _RegisterFlowPageState();
}

class _RegisterFlowPageState extends State<RegisterFlowPage> {
  int step = 0;
  final _name = TextEditingController();
  final _father = TextEditingController();
  final _grand = TextEditingController();
  String gender = "Male";
  final _phone = TextEditingController();
  final _altPhone = TextEditingController();
  final _fayda = TextEditingController();
  final _job = TextEditingController();
  final _kin = TextEditingController();
  double monthlyPlan = 500;
  final _otp = TextEditingController();
  final _pin = TextEditingController();
  String err = "";

  void _next() {
    setState(() => err = "");
    if (step == 0 && (_name.text.isEmpty || _father.text.isEmpty)) {
      setState(() => err = widget.am ? "ስም እና የአባት ስም ያስገቡ" : "Enter first and father's name");
      return;
    }
    if (step == 1 && _phone.text.length < 9) {
      setState(() => err = widget.am ? "ትክክለኛ ስልክ ቁጥር ያስገቡ" : "Enter valid phone");
      return;
    }
    if (step < 5) {
      setState(() => step++);
    } else {
      if (_otp.text == "123456" && _pin.text.length == 4) {
        final newId = "MLK-0${100 + AppStore.members.length}";
        final m = Member(
          memberId: newId, name: _name.text.trim(), fatherName: _father.text.trim(),
          grandName: _grand.text.trim(), gender: gender, phone: _phone.text.trim(),
          altPhone: _altPhone.text.trim(), faydaId: _fayda.text.trim(), job: _job.text.trim(),
          nextOfKin: _kin.text.trim(), pin: _pin.text.trim(), monthlyPlan: monthlyPlan, status: "Pending",
        );
        AppStore.members.add(m);
        AppStore.currentUser = m;
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => HomePage(am: widget.am)));
      } else {
        setState(() => err = widget.am ? "OTP (123456) እና ባለ 4 አሃዝ PIN ያስገቡ" : "Enter OTP (123456) & 4-digit PIN");
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final am = widget.am;
    final titles = [
      am ? "1. የግል መረጃ (Personal)" : "1. Personal Info",
      am ? "2. አድራሻ (Contact)" : "2. Contact Info",
      am ? "3. ማንነትና ሥራ (KYC)" : "3. Identity & Job",
      am ? "4. ወርሐዊ ቁጠባ ምርጫ" : "4. Monthly Plan",
      am ? "5. ማረጋገጫ (Review)" : "5. Review & Submit",
      am ? "6. OTP እና PIN ማረጋገጫ" : "6. OTP & PIN Setup",
    ];

    return Scaffold(
      appBar: AppBar(title: Text(titles[step]), backgroundColor: const Color(0xFF0B6E4F), foregroundColor: Colors.white),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            LinearProgressIndicator(value: (step + 1) / 6, color: const Color(0xFF0B6E4F)),
            const SizedBox(height: 16),
            Expanded(child: SingleChildScrollView(child: _buildStep(am))),
            if (err.isNotEmpty) Text(err, style: const TextStyle(color: Colors.red, fontSize: 12)),
            const SizedBox(height: 10),
            Row(children: [
              if (step > 0) Expanded(child: OutlinedButton(onPressed: () => setState(() => step--), child: Text(am ? "ተመለስ" : "Back"))),
              if (step > 0) const SizedBox(width: 10),
              Expanded(child: ElevatedButton(
                onPressed: _next,
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0B6E4F), foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 14)),
                child: Text(step == 5 ? (am ? "ምዝገባውን አጠናቅቅ" : "Complete") : (am ? "ቀጣይ" : "Next")),
              )),
            ]),
          ],
        ),
      ),
    );
  }

  Widget _buildStep(bool am) {
    if (step == 0) {
      return Column(children: [
        TextField(controller: _name, decoration: InputDecoration(labelText: am ? "የአባሉ ስም" : "First Name", border: const OutlineInputBorder())),
        const SizedBox(height: 10),
        TextField(controller: _father, decoration: InputDecoration(labelText: am ? "የአባት ስም" : "Father's Name", border: const OutlineInputBorder())),
        const SizedBox(height: 10),
        TextField(controller: _grand, decoration: InputDecoration(labelText: am ? "የአያት ስም" : "Grandfather's Name", border: const OutlineInputBorder())),
        const SizedBox(height: 10),
        DropdownButtonFormField<String>(value: gender, items: ["Male", "Female"].map((g) => DropdownMenuItem(value: g, child: Text(g))).toList(), onChanged: (v) => setState(() => gender = v!), decoration: const InputDecoration(border: OutlineInputBorder())),
      ]);
    } else if (step == 1) {
      return Column(children: [
        TextField(controller: _phone, keyboardType: TextInputType.phone, decoration: InputDecoration(labelText: am ? "ዋና ስልክ ቁጥር (09...)" : "Phone", border: const OutlineInputBorder())),
        const SizedBox(height: 10),
        TextField(controller: _altPhone, keyboardType: TextInputType.phone, decoration: InputDecoration(labelText: am ? "ተለዋጭ ስልክ" : "Alt Phone", border: const OutlineInputBorder())),
      ]);
    } else if (step == 2) {
      return Column(children: [
        TextField(controller: _fayda, decoration: InputDecoration(labelText: am ? "የፋይዳ / ቀበሌ መታወቂያ ቁጥር" : "Fayda / Kebele ID", border: const OutlineInputBorder())),
        const SizedBox(height: 10),
        TextField(controller: _job, decoration: InputDecoration(labelText: am ? "የሥራ ሁኔታ" : "Occupation", border: const OutlineInputBorder())),
        const SizedBox(height: 10),
        TextField(controller: _kin, decoration: InputDecoration(labelText: am ? "የቅርብ ተጠሪ (Next of Kin) ስምና ስልክ" : "Next of Kin", border: const OutlineInputBorder())),
      ]);
    } else if (step == 3) {
      return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(am ? "በየወሩ መቆጠብ የሚፈልጉት መጠን፦ ${monthlyPlan.toStringAsFixed(0)} ብር" : "Monthly Plan: ${monthlyPlan.toStringAsFixed(0)} ETB", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        Slider(value: monthlyPlan, min: 500, max: 10000, divisions: 19, onChanged: (v) => setState(() => monthlyPlan = v)),
        Text(am ? "• መነሻ ክፍያ (መመዝገቢያ 1,000 + ሼር 1,000 + ቁጠባ + 30 ብር) ሲገቡ ይከፍላሉ።" : "Initial fees paid after login.", style: const TextStyle(color: Colors.grey, fontSize: 12)),
      ]);
    } else if (step == 4) {
      return Card(child: Padding(padding: const EdgeInsets.all(14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text("• ስም፦ ${_name.text} ${_father.text} ${_grand.text}"),
        Text("• ስልክ፦ ${_phone.text}"),
        Text("• መታወቂያ፦ ${_fayda.text}"),
        Text("• ወርሐዊ ቁጠባ፦ ${monthlyPlan.toStringAsFixed(0)} ብር"),
      ])));
    } else {
      return Column(children: [
        Text(am ? "ወደ ${_phone.text} የተላከውን ባለ 6 አሃዝ OTP ያስገቡ (ለሙከራ: 123456)" : "Enter OTP sent to phone (Demo: 123456)", style: const TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        TextField(controller: _otp, keyboardType: TextInputType.number, maxLength: 6, decoration: const InputDecoration(labelText: "OTP (123456)", border: OutlineInputBorder())),
        TextField(controller: _pin, keyboardType: TextInputType.number, obscureText: true, maxLength: 4, decoration: InputDecoration(labelText: am ? "አዲስ ባለ 4 አሃዝ PIN ይፍጠሩ" : "Create 4-Digit PIN", border: const OutlineInputBorder())),
      ]);
    }
  }
}
// END_REG
