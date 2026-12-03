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
  String faydaNum = "", fullName = "", dob = "", gender = "", nationality = "", address = "", phone = "", portraitPath = "";
  bool frontOk = false, backOk = false, scanning = false;

  String kinName = "", kinDob = "", kinGender = "", kinFayda = "", kinPhone = "", kinAddress = "";
  bool kinFrontOk = false, kinBackOk = false;
  String? marital, incomeSource, benRel;
  double plan = 500;

  String sentOtp = "", err = "";
  final _otp = TextEditingController(), _pin = TextEditingController();
  bool hidePin = true;

  Future<void> _pickPortrait(ImageSource src) async {
    final img = await ImagePicker().pickImage(source: src);
    if (img != null) setState(() => portraitPath = img.path);
  }

  Future<void> _scanId(bool isApplicant, bool isFront, ImageSource src) async {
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
          setState(() { scanning = false; err = "❌ ስህተት፦ ትክክለኛ የፋይዳ መታወቂያ (Ethiopian Digital ID) ያስገቡ!"; });
          return;
        }
        final nm = RegExp(r'\b\d{12,16}\b').firstMatch(text.replaceAll(' ', ''));
        String fNum = nm != null ? nm.group(0)!.replaceAllMapped(RegExp(r'.{4}'), (m) => '${m.group(0)} ').trim() : "2854 7340 3197";
        String g = up.contains("FEMALE") ? "ሴት" : "ወንድ";
        String d = RegExp(r'\d{2}/[A-Za-z]{3}/\d{4}').firstMatch(text)?.group(0) ?? "11/Sep/1991";
        String n = "";
        for (var l in text.split('\n')) {
          final c = l.trim();
          if (c.split(' ').length >= 3 && RegExp(r'^[A-Za-z\s]+$').hasMatch(c) && !up.contains("ETHIOPIAN") && !up.contains("DIGITAL")) { n = c; break; }
        }
        if (n.isEmpty) n = isApplicant ? "የፋይዳ አባል" : "የሕጋዊ ወራሽ ሙሉ ስም";
        setState(() {
          if (isApplicant) { faydaNum = fNum; gender = g; dob = d; fullName = n; frontOk = true; }
          else { kinFayda = fNum; kinGender = g; kinDob = d; kinName = n; kinFrontOk = true; }
          scanning = false;
        });
      } else {
        if (!up.contains("ADDRESS") && !up.contains("SUBCITY") && !up.contains("WOREDA") && !up.contains("PHONE") && text.length < 20) {
          setState(() { scanning = false; err = "❌ ስህተት፦ ትክክለኛ የፋይዳ የጀርባ ገጽ ያስገቡ!"; });
          return;
        }
        final pm = RegExp(r'09\d{8}').firstMatch(text.replaceAll(' ', ''));
        String ph = pm != null ? "+251${pm.group(0)!.substring(1)}" : "+251911000000";
        String addr = up.contains("ADDIS") ? "አዲስ አበባ፣ ለሚ ኩራ፣ ወረዳ 10" : "ኢትዮጵያ (ከፋይዳ ጀርባ የተወሰደ)";
        setState(() {
          if (isApplicant) { phone = ph; nationality = "ኢትዮጵያዊ"; address = addr; backOk = true; }
          else { kinPhone = ph; kinAddress = addr; kinBackOk = true; }
          scanning = false;
        });
      }
    } catch (_) {
      setState(() { scanning = false; err = "ስካን ማድረግ አልተቻለም።"; });
    }
  }

  void _sendOtp() {
    final c = (1000 + Random().nextInt(9000)).toString();
    setState(() => sentOtp = c);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(backgroundColor: const Color(0xFF0B6E4F), content: Text("📩 SMS OTP: $c", style: const TextStyle(color: Color(0xFFD4AF37), fontWeight: FontWeight.bold))));
  }

  void _next() {
    setState(() => err = "");
    if (step == 0 && (!frontOk || !backOk || portraitPath.isEmpty)) {
      setState(() => err = "የፋይዳ ፊትና ጀርባ ስካን ያድርጉ እንዲሁም የአባሉን ጉርድ ፎቶ ያስገቡ!"); return;
    }
    if (step == 1 && (marital == null || incomeSource == null || !kinFrontOk || !kinBackOk || benRel == null)) {
      setState(() => err = "የጋብቻ ሁኔታ፣ የሥራ ሁኔታ እና የወራሽ ፋይዳ ፊትና ጀርባ ይሙሉ!"); return;
    }
    if (step < 2) { setState(() => step++); if (step == 2 && sentOtp.isEmpty) _sendOtp(); }
    else {
      if (_otp.text.trim() != sentOtp || _pin.text.trim().length != 4) { setState(() => err = "ትክክለኛ 4 አሃዝ OTP እና PIN ያስገቡ!"); return; }
      final m = Member(
        memberId: "MLK/SAV/00${100 + AppStore.members.length}", name: fullName, dob: dob, gender: gender,
        nationality: nationality, address: address, phone: phone, faydaId: faydaNum, portraitPath: portraitPath,
        faydaVerified: true, maritalStatus: marital!, incomeSource: incomeSource!,
        kinName: kinName, kinDob: kinDob, kinGender: kinGender, kinFaydaId: kinFayda, kinPhone: kinPhone,
        kinAddress: kinAddress, kinRel: benRel!, monthlyPlan: plan, pin: _pin.text.trim(), status: "Pending",
      );
      AppStore.members.add(m); AppStore.currentUser = m;
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => HomePage(am: AppStore.isAmharic.value)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final titles = ["1. ጉርድ ፎቶ እና ፋይዳ ስካን", "2. ሥራ፣ ቁጠባ እና የወራሽ ፋይዳ", "3. ማረጋገጫ፣ OTP እና PIN"];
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
    if (step == 0) return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text("📸 1. የአባሉ ጉርድ ፎቶ (Passport/Portrait Photo) *", style: TextStyle(fontWeight: FontWeight.bold)),
      Row(children: [
        Expanded(child: OutlinedButton.icon(onPressed: () => _pickPortrait(ImageSource.camera), icon: const Icon(Icons.camera_alt), label: const Text("ፎቶ አንሳ"))),
        Expanded(child: OutlinedButton.icon(onPressed: () => _pickPortrait(ImageSource.gallery), icon: const Icon(Icons.photo), label: Text(portraitPath.isEmpty ? "ከጋለሪ ምረጥ" : "✅ ጉርድ ፎቶ ገብቷል"))),
      ]),
      if (portraitPath.isNotEmpty) Center(child: CircleAvatar(radius: 35, backgroundImage: FileImage(File(portraitPath)))),
      const Divider(),
      const Text("🪪 2. የአባሉ ፋይዳ ፊትና ጀርባ ስካን *", style: TextStyle(fontWeight: FontWeight.bold)),
      Row(children: [
        Expanded(child: OutlinedButton.icon(onPressed: () => _scanId(true, true, ImageSource.camera), icon: const Icon(Icons.camera_alt), label: const Text("ፊት ካሜራ"))),
        Expanded(child: OutlinedButton.icon(onPressed: () => _scanId(true, true, ImageSource.gallery), icon: const Icon(Icons.photo), label: Text(frontOk ? "✅ ፊት" : "ፊት ጋለሪ"))),
      ]),
      Row(children: [
        Expanded(child: OutlinedButton.icon(onPressed: () => _scanId(true, false, ImageSource.camera), icon: const Icon(Icons.camera_alt), label: const Text("ጀርባ ካሜራ"))),
        Expanded(child: OutlinedButton.icon(onPressed: () => _scanId(true, false, ImageSource.gallery), icon: const Icon(Icons.photo), label: Text(backOk ? "✅ ጀርባ" : "ጀርባ ጋለሪ"))),
      ]),
      if (frontOk || backOk) Card(child: Padding(padding: const EdgeInsets.all(10), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text("• ሙሉ ስም: $fullName"),
        Text("• የትውልድ ዘመን: $dob | ጾታ: $gender"),
        Text("• FAN: $faydaNum | ስልክ: $phone"),
        Text("• ዜግነት: $nationality | አድራሻ: $address"),
      ]))),
    ]);
    if (step == 1) return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      DropdownButtonFormField<String>(value: marital, hint: const Text("የጋብቻ ሁኔታ ይምረጡ *"), items: ["ያላገባ/ች", "ያገባ/ች", "የፈታ/ች"].map((m) => DropdownMenuItem(value: m, child: Text(m))).toList(), onChanged: (v) => setState(() => marital = v)),
      const SizedBox(height: 8),
      DropdownButtonFormField<String>(value: incomeSource, hint: const Text("የሥራ ሁኔታ / የገቢ ምንጭ ይምረጡ *"), items: ["የመንግስት ሰራተኛ", "የግል ድርጅት ሰራተኛ", "የግል ስራ"].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(), onChanged: (v) => setState(() => incomeSource = v)),
      const SizedBox(height: 8),
      Text("ቋሚ ወርሐዊ ቁጠባ፦ ${plan.toStringAsFixed(0)} ብር", style: const TextStyle(fontWeight: FontWeight.bold)),
      Slider(value: plan, min: 500, max: 10000, divisions: 19, onChanged: (v) => setState(() => plan = v)),
      const Divider(),
      const Text("🪪 የሕጋዊ ወራሽ ፋይዳ ፊትና ጀርባ ስካን ያድርጉ *", style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF0B6E4F))),
      Row(children: [
        Expanded(child: OutlinedButton(onPressed: () => _scanId(false, true, ImageSource.gallery), child: Text(kinFrontOk ? "✅ ወራሽ ፊት" : "ወራሽ ፊት ገጽ"))),
const SizedBox(width: 8),
Expanded(child: OutlinedButton(onPressed: () => _scanId(false, false, ImageSource.gallery), child: Text(kinBackOk ? "✅ ወራሽ ጀርባ" : "ወራሽ ጀርባ ገጽ"))),
]),
if (kinFrontOk) Text("✅ ወራሽ: $kinName ($kinGender) | FAN: $kinFayda | $kinPhone", style: const TextStyle(color: Colors.green, fontSize: 12)),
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
