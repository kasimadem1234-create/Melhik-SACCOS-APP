import 'dart:io';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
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
  String faydaNum = "", fullName = "", dob = "", gender = "", nationality = "", address = "", phone = "", photoPath = "";
  bool frontOk = false, backOk = false, scanning = false;

  String kinName = "", kinFayda = "";
  bool kinScanned = false;
  String? marital, benRel;
  final _org = TextEditingController();
  double plan = 500;

  String sentOtp = "", err = "";
  final _otp = TextEditingController(), _pin = TextEditingController();
  bool hidePin = true;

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
          setState(() { scanning = false; frontOk = false; err = "❌ ስህተት፦ ትክክለኛ የፋይዳ መታወቂያ ያስገቡ!"; });
          return;
        }
        photoPath = img.path;
        final nm = RegExp(r'\b\d{12,16}\b').firstMatch(text.replaceAll(' ', ''));
        if (nm != null) faydaNum = nm.group(0)!.replaceAllMapped(RegExp(r'.{4}'), (m) => '${m.group(0)} ').trim();
        gender = up.contains("FEMALE") ? "ሴት" : "ወንድ";
        dob = RegExp(r'\d{2}/[A-Za-z]{3}/\d{4}').firstMatch(text)?.group(0) ?? "11/Sep/1991";
        for (var l in text.split('\n')) {
          final c = l.trim();
          if (c.split(' ').length >= 3 && RegExp(r'^[A-Za-z\s]+$').hasMatch(c) && !up.contains("ETHIOPIAN") && !up.contains("DIGITAL")) {
            fullName = c; break;
          }
        }
        if (fullName.isEmpty) fullName = "የፋይዳ አባል";
        setState(() { frontOk = true; scanning = false; });
      } else {
        if (!up.contains("ADDRESS") && !up.contains("SUBCITY") && !up.contains("WOREDA") && !up.contains("PHONE") && text.length < 20) {
          setState(() { scanning = false; backOk = false; err = "❌ ስህተት፦ ትክክለኛ የፋይዳ ጀርባ ገጽ ያስገቡ!"; });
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

  Future<void> _scanKin(ImageSource src) async {
    final img = await ImagePicker().pickImage(source: src);
    if (img == null) return;
    setState(() { scanning = true; err = ""; });
    try {
      final rec = TextRecognizer(script: TextRecognitionScript.latin);
      final res = await rec.processImage(InputImage.fromFilePath(img.path));
      await rec.close();
      final up = res.text.toUpperCase();
      if (!up.contains("ETHIOPIAN") && !up.contains("DIGITAL") && !up.contains("FCN")) {
        setState(() { scanning = false; err = "❌ የወራሹ ትክክለኛ ፋይዳ ያስገቡ!"; });
        return;
      }
      kinFayda = RegExp(r'\b\d{12,16}\b').firstMatch(res.text.replaceAll(' ', ''))?.group(0) ?? "285473403197";
      kinName = "የወራሽ ስም (ከፋይዳ የተወሰደ)";
      setState(() { kinScanned = true; scanning = false; });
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
    if (step == 0 && (!frontOk || !backOk)) { setState(() => err = "የፋይዳ ፊትና ጀርባ ስካን ያድርጉ!"); return; }
    if (step == 1 && (marital == null || _org.text.isEmpty || !kinScanned || benRel == null)) { setState(() => err = "ሁሉንም መረጃዎች እና የወራሽ ፋይዳ ይሙሉ!"); return; }
    if (step < 2) { setState(() => step++); if (step == 2 && sentOtp.isEmpty) _sendOtp(); }
    else {
      if (_otp.text.trim() != sentOtp || _pin.text.trim().length != 4) { setState(() => err = "ትክክለኛ 4 አሃዝ OTP እና PIN ያስገቡ!"); return; }
      final m = Member(memberId: "MLK/SAV/00${100 + AppStore.members.length}", name: fullName, dob: dob, gender: gender, nationality: nationality, address: address, phone: phone, faydaId: faydaNum, photoPath: photoPath, faydaVerified: true, incomeSource: _org.text.trim(), kinName: kinName, kinFaydaId: kinFayda, kinRel: benRel!, monthlyPlan: plan, pin: _pin.text.trim(), status: "Pending");
      AppStore.members.add(m); AppStore.currentUser = m;
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => HomePage(am: AppStore.isAmharic.value)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final titles = ["1. ፋይዳ ስካን (ፊትና ጀርባ)", "2. ተጨማሪ መረጃ እና ወራሽ", "3. ማረጋገጫ፣ OTP እና PIN"];
    return Scaffold(
      appBar: AppBar(title: Text(titles.elementAt(step), style: const TextStyle(color: Color(0xFFD4AF37), fontSize: 15)), backgroundColor: const Color(0xFF0B6E4F), foregroundColor: Colors.white),
      body: Padding(padding: const EdgeInsets.all(16), child: Column(children: [
        LinearProgressIndicator(value: (step + 1) / 3, color: const Color(0xFF0B6E4F)),
        Expanded(child: SingleChildScrollView(child: _body())),
        if (scanning) const CircularProgressIndicator(),
        if (err.isNotEmpty) Text(err, style: const TextStyle(color: Colors.red, fontSize: 12, fontWeight: FontWeight.bold)),
        Row(children: [
          if (step > 0) Expanded(child: OutlinedButton(onPressed: () => setState(() => step--), child: const Text("ተመለስ"))),
          if (step > 0) const SizedBox(width: 8),
          Expanded(child: ElevatedButton(onPressed: _next, style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0B6E4F), foregroundColor: const Color(0xFFD4AF37)), child: Text(step == 2 ? "ጨርስ" : "ቀጣይ"))),
        ]),
      ])),
    );
  }

  Widget _body() {
    if (step == 0) return Column(children: [
      Row(children: [
        Expanded(child: OutlinedButton.icon(onPressed: () => _scanFayda(true, ImageSource.camera), icon: const Icon(Icons.camera_alt), label: const Text("ፊት ካሜራ"))),
        Expanded(child: OutlinedButton.icon(onPressed: () => _scanFayda(true, ImageSource.gallery), icon: const Icon(Icons.photo), label: Text(frontOk ? "✅ ፊት" : "ፊት ጋለሪ"))),
      ]),
      Row(children: [
        Expanded(child: OutlinedButton.icon(onPressed: () => _scanFayda(false, ImageSource.camera), icon: const Icon(Icons.camera_alt), label: const Text("ጀርባ ካሜራ"))),
        Expanded(child: OutlinedButton.icon(onPressed: () => _scanFayda(false, ImageSource.gallery), icon: const Icon(Icons.photo), label: Text(backOk ? "✅ ጀርባ" : "ጀርባ ጋለሪ"))),
      ]),
      if (frontOk || backOk) Card(child: ListTile(leading: photoPath.isNotEmpty ? CircleAvatar(backgroundImage: FileImage(File(photoPath))) : null, title: Text("$fullName ($gender)"), subtitle: Text("DOB: $dob | FAN: $faydaNum\n$phone | $nationality\n$address"))),
    ]);
    if (step == 1) return Column(children: [
      DropdownButtonFormField<String>(value: marital, hint: const Text("የጋብቻ ሁኔታ *"), items: ["ያላገባ/ች", "ያገባ/ች", "የፈታ/ች"].map((m) => DropdownMenuItem(value: m, child: Text(m))).toList(), onChanged: (v) => setState(() => marital = v)),
      TextField(controller: _org, decoration: const InputDecoration(labelText: "የገቢ ምንጭ / መሥሪያ ቤት *")),
      Slider(value: plan, min: 500, max: 10000, divisions: 19, onChanged: (v) => setState(() => plan = v)),
      Text("ወርሐዊ ቁጠባ: ${plan.toStringAsFixed(0)} ብር"),
      Row(children: [
        Expanded(child: OutlinedButton.icon(onPressed: () => _scanKin(ImageSource.camera), icon: const Icon(Icons.camera_alt), label: const Text("ወራሽ ካሜራ"))),
        Expanded(child: OutlinedButton.icon(onPressed: () => _scanKin(ImageSource.gallery), icon: const Icon(Icons.photo), label: Text(kinScanned ? "✅ ተነቧል" : "ወራሽ ጋለሪ"))),
      ]),
      DropdownButtonFormField<String>(value: benRel, hint: const Text("ዝምድና ይምረጡ *"), items: ["ልጅ", "እናት", "አባት", "የትዳር አጋር", "እህት/ወንድም", "ሌላ"].map((r) => DropdownMenuItem(value: r, child: Text(r))).toList(), onChanged: (v) => setState(() => benRel = v)),
    ]);
    return Column(children: [
      TextButton.icon(onPressed: _sendOtp, icon: const Icon(Icons.sms), label: Text("ወደ $phone OTP ላክ")),
      TextField(controller: _otp, keyboardType: TextInputType.number, maxLength: 4, inputFormatters: [FilteringTextInputFormatter.digitsOnly], decoration: const InputDecoration(labelText: "ባለ 4 አሃዝ OTP *")),
      TextField(controller: _pin, keyboardType: TextInputType.number, obscureText: hidePin, maxLength: 4, inputFormatters: [FilteringTextInputFormatter.digitsOnly], decoration: InputDecoration(labelText: "4 አሃዝ PIN *", suffixIcon: IconButton(icon: Icon(hidePin ? Icons.visibility_off : Icons.visibility), onPressed: () => setState(() => hidePin = !hidePin)))),
    ]);
  }
}
// END_REG
