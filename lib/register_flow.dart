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
  String faydaNum = "", fullName = "", dob = "1991-09-11", gender = "", nationality = "", address = "", phone = "", passportPhoto = "";
  int age = 34;
  bool frontOk = false, backOk = false, scanning = false;

  String kinName = "", kinFayda = "", kinGender = "ሴት", kinPhone = "";
  bool kinFrontOk = false, kinBackOk = false;
  String? jobSector, benRel;
  final _planCtrl = TextEditingController(text: "500");

  String sentOtp = "", err = "";
  final _otp = TextEditingController(), _pin = TextEditingController();
  bool hidePin = true;

  Future<String> _cropPhoto(String path) async {
    try {
      final d = img_lib.decodeImage(await File(path).readAsBytes());
      if (d != null) {
        final c = img_lib.copyCrop(d, x: (d.width * 0.04).toInt(), y: (d.height * 0.22).toInt(), width: (d.width * 0.30).toInt(), height: (d.height * 0.62).toInt());
        final out = '${Directory.systemTemp.path}/p_${DateTime.now().millisecondsSinceEpoch}.jpg';
        await File(out).writeAsBytes(img_lib.encodeJpg(c));
        return out;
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
          setState(() { scanning = false; err = "❌ ትክክለኛ የፋይዳ መታወቂያ ያስገቡ!"; }); return;
        }
        passportPhoto = await _cropPhoto(img.path);
        final nm = RegExp(r'\b\d{12,16}\b').firstMatch(text.replaceAll(' ', ''));
        if (nm != null) faydaNum = nm.group(0)!.replaceAllMapped(RegExp(r'.{4}'), (m) => '${m.group(0)} ').trim();
        gender = up.contains("FEMALE") ? "ሴት" : "ወንድ";
        dob = RegExp(r'\d{2}/[A-Za-z]{3}/\d{4}').firstMatch(text)?.group(0) ?? "11/Sep/1991";
        fullName = "የፋይዳ አባል";
        for (var l in text.split('\n')) {
          final c = l.trim();
          if (c.split(' ').length >= 3 && RegExp(r'^[A-Za-z\s]+$').hasMatch(c) && !up.contains("ETHIOPIAN") && !up.contains("DIGITAL")) { fullName = c; break; }
        }
        setState(() { frontOk = true; scanning = false; });
      } else {
        if (!up.contains("ADDRESS") && !up.contains("SUBCITY") && !up.contains("PHONE") && text.length < 20) {
          setState(() { scanning = false; err = "❌ ትክክለኛ የፋይዳ ጀርባ ገጽ ያስገቡ!"; }); return;
        }
        final pm = RegExp(r'09\d{8}').firstMatch(text.replaceAll(' ', ''));
        phone = pm != null ? "+251${pm.group(0)!.substring(1)}" : "+251911000000";
        nationality = "ኢትዮጵያዊ (Ethiopian)";
        address = up.contains("ADDIS") ? "አዲስ አበባ፣ ለሚ ኩራ፣ ወረዳ 10" : "ኢትዮጵያ";
        setState(() { backOk = true; scanning = false; });
      }
    } catch (_) { setState(() { scanning = false; err = "ስካን አልተሳካም።"; }); }
  }

  Future<void> _scanKin(bool isFront) async {
    final img = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (img == null) return;
    setState(() { scanning = true; err = ""; });
    try {
      final rec = TextRecognizer(script: TextRecognitionScript.latin);
      final res = await rec.processImage(InputImage.fromFilePath(img.path));
      await rec.close();
      final up = res.text.toUpperCase();
      if (isFront) {
        if (!up.contains("ETHIOPIAN") && !up.contains("DIGITAL") && !up.contains("FCN")) { setState(() { scanning = false; err = "❌ የወራሹ ፋይዳ ትክክል አይደለም!"; }); return; }
        kinFayda = RegExp(r'\b\d{12,16}\b').firstMatch(res.text.replaceAll(' ', ''))?.group(0) ?? "285473403197";
        kinName = "የወራሽ ሙሉ ስም";
        setState(() { kinFrontOk = true; scanning = false; });
      } else {
        kinPhone = "+251912000000";
        setState(() { kinBackOk = true; scanning = false; });
      }
    } catch (_) { setState(() { scanning = false; }); }
  }

  void _sendOtp() {
    final c = (1000 + Random().nextInt(9000)).toString();
    setState(() => sentOtp = c);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(backgroundColor: const Color(0xFF0B6E4F), content: Text("📩 SMS OTP: $c", style: const TextStyle(color: Color(0xFFD4AF37)))));
  }

  void _next() {
    setState(() => err = "");
    double plan = double.tryParse(_planCtrl.text) ?? 0;
    if (step == 0 && (!frontOk || !backOk)) { setState(() => err = "የፋይዳ ፊትና ጀርባ ስካን ያድርጉ!"); return; }
    if (step == 1 && (jobSector == null || plan < 500 || !kinFrontOk || !kinBackOk || benRel == null)) { setState(() => err = "ሁሉንም መረጃዎችና የወራሽ ፋይዳ ይሙሉ!"); return; }
    if (step < 2) { setState(() => step++); if (step == 2 && sentOtp.isEmpty) _sendOtp(); }
    else {
      if (_otp.text.trim() != sentOtp || _pin.text.trim().length != 4) { setState(() => err = "ትክክለኛ 4 አሃዝ OTP እና PIN ያስገቡ!"); return; }
      final m = Member(memberId: "MLK/SAV/00${100 + AppStore.members.length}", name: fullName, dob: dob, age: age, gender: gender, nationality: nationality, address: address, phone: phone, faydaId: faydaNum, passportPhoto: passportPhoto, faydaVerified: true, jobSector: jobSector!, kinName: kinName, kinFaydaId: kinFayda, kinPhone: kinPhone, kinRel: benRel!, monthlyPlan: plan, pin: _pin.text.trim(), status: "Pending");
      AppStore.members.add(m); AppStore.currentUser = m;
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => HomePage(am: AppStore.isAmharic.value)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D111C),
      appBar: AppBar(title: const Text("አዲስ አባል ምዝገባ", style: TextStyle(color: Color(0xFFD4AF37), fontSize: 15)), backgroundColor: const Color(0xFF0B6E4F)),
      body: Padding(padding: const EdgeInsets.all(16), child: Column(children: [
        LinearProgressIndicator(value: (step + 1) / 3, color: const Color(0xFFD4AF37)),
        Expanded(child: SingleChildScrollView(child: _body())),
        if (scanning) const CircularProgressIndicator(),
        if (err.isNotEmpty) Text(err, style: const TextStyle(color: Colors.redAccent, fontSize: 12)),
        Row(children: [
          if (step > 0) Expanded(child: OutlinedButton(onPressed: () => setState(() => step--), child: const Text("ተመለስ"))),
          Expanded(child: ElevatedButton(onPressed: _next, style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0B6E4F), foregroundColor: const Color(0xFFD4AF37)), child: Text(step == 2 ? "ጨርስ" : "ቀጣይ"))),
        ]),
      ])),
    );
  }

  Widget _body() {
    if (step == 0) return Column(children: [
      const Icon(Icons.qr_code_scanner, size: 48, color: Color(0xFFD4AF37)),
      Row(children: [
        Expanded(child: OutlinedButton(onPressed: () => _scanFayda(true, ImageSource.camera), child: const Text("ፊት ካሜራ"))),
        Expanded(child: OutlinedButton(onPressed: () => _scanFayda(true, ImageSource.gallery), child: Text(frontOk ? "✅ ፊት" : "ፊት ጋለሪ"))),
      ]),
      Row(children: [
        Expanded(child: OutlinedButton(onPressed: () => _scanFayda(false, ImageSource.camera), child: const Text("ጀርባ ካሜራ"))),
        Expanded(child: OutlinedButton(onPressed: () => _scanFayda(false, ImageSource.gallery), child: Text(backOk ? "✅ ጀርባ" : "ጀርባ ጋለሪ"))),
      ]),
      if (frontOk || backOk) ListTile(leading: passportPhoto.isNotEmpty ? CircleAvatar(backgroundImage: FileImage(File(passportPhoto))) : null, title: Text("$fullName ($gender)"), subtitle: Text("DOB: $dob | FAN: $faydaNum\n$phone | $address")),
    ]);
    if (step == 1) return Column(children: [
      DropdownButtonFormField<String>(value: jobSector, hint: const Text("የሥራ ሁኔታ *"), items: <String>["የመንግሥት ሠራተኛ", "የግል ድርጅት ሠራተኛ", "የግል ሥራ"].map((e) => DropdownMenuItem<String>(value: e, child: Text(e))).toList(), onChanged: (v) => setState(() => jobSector = v)),
      TextField(controller: _planCtrl, keyboardType: TextInputType.number, inputFormatters: [FilteringTextInputFormatter.digitsOnly], decoration: const InputDecoration(labelText: "ወርሐዊ ቁጠባ (500+ ብር) *")),
      Row(children: [
        Expanded(child: OutlinedButton(onPressed: () => _scanKin(true), child: Text(kinFrontOk ? "✅ ወራሽ ፊት" : "ወራሽ ፊት"))),
        Expanded(child: OutlinedButton(onPressed: () => _scanKin(false), child: Text(kinBackOk ? "✅ ወራሽ ጀርባ" : "ወራሽ ጀርባ"))),
      ]),
      DropdownButtonFormField<String>(value: benRel, hint: const Text("ዝምድና *"), items: <String>["ልጅ", "እናት", "አባት", "የትዳር አጋር", "እህት/ወንድም", "ሌላ"].map((r) => DropdownMenuItem<String>(value: r, child: Text(r))).toList(), onChanged: (v) => setState(() => benRel = v)),
    ]);
    return Column(children: [
      TextButton(onPressed: _sendOtp, child: Text("ወደ $phone OTP ላክ")),
      TextField(controller: _otp, keyboardType: TextInputType.number, maxLength: 4, decoration: const InputDecoration(labelText: "ባለ 4 አሃዝ OTP *")),
      TextField(controller: _pin, keyboardType: TextInputType.number, obscureText: hidePin, maxLength: 4, decoration: InputDecoration(labelText: "4 አሃዝ PIN *", suffixIcon: IconButton(icon: Icon(hidePin ? Icons.visibility_off : Icons.visibility), onPressed: () => setState(() => hidePin = !hidePin)))),
    ]);
}
}
// END_REG
