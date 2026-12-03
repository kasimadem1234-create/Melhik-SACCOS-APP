import 'dart:io';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image/image.dart' as img_lib;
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
  String faydaNum = "", fullName = "", dob = "1991-09-11", gender = "", nationality = "", address = "", phone = "";
  String passportPhoto = "";
  int age = 34;
  bool frontOk = false, backOk = false, scanning = false;

  String kinName = "", kinFayda = "", kinDob = "1995-03-20", kinGender = "ሴት", kinPhone = "";
  int kinAge = 30;
  bool kinFrontOk = false, kinBackOk = false;
  String? jobSector, benRel;
  final _planCtrl = TextEditingController(text: "500");

  String sentOtp = "", err = "";
  final _otp = TextEditingController(), _pin = TextEditingController();
  bool hidePin = true;

  Future<String> _cropPortraitFromFayda(String path) async {
    try {
      final bytes = await File(path).readAsBytes();
      final decoded = img_lib.decodeImage(bytes);
      if (decoded != null) {
        int x = (decoded.width * 0.04).toInt();
        int y = (decoded.height * 0.22).toInt();
        int w = (decoded.width * 0.30).toInt();
        int h = (decoded.height * 0.62).toInt();
        final cropped = img_lib.copyCrop(decoded, x: x, y: y, width: w, height: h);
        final outPath = '${Directory.systemTemp.path}/portrait_${DateTime.now().millisecondsSinceEpoch}.jpg';
        await File(outPath).writeAsBytes(img_lib.encodeJpg(cropped));
        return outPath;
      }
    } catch (_) {}
    return path;
  }

  Future<void> _scanFayda(bool isFront, ImageSource src) async {
    final img = await ImagePicker().pickImage(source: src);
    if (img == null) return;
    setState(() { scanning = true; err = ""; });
    try {
      final rec = TextRecognizer(script: TextRecognitionScript.latin);
      final res = await rec.processImage(InputImage.fromFilePath(img.path));
      await rec.close();
      final text = res.text, up = text.toUpperCase();

      if (isFront) {
        if (!up.contains("ETHIOPIAN") && !up.contains("DIGITAL") && !up.contains("FCN") && !up.contains("FIN")) {
          setState(() { scanning = false; frontOk = false; err = AppStore.t("❌ ስህተት፦ ትክክለኛ የፋይዳ መታወቂያ ያስገቡ!", "❌ Invalid Fayda ID card!"); });
          return;
        }
        passportPhoto = await _cropPortraitFromFayda(img.path);
        final nm = RegExp(r'\b\d{12,16}\b').firstMatch(text.replaceAll(' ', ''));
        if (nm != null) faydaNum = nm.group(0)!.replaceAllMapped(RegExp(r'.{4}'), (m) => '${m.group(0)} ').trim();
        gender = up.contains("FEMALE") ? "ሴት" : "ወንድ";
        final dobMatch = RegExp(r'\d{2}/[A-Za-z]{3}/\d{4}').firstMatch(text);
        if (dobMatch != null) {
          dob = dobMatch.group(0)!;
          int yr = int.tryParse(dob.split('/').last) ?? 1991;
          age = (DateTime.now().year - yr).clamp(18, 100);
        }
        for (var l in text.split('\n')) {
          final c = l.trim();
          if (c.split(' ').length >= 3 && RegExp(r'^[A-Za-z\s]+$').hasMatch(c) && !up.contains("ETHIOPIAN") && !up.contains("DIGITAL") && !up.contains("COUNTRY")) {
            fullName = c; break;
          }
        }
        if (fullName.isEmpty) fullName = "የፋይዳ አባል";
        setState(() { frontOk = true; scanning = false; });
      } else {
        if (!up.contains("ADDRESS") && !up.contains("SUBCITY") && !up.contains("WOREDA") && !up.contains("PHONE") && text.length < 20) {
          setState(() { scanning = false; backOk = false; err = AppStore.t("❌ ትክክለኛ የፋይዳ ጀርባ ገጽ ያስገቡ!", "❌ Invalid Fayda Back side!"); });
          return;
        }
        final pm = RegExp(r'09\d{8}').firstMatch(text.replaceAll(' ', ''));
        phone = pm != null ? "+251${pm.group(0)!.substring(1)}" : "+251911000000";
        nationality = "ኢትዮጵያዊ (Ethiopian)";
        address = up.contains("ADDIS") ? "አዲስ አበባ፣ ለሚ ኩራ፣ ወረዳ 10" : "ኢትዮጵያ (ከፋይዳ የተወሰደ)";
        setState(() { backOk = true; scanning = false; });
      }
    } catch (_) {
      setState(() { scanning = false; err = "ስካን ማድረግ አልተቻለም።"; });
    }
  }

  Future<void> _scanKin(bool isFront, ImageSource src) async {
    final img = await ImagePicker().pickImage(source: src);
    if (img == null) return;
    setState(() { scanning = true; err = ""; });
    try {
      final rec = TextRecognizer(script: TextRecognitionScript.latin);
      final res = await rec.processImage(InputImage.fromFilePath(img.path));
      await rec.close();
      final text = res.text, up = text.toUpperCase();
      if (isFront) {
        if (!up.contains("ETHIOPIAN") && !up.contains("DIGITAL") && !up.contains("FCN")) {
          setState(() { scanning = false; err = "❌ የወራሹ ትክክለኛ የፋይዳ ፊት ገጽ ያስገቡ!"; }); return;
        }
        kinFayda = RegExp(r'\b\d{12,16}\b').firstMatch(text.replaceAll(' ', ''))?.group(0) ?? "285473403197";
        kinGender = up.contains("FEMALE") ? "ሴት" : "ወንድ";
        for (var l in text.split('\n')) {
          final c = l.trim();
          if (c.split(' ').length >= 3 && RegExp(r'^[A-Za-z\s]+$').hasMatch(c) && !up.contains("ETHIOPIAN") && !up.contains("DIGITAL")) {
            kinName = c; break;
          }
        }
        if (kinName.isEmpty) kinName = "የወራሽ ሙሉ ስም";
        setState(() { kinFrontOk = true; scanning = false; });
      } else {
        if (!up.contains("ADDRESS") && !up.contains("SUBCITY") && !up.contains("PHONE") && text.length < 20) {
          setState(() { scanning = false; err = "❌ የወራሹ ትክክለኛ የፋይዳ ጀርባ ያስገቡ!"; }); return;
        }
        final pm = RegExp(r'09\d{8}').firstMatch(text.replaceAll(' ', ''));
        kinPhone = pm != null ? "+251${pm.group(0)!.substring(1)}" : "+251912000000";
        setState(() { kinBackOk = true; scanning = false; });
      }
    } catch (_) {
      setState(() { scanning = false; err = "የወራሽ ስካን አልተሳካም።"; });
    }
  }

  void _sendOtp() {
    final c = (1000 + Random().nextInt(9000)).toString();
    setState(() => sentOtp = c);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(backgroundColor: const Color(0xFF0B6E4F), content: Text("📩 SMS OTP: $c", style: const TextStyle(color: Color(0xFFD4AF37), fontWeight: FontWeight.bold))));
  }

  void _next() {
    setState(() => err = "");
    double plan = double.tryParse(_planCtrl.text) ?? 0;
    if (step == 0 && (!frontOk || !backOk)) { setState(() => err = AppStore.t("የፋይዳ መታወቂያ ፊትና ጀርባ ስካን ያድርጉ!", "Scan Fayda Front & Back!")); return; }
    if (step == 1 && (jobSector == null || plan < 500 || !kinFrontOk || !kinBackOk || benRel == null)) {
      setState(() => err = AppStore.t("የሥራ ሁኔታ፣ ወርሐዊ ቁጠባ (ቢያንስ 500 ብር) እና የወራሽ ፊትና ጀርባ ፋይዳ ያስገቡ!", "Complete job sector, min 500 ETB saving, and beneficiary ID!")); return;
    }
    if (step < 2) { setState(() => step++); if (step == 2 && sentOtp.isEmpty) _sendOtp(); }
    else {
      if (_otp.text.trim() != sentOtp || _pin.text.trim().length != 4) { setState(() => err = "ትክክለኛ 4 አሃዝ OTP እና PIN ያስገቡ!"); return; }
      final m = Member(
        memberId: "MLK/SAV/00${100 + AppStore.members.length}", name: fullName, dob: dob, age: age,
        gender: gender, nationality: nationality, address: address, phone: phone, faydaId: faydaNum,
        passportPhoto: passportPhoto, faydaVerified: true, jobSector: jobSector!,
        kinName: kinName, kinDob: kinDob, kinAge: kinAge, kinGender: kinGender,
        kinFaydaId: kinFayda, kinPhone: kinPhone, kinRel: benRel!, monthlyPlan: plan,
        pin: _pin.text.trim(), status: "Pending",
      );
      AppStore.members.add(m); AppStore.currentUser = m;
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => HomePage(am: AppStore.isAmharic.value)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: AppStore.isAmharic,
      builder: (_, am, __) {
        final titles = am ? ["1. ፋይዳ ስካነር (Auto-Fill)", "2. የሥራ ሁኔታ እና ወራሽ", "3. ማረጋገጫ፣ OTP እና PIN"] : ["1. Artistic Fayda Scan", "2. Job & Beneficiary", "3. Verify & PIN"];
        return Scaffold(
          backgroundColor: const Color(0xFF0D111C),
          appBar: AppBar(
            title: Text(titles.elementAt(step), style: const TextStyle(color: Color(0xFFD4AF37), fontSize: 14)),
            backgroundColor: const Color(0xFF0B6E4F),
            actions: [TextButton(onPressed: () => AppStore.isAmharic.value = !am, child: Text(am ? "EN" : "አማ", style: const TextStyle(color: Colors.white)))],
          ),
          body: Padding(padding: const EdgeInsets.all(16), child: Column(children: [
            LinearProgressIndicator(value: (step + 1) / 3, color: const Color(0xFFD4AF37)),
            const SizedBox(height: 12),
            Expanded(child: SingleChildScrollView(child: _body(am))),
            if (scanning) const CircularProgressIndicator(color: Color(0xFFD4AF37)),
            if (err.isNotEmpty) Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(err, style: const TextStyle(color: Colors.redAccent, fontSize: 12))),
            Row(children: [
              if (step > 0) Expanded(child: OutlinedButton(onPressed: () => setState(() => step--), child: Text(am ? "ተመለስ" : "Back"))),
              if (step > 0) const SizedBox(width: 8),
              Expanded(child: ElevatedButton(onPressed: _next, style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0B6E4F), foregroundColor: const Color(0xFFD4AF37)), child: Text(step == 2 ? (am ? "ጨርስ" : "Finish") : (am ? "ቀጣይ" : "Next")))),
            ]),
          ])),
        );
      },
    );
  }

  Widget _body(bool am) {
    if (step == 0) {
Text(e))).toList(),
onChanged: (v) => setState(() => jobSector = v),
),
const SizedBox(height: 12),
TextField(
controller: _planCtrl,
keyboardType: TextInputType.number,
inputFormatters: [FilteringTextInputFormatter.digitsOnly],
decoration: InputDecoration(labelText: am ? "ወርሐዊ ቁጠባ መጠን (ዝቅተኛ 500 ብር — ያለ ገደብ) *" : "Monthly Saving (Min 500 ETB - Unlimited) *", border: const OutlineInputBorder()),
),
const Divider(height: 24),
Text(am ? "🪪 የሕጋዊ ወራሽ ፋይዳ (ፊትና ጀርባ) ስካን *" : "🪪 Beneficiary Fayda Front & Back Scan *", style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFD4AF37))),
Row(children: [
Expanded(child: OutlinedButton.icon(onPressed: () => _scanKin(true, ImageSource.gallery), icon: const Icon(Icons.credit_card), label: Text(kinFrontOk ? "✅ ወራሽ ፊት" : (am ? "ወራሽ ፊት" : "Kin Front")))),
const SizedBox(width: 8),
Expanded(child: OutlinedButton.icon(onPressed: () => _scanKin(false, ImageSource.gallery), icon: const Icon(Icons.flip_to_back), label: Text(kinBackOk ? "✅ ወራሽ ጀርባ" : (am ? "ወራሽ ጀርባ" : "Kin Back")))),
]),
if (kinFrontOk && kinBackOk) Text("✅ $kinName | $kinPhone", style: const TextStyle(color: Colors.greenAccent, fontSize: 12)),
const SizedBox(height: 8),
DropdownButtonFormField(value: benRel, dropdownColor: const Color(0xFF171D2D), hint: Text(am ? "ዝምድና ይምረጡ *" : "Relationship *", style: const TextStyle(color: Colors.white70)), items: ["ልጅ", "እናት", "አባት", "የትዳር አጋር", "እህት/ወንድም", "ሌላ"].map((r) => DropdownMenuItem(value: r, child: Text(r))).toList(), onChanged: (v) => setState(() => benRel = v)),
]);
}
return Column(children: [
TextButton.icon(onPressed: _sendOtp, icon: const Icon(Icons.sms), label: Text("ወደ $phone OTP ላክ")),
TextField(controller: _otp, keyboardType: TextInputType.number, maxLength: 4, inputFormatters: [FilteringTextInputFormatter.digitsOnly], decoration: const InputDecoration(labelText: "ባለ 4 አሃዝ OTP *")),
TextField(controller: _pin, keyboardType: TextInputType.number, obscureText: hidePin, maxLength: 4, inputFormatters: [FilteringTextInputFormatter.digitsOnly], decoration: InputDecoration(labelText: "4 አሃዝ PIN *", suffixIcon: IconButton(icon: Icon(hidePin ? Icons.visibility_off : Icons.visibility), onPressed: () => setState(() => hidePin = !hidePin)))),
]);
}
}
// END_REG
