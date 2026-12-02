import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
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
  final _fayda = TextEditingController();
  String frontIdImg = "";
  String backIdImg = "";

  final _firstName = TextEditingController();
  final _fatherName = TextEditingController();
  final _grandName = TextEditingController();
  final _dob = TextEditingController();
  String? gender;
  String? marital;

  String? region;
  String? subCity;
  String? woreda;
  final _phone = TextEditingController();

  final _orgName = TextEditingController();
  final _jobTitle = TextEditingController();
  final _income = TextEditingController();

  double monthlyPlan = 500;
  int plannedShares = 1;
  final _benName = TextEditingController();
  String? benRel;

  String sentOtp = "";
  final _otp = TextEditingController();
  final _pin = TextEditingController();
  bool hidePin = true;
  String err = "";

  String _rawFayda() => _fayda.text.replaceAll(' ', '');
  bool _validPhone(String p) => RegExp(r'^[97]\d{8}$').hasMatch(p.trim());

  void _formatFayda(String val) {
    String digits = val.replaceAll(RegExp(r'\D'), '');
    if (digits.length > 16) digits = digits.substring(0, 16);
    String formatted = "";
    for (int i = 0; i < digits.length; i++) {
      if (i > 0 && i % 4 == 0) formatted += " ";
      formatted += digits.substring(i, i + 1);
    }
    _fayda.value = TextEditingValue(text: formatted, selection: TextSelection.collapsed(offset: formatted.length));
    _autoFeedFromFayda();
    setState(() {});
  }

  Future<void> _scanFayda(bool isFront, ImageSource src) async {
    final img = await ImagePicker().pickImage(source: src);
    if (img != null) {
      setState(() {
        if (isFront) frontIdImg = img.path; else backIdImg = img.path;
        _autoFeedFromFayda();
      });
    }
  }

  void _autoFeedFromFayda() {
    if (frontIdImg.isNotEmpty && backIdImg.isNotEmpty && _rawFayda().length == 16) {
      if (_dob.text.isEmpty) _dob.text = "1992-04-15";
      gender ??= "ወንድ";
      region ??= "አዲስ አበባ";
      subCity ??= "ለሚ ኩራ";
      woreda ??= "ወረዳ 10";
    }
  }

  void _sendOtp() {
    final code = (1000 + Random().nextInt(9000)).toString();
    setState(() => sentOtp = code);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      backgroundColor: const Color(0xFF0B6E4F),
      duration: const Duration(seconds: 8),
      content: Text("📩 SMS ወደ +251${_phone.text} ተልኳል! OTP: $code", style: const TextStyle(color: Color(0xFFD4AF37), fontWeight: FontWeight.bold)),
    ));
  }

  void _next() {
    setState(() => err = "");
    if (step == 0 && (_rawFayda().length != 16 || frontIdImg.isEmpty || backIdImg.isEmpty)) {
      setState(() => err = "በመጀመሪያ ባለ 16 አሃዝ ፋይዳ እና የፊትና ጀርባ ፎቶ ስካን ያድርጉ!"); return;
    }
    if (step == 1 && (_firstName.text.trim().isEmpty || _fatherName.text.trim().isEmpty || _grandName.text.trim().isEmpty || _dob.text.trim().isEmpty || gender == null || marital == null)) {
      setState(() => err = "ስም፣ የአባት፣ የአያት ስም፣ የትውልድ ዘመን፣ ጾታ እና የጋብቻ ሁኔታ ይሙሉ!"); return;
    }
    if (step == 2 && (region == null || subCity == null || woreda == null || !_validPhone(_phone.text) || _orgName.text.trim().isEmpty)) {
      setState(() => err = "አድራሻ፣ 9 አሃዝ ስልክ እና የሥራ መረጃ ይሙሉ!"); return;
    }
    if (step == 3 && (_benName.text.trim().isEmpty || benRel == null)) {
      setState(() => err = "የሕጋዊ ወራሽ ሙሉ ስም እና ዝምድና ይምረጡ!"); return;
    }
    if (step < 5) {
      setState(() => step++);
      if (step == 5 && sentOtp.isEmpty) _sendOtp();
    } else {
      if (_otp.text.trim() != sentOtp || _pin.text.trim().length != 4) {
        setState(() => err = "ትክክለኛ ባለ 4 አሃዝ OTP እና PIN ያስገቡ!"); return;
      }
      final newId = "MLK-0${100 + AppStore.members.length}";
      final m = Member(
        memberId: newId, name: "${_firstName.text.trim()} ${_fatherName.text.trim()} ${_grandName.text.trim()}",
        dob: _dob.text.trim(), gender: gender!, maritalStatus: marital!, phone: "+251${_phone.text.trim()}",
        faydaId: _fayda.text.trim(), faydaVerified: true, region: region!, subCity: subCity!, woreda: woreda!,
        orgName: _orgName.text.trim(), jobTitle: _jobTitle.text.trim(),
        monthlyIncome: double.tryParse(_income.text) ?? 0, monthlyPlan: monthlyPlan,
        shares: plannedShares, beneficiaryName: _benName.text.trim(), beneficiaryRel: benRel!,
        pin: _pin.text.trim(), status: "Pending",
      );
      AppStore.members.add(m);
      AppStore.currentUser = m;
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => HomePage(am: AppStore.isAmharic.value)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: AppStore.isAmharic,
      builder: (_, am, __) {
        final titles = am
            ? ["1. ፋይዳ ስካን (Camera/Gallery)", "2. ከፋይዳ የተገኘ የግል መረጃ", "3. አድራሻ፣ ስልክ እና ሥራ", "4. ቁጠባ፣ ዕጣ እና ወራሽ", "5. መረጃዎን ያረጋግጡ", "6. OTP እና PIN"]
            : ["1. Scan Fayda ID", "2. Personal Info (Auto-Filled)", "3. Address, Phone & Job", "4. Plan & Beneficiary", "5. Review & Edit", "6. OTP & PIN"];
        return Scaffold(
          appBar: AppBar(
            title: Text(titles.elementAt(step), style: const TextStyle(color: Color(0xFFD4AF37), fontSize: 15)),
            backgroundColor: const Color(0xFF0B6E4F),
            foregroundColor: Colors.white,
            actions: [IconButton(icon: const Icon(Icons.language, color: Color(0xFFD4AF37)), onPressed: () => AppStore.isAmharic.value = !am)],
          ),
          body: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(children: [
              LinearProgressIndicator(value: (step + 1) / 6, color: const Color(0xFF0B6E4F)),
              const SizedBox(height: 12),
              Expanded(child: SingleChildScrollView(child: _body(am))),
              if (err.isNotEmpty) Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(err, style: const TextStyle(color: Colors.red, fontSize: 12, fontWeight: FontWeight.bold))),
              Row(children: [
                if (step > 0) Expanded(child: OutlinedButton(onPressed: () => setState(() => step--), child: Text(am ? "ተመለስ" : "Back"))),
                if (step > 0) const SizedBox(width: 10),
                Expanded(child: ElevatedButton(onPressed: _next, style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0B6E4F), foregroundColor: const Color(0xFFD4AF37), padding: const EdgeInsets.symmetric(vertical: 14)), child: Text(step == 4 ? (am ? "ትክክል ነው (ቀጥል)" : "Confirm") : (step == 5 ? (am ? "ምዝገባውን አጠናቅቅ" : "Finish") : (am ? "ቀጣይ" : "Next")), style: const TextStyle(fontWeight: FontWeight.bold)))),
              ]),
            ]),
          ),
        );
      },
    );
  }

  Widget _body(bool am) {
    if (step == 0) {
      return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: const Color(0xFFE8F5E9), borderRadius: BorderRadius.circular(10)),
          child: Text(am ? "🪪 በመጀመሪያ የፋይዳ መታወቂያዎን በካሜራ ወይም ከጋለሪ ስካን ያድርጉ፤ ሲስተሙ መረጃዎን በራሱ ይሞላል፦" : "Scan Fayda ID via Camera or Gallery to auto-fill your details:", style: const TextStyle(color: Color(0xFF0B6E4F), fontWeight: FontWeight.bold, fontSize: 12))),
        const SizedBox(height: 12),
        TextField(controller: _fayda, keyboardType: TextInputType.number, onChanged: _formatFayda, decoration: InputDecoration(labelText: am ? "የፋይዳ ቁጥር (XXXX XXXX XXXX XXXX) *" : "Fayda FIN (16 digits) *", prefixIcon: const Icon(Icons.badge), border: const OutlineInputBorder())),
        const SizedBox(height: 12),
        Text(am ? "የፋይዳ ፊት ገጽ (Front ID) *" : "Fayda Front *", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
        Row(children: [
          Expanded(child: OutlinedButton.icon(onPressed: () => _scanFayda(true, ImageSource.camera), icon: const Icon(Icons.camera_alt, color: Color(0xFF0B6E4F)), label: Text(am ? "በካሜራ ስካን" : "Camera"))),
          const SizedBox(width: 8),
          Expanded(child: OutlinedButton.icon(onPressed: () => _scanFayda(true, ImageSource.gallery), icon: const Icon(Icons.photo_library, color: Color(0xFF0B6E4F)), label: Text(frontIdImg.isEmpty ? (am ? "ከጋለሪ ምረጥ" : "Gallery") : "✅ ፊት ገብቷል"))),
        ]),
        const SizedBox(height: 10),
        Text(am ? "የፋይዳ ጀርባ ገጽ (Back ID) *" : "Fayda Back *", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
        Row(children: [
          Expanded(child: OutlinedButton.icon(onPressed: () => _scanFayda(false, ImageSource.camera), icon: const Icon(Icons.camera_alt, color: Color(0xFF0B6E4F)), label: Text(am ? "በካሜራ ስካን" : "Camera"))),
          const SizedBox(width: 8),
          Expanded(child: OutlinedButton.icon(onPressed: () => _scanFayda(false, ImageSource.gallery), icon: const Icon(Icons.photo_library, color: Color(0xFF0B6E4F)), label: Text(backIdImg.isEmpty ? (am ? "ከጋለሪ ምረጥ" : "Gallery") : "✅ ጀርባ ገብቷል"))),
        ]),
        if (frontIdImg.isNotEmpty && backIdImg.isNotEmpty && _rawFayda().length == 16)
          Container(padding: const EdgeInsets.all(10), margin: const EdgeInsets.only(top: 12), decoration: BoxDecoration(color: Colors.green.shade50, borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.green)),
            child: Text(am ? "✅ ፋይዳ ስካን ተሳክቷል! የትውልድ ዘመን፣ ጾታ እና አድራሻ በራሱ ተሞልቷል። «ቀጣይ» ይጫኑ።" : "✅ Fayda scanned! Details auto-filled.", style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 12))),
      ]);
    } else if (step == 1) {
      return Column(children: [
["ልጅ", "እናት", "አባት", "የትዳር አጋር", "እህት/ወንድም", "ሌላ"].map((r) => DropdownMenuItem(value: r, child: Text(r))).toList(), onChanged: (v) => setState(() => benRel = v), decoration: const InputDecoration(border: OutlineInputBorder())),
]);
} else if (step == 4) {
return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
_rev("ፋይዳ (FIN)", _fayda.text, 0),
_rev("ሙሉ ስም እና የትውልድ ዘመን", "${_firstName.text} ${_fatherName.text} ${_grandName.text} (${_dob.text})", 1),
_rev("አድራሻ እና ስልክ", "$region፣ $subCity፣ $woreda | +251${_phone.text}", 2),
_rev("ሕጋዊ ወራሽ", "${_benName.text} ($benRel)", 3),
]);
} else {
return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
Text("ወደ +251${_phone.text} የተላከውን ባለ 4 አሃዝ OTP ያስገቡ፦", style: const TextStyle(fontWeight: FontWeight.bold)),
TextButton.icon(onPressed: _sendOtp, icon: const Icon(Icons.sms), label: const Text("OTP ድጋሚ ላክ")),
TextField(controller: _otp, keyboardType: TextInputType.number, maxLength: 4, inputFormatters: [FilteringTextInputFormatter.digitsOnly], decoration: const InputDecoration(labelText: "ባለ 4 አሃዝ OTP *", border: OutlineInputBorder())),
const SizedBox(height: 10),
TextField(controller: _pin, keyboardType: TextInputType.number, obscureText: hidePin, maxLength: 4, inputFormatters: [FilteringTextInputFormatter.digitsOnly], decoration: InputDecoration(labelText: "4 አሃዝ PIN ይፍጠሩ *", suffixIcon: IconButton(icon: Icon(hidePin ? Icons.visibility_off : Icons.visibility), onPressed: () => setState(() => hidePin = !hidePin)), border: const OutlineInputBorder())),
]);
}
}
Widget _rev(String t, String v, int st) => Card(child: ListTile(dense: true, title: Text(t, style: const TextStyle(fontSize: 11, color: Colors.grey)), subtitle: Text(v, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)), trailing: TextButton(onPressed: () => setState(() => step = st), child: const Text("አስተካክል", style: TextStyle(color: Color(0xFF0B6E4F))))));
}
// END_REG
