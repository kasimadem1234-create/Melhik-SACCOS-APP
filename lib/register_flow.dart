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
  String faydaNum = "", fullName = "", dob = "1991-09-11", gender = "", nationality = "", address = "", phone = "";
  String passportPhoto = "";
  int age = 34;
  bool frontOk = false, backOk = false, scanning = false;

  String kinName = "", kinFayda = "", kinDob = "1995-03-20", kinGender = "ሴት", kinPhone = "";
  int kinAge = 30;
  bool kinScanned = false;
  String? jobSector, benRel;
  double plan = 500;

  String sentOtp = "", err = "";
  final _otp = TextEditingController(), _pin = TextEditingController();
  bool hidePin = true;

  Future<void> _pickPassportPhoto(ImageSource src) async {
    final img = await ImagePicker().pickImage(source: src);
    if (img != null) setState(() => passportPhoto = img.path);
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
          setState(() { scanning = false; frontOk = false; err = "❌ ትክክለኛ የፋይዳ መታወቂያ ያስገቡ!"; });
          return;
        }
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
          if (c.split(' ').length >= 3 && RegExp(r'^[A-Za-z\s]+$').hasMatch(c) && !up.contains("ETHIOPIAN") && !up.contains("DIGITAL")) {
            fullName = c; break;
          }
        }
        if (fullName.isEmpty) fullName = "የፋይዳ አባል";
        setState(() { frontOk = true; scanning = false; });
      } else {
        if (!up.contains("ADDRESS") && !up.contains("SUBCITY") && !up.contains("WOREDA") && !up.contains("PHONE") && text.length < 20) {
          setState(() { scanning = false; backOk = false; err = "❌ ትክክለኛ የፋይዳ ጀርባ ገጽ ያስገቡ!"; });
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
      kinGender = up.contains("FEMALE") ? "ሴት" : "ወንድ";
      kinName = "የወራሽ ሙሉ ስም (ከፋይዳ)";
      kinPhone = "+251912000000";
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
    if (step == 0 && (!frontOk || !backOk || passportPhoto.isEmpty)) {
      setState(() => err = "የፋይዳ ፊትና ጀርባ ስካን ያድርጉ እንዲሁም የአባሉን ጉርድ ፎቶ ያስገቡ!"); return;
    }
    if (step == 1 && (jobSector == null || !kinScanned || benRel == null)) {
      setState(() => err = "የሥራ ሁኔታ ይምረጡ እና የወራሽ ፋይዳ ስካን ያጠናቅቁ!"); return;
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
    final titles = ["1. ፋይዳ ስካን እና ጉርድ ፎቶ", "2. የሥራ ሁኔታ እና ወራሽ", "3. ማረጋገጫ፣ OTP እና PIN"];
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
    if (step == 0) return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const Text("📸 1. የአባሉ ጉርድ ፎቶ (Passport Photo) *", style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF0B6E4F))),
      Row(children: [
        Expanded(child: OutlinedButton.icon(onPressed: () => _pickPassportPhoto(ImageSource.camera), icon: const Icon(Icons.camera_alt), label: const Text("ጉርድ ፎቶ አንሳ"))),
        const SizedBox(width: 8),
        Expanded(child: OutlinedButton.icon(onPressed: () => _pickPassportPhoto(ImageSource.gallery), icon: const Icon(Icons.portrait), label: Text(passportPhoto.isEmpty ? "ከጋለሪ ምረጥ" : "✅ ጉርድ ፎቶ ገብቷል"))),
      ]),
      const SizedBox(height: 10),
      const Text("🪪 2. የፋይዳ መታወቂያ ፊትና ጀርባ ስካን *", style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF0B6E4F))),
      Row(children: [
        Expanded(child: OutlinedButton.icon(onPressed: () => _scanFayda(true, ImageSource.camera), icon: const Icon(Icons.camera_alt), label: const Text("ፊት ካሜራ"))),
        Expanded(child: OutlinedButton.icon(onPressed: () => _scanFayda(true, ImageSource.gallery), icon: const Icon(Icons.photo), label: Text(frontOk ? "✅ ፊት" : "ፊት ጋለሪ"))),
      ]),
      Row(children: [
        Expanded(child: OutlinedButton.icon(onPressed: () => _scanFayda(false, ImageSource.camera), icon: const Icon(Icons.camera_alt), label: const Text("ጀርባ ካሜራ"))),
        Expanded(child: OutlinedButton.icon(onPressed: () => _scanFayda(false, ImageSource.gallery), icon: const Icon(Icons.photo), label: Text(backOk ? "✅ ጀርባ" : "ጀርባ ጋለሪ"))),
      ]),
      if (frontOk || backOk) Card(child: ListTile(leading: passportPhoto.isNotEmpty ? CircleAvatar(backgroundImage: FileImage(File(passportPhoto))) : null, title: Text("$fullName ($gender | ዕድሜ: $age)"), subtitle: Text("DOB: $dob | FAN: $faydaNum\n$phone | $address"))),
    ]);
    if (step == 1) return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      DropdownButtonFormField<String>(
        value: jobSector,
        hint: const Text("የሥራ ሁኔታ / የገቢ ምንጭ ይምረጡ *"),
        items: ["የመንግሥት ሠራተኛ", "የግል ድርጅት ሠራተኛ", "የግል ሥራ"].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
        onChanged: (v) => setState(() => jobSector = v),
      ),
      const SizedBox(height: 10),
      Text("ወርሐዊ ቁጠባ እቅድ: ${plan.toStringAsFixed(0)} ብር", style: const TextStyle(fontWeight: FontWeight.bold)),
Slider(value: plan, min: 500, max: 10000, divisions: 19, onChanged: (v) => setState(() => plan = v)),
const Divider(),
const Text("🪪 የሕጋዊ ወራሽ ፋይዳ ስካን *", style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF0B6E4F))),
Row(children: [
Expanded(child: OutlinedButton.icon(onPressed: () => _scanKin(ImageSource.camera), icon: const Icon(Icons.camera_alt), label: const Text("ወራሽ ካሜራ"))),
Expanded(child: OutlinedButton.icon(onPressed: () => _scanKin(ImageSource.gallery), icon: const Icon(Icons.photo), label: Text(kinScanned ? "✅ ተነቧል" : "ወራሽ ጋለሪ"))),
]),
DropdownButtonFormField(value: benRel, hint: const Text("ዝምድና ይምረጡ *"), items: ["ልጅ", "እናት", "አባት", "የትዳር አጋር", "እህት/ወንድም", "ሌላ"].map((r) => DropdownMenuItem(value: r, child: Text(r))).toList(), onChanged: (v) => setState(() => benRel = v)),
]);
return Column(children: [
TextButton.icon(onPressed: _sendOtp, icon: const Icon(Icons.sms), label: Text("ወደ $phone OTP ላክ")),
TextField(controller: _otp, keyboardType: TextInputType.number, maxLength: 4, inputFormatters: [FilteringTextInputFormatter.digitsOnly], decoration: const InputDecoration(labelText: "ባለ 4 አሃዝ OTP *")),
TextField(controller: _pin, keyboardType: TextInputType.number, obscureText: hidePin, maxLength: 4, inputFormatters: [FilteringTextInputFormatter.digitsOnly], decoration: InputDecoration(labelText: "4 አሃዝ PIN *", suffixIcon: IconButton(icon: Icon(hidePin ? Icons.visibility_off : Icons.visibility), onPressed: () => setState(() => hidePin = !hidePin)))),
]);
}
}
// END_REG
