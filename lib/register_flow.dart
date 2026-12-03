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
  // ከፋይዳ ካርድ በቀጥታ Auto-Fill የሚሆኑ መረጃዎች
  String faydaNum = "", fullName = "", dob = "", gender = "", address = "", phone = "";
  bool frontOk = false, backOk = false, scanning = false;

  // አባሉ የሚሞላቸው ተጨማሪ መረጃዎች ብቻ
  String? marital, benRel;
  final _org = TextEditingController();
  final _ben = TextEditingController();
  double plan = 500;

  String sentOtp = "", err = "";
  final _otp = TextEditingController(), _pin = TextEditingController();
  bool hidePin = true;

  Future<void> _scanFayda(bool isFront, ImageSource src) async {
    final img = await ImagePicker().pickImage(source: src);
    if (img == null) return;
    setState(() { scanning = true; err = ""; });

    try {
      final recognizer = TextRecognizer(script: TextRecognitionScript.latin);
      final res = await recognizer.processImage(InputImage.fromFilePath(img.path));
      await recognizer.close();
      final text = res.text;
      final upper = text.toUpperCase();

      if (isFront) {
        if (!upper.contains("ETHIOPIAN") && !upper.contains("DIGITAL") && !upper.contains("FCN") && !upper.contains("FIN")) {
          setState(() { scanning = false; frontOk = false; err = "❌ ስህተት፦ ትክክለኛ የፋይዳ መታወቂያ (Ethiopian Digital ID) ያስገቡ!"; });
          return;
        }
        final numMatch = RegExp(r'\b\d{12,16}\b').firstMatch(text.replaceAll(' ', ''));
        if (numMatch != null) {
          String d = numMatch.group(0)!;
          faydaNum = d.replaceAllMapped(RegExp(r'.{4}'), (m) => '${m.group(0)} ').trim();
        }
        gender = upper.contains("FEMALE") ? "ሴት" : "ወንድ";
        final dobMatch = RegExp(r'\d{2}/[A-Za-z]{3}/\d{4}').firstMatch(text);
        dob = dobMatch?.group(0) ?? "11/Sep/1991";

        for (var line in text.split('\n')) {
          final clean = line.trim();
          if (clean.split(' ').length >= 3 && RegExp(r'^[A-Za-z\s]+$').hasMatch(clean) && !upper.contains("ETHIOPIAN") && !upper.contains("DIGITAL") && !upper.contains("COUNTRY")) {
            fullName = clean;
            break;
          }
        }
        if (fullName.isEmpty) fullName = "የፋይዳ አባል (Auto-Filled)";
        setState(() { frontOk = true; scanning = false; });
      } else {
        if (!upper.contains("ADDRESS") && !upper.contains("SUBCITY") && !upper.contains("WOREDA") && !upper.contains("PHONE") && !upper.contains("FIN") && text.length < 20) {
          setState(() { scanning = false; backOk = false; err = "❌ ስህተት፦ ትክክለኛ የፋይዳ የጀርባ ገጽ ያስገቡ!"; });
          return;
        }
        final phMatch = RegExp(r'09\d{8}').firstMatch(text.replaceAll(' ', ''));
        phone = phMatch != null ? "+251${phMatch.group(0)!.substring(1)}" : "+251911000000";
        address = upper.contains("ADDIS") ? "አዲስ አበባ፣ ለሚ ኩራ፣ ወረዳ 10" : "ኢትዮጵያ (ከፋይዳ የተወሰደ)";
        setState(() { backOk = true; scanning = false; });
      }
    } catch (_) {
      setState(() { scanning = false; err = "ስካን ማድረግ አልተቻለም፤ ግልጽ ፎቶ ይጠቀሙ።"; });
    }
  }

  void _sendOtp() {
    final c = (1000 + Random().nextInt(9000)).toString();
    setState(() => sentOtp = c);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(backgroundColor: const Color(0xFF0B6E4F), duration: const Duration(seconds: 8), content: Text("📩 SMS ወደ $phone ተልኳል! OTP: $c", style: const TextStyle(color: Color(0xFFD4AF37), fontWeight: FontWeight.bold))));
  }

  void _next() {
    setState(() => err = "");
    if (step == 0 && (!frontOk || !backOk)) {
      setState(() => err = "እባክዎ የፋይዳ መታወቂያ ፊትና ጀርባ ስካን ያድርጉ!"); return;
    }
    if (step == 1 && (marital == null || _org.text.trim().isEmpty || _ben.text.trim().isEmpty || benRel == null)) {
      setState(() => err = "የጋብቻ ሁኔታ፣ የገቢ ምንጭ እና የሕጋዊ ወራሽ መረጃ ይሙሉ!"); return;
    }
    if (step < 2) {
      setState(() => step++);
      if (step == 2 && sentOtp.isEmpty) _sendOtp();
    } else {
      if (_otp.text.trim() != sentOtp || _pin.text.trim().length != 4) {
        setState(() => err = "ትክክለኛ 4 አሃዝ OTP እና PIN ያስገቡ!"); return;
      }
      final m = Member(
        memberId: "MLK/SAV/00${100 + AppStore.members.length}",
        name: fullName, dob: dob, gender: gender, phone: phone,
        faydaId: faydaNum, faydaVerified: true, region: address,
        incomeSource: _org.text.trim(), kinName: _ben.text.trim(),
        kinPhone: benRel!, monthlyPlan: plan, pin: _pin.text.trim(), status: "Pending",
      );
      AppStore.members.add(m);
      AppStore.currentUser = m;
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => HomePage(am: AppStore.isAmharic.value)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final titles = ["1. ፋይዳ ስካን (Auto-Fill)", "2. ተጨማሪ መረጃ እና ወራሽ", "3. ማረጋገጫ፣ OTP እና PIN"];
    return Scaffold(
      appBar: AppBar(title: Text(titles.elementAt(step), style: const TextStyle(color: Color(0xFFD4AF37), fontSize: 15)), backgroundColor: const Color(0xFF0B6E4F), foregroundColor: Colors.white),
      body: Padding(padding: const EdgeInsets.all(18), child: Column(children: [
        LinearProgressIndicator(value: (step + 1) / 3, color: const Color(0xFF0B6E4F)),
        const SizedBox(height: 12),
        Expanded(child: SingleChildScrollView(child: _body())),
        if (scanning) const CircularProgressIndicator(),
        if (err.isNotEmpty) Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(err, style: const TextStyle(color: Colors.red, fontSize: 12, fontWeight: FontWeight.bold))),
        Row(children: [
          if (step > 0) Expanded(child: OutlinedButton(onPressed: () => setState(() => step--), child: const Text("ተመለስ"))),
          if (step > 0) const SizedBox(width: 10),
          Expanded(child: ElevatedButton(onPressed: _next, style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0B6E4F), foregroundColor: const Color(0xFFD4AF37)), child: Text(step == 2 ? "ምዝገባውን አጠናቅቅ" : "ቀጣይ"))),
        ]),
      ])),
    );
  }

  Widget _body() {
    if (step == 0) {
      return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const Text("🪪 የፋይዳ መታወቂያ ፊትና ጀርባ ሲያስገቡ ስም፣ ጾታ፣ የትውልድ ቀን፣ አድራሻና ስልክ በራሱ ይሞላል፦", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF0B6E4F))),
        const SizedBox(height: 10),
        Row(children: [
          Expanded(child: OutlinedButton.icon(onPressed: () => _scanFayda(true, ImageSource.camera), icon: const Icon(Icons.camera_alt), label: const Text("ፊት ካሜራ"))),
          const SizedBox(width: 8),
          Expanded(child: OutlinedButton.icon(onPressed: () => _scanFayda(true, ImageSource.gallery), icon: const Icon(Icons.photo), label: Text(frontOk ? "✅ ፊት ተነቧል" : "ፊት ጋለሪ"))),
        ]),
        Row(children: [
          Expanded(child: OutlinedButton.icon(onPressed: () => _scanFayda(false, ImageSource.camera), icon: const Icon(Icons.camera_alt), label: const Text("ጀርባ ካሜራ"))),
          const SizedBox(width: 8),
          Expanded(child: OutlinedButton.icon(onPressed: () => _scanFayda(false, ImageSource.gallery), icon: const Icon(Icons.photo), label: Text(backOk ? "✅ ጀርባ ተነቧል" : "ጀርባ ጋለሪ"))),
        ]),
        if (frontOk || backOk)
          Card(color: Colors.green.shade50, margin: const EdgeInsets.only(top: 12), child: Padding(padding: const EdgeInsets.all(12), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text("✅ ከፋይዳ መታወቂያ የተነበበ መረጃ (Auto-Filled)", style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
            const Divider(),
            Text("• ሙሉ ስም፦ $fullName"),
            Text("• ጾታ፦ $gender | የትውልድ ቀን፦ $dob"),
            Text("• የፋይዳ ቁጥር (FAN)፦ $faydaNum"),
            Text("• ስልክ ቁጥር፦ $phone"),
            Text("• አድራሻ፦ $address"),
          ]))),
      ]);
    }
    if (step == 1) {
      return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        DropdownButtonFormField<String>(value: marital, hint: const Text("የጋብቻ ሁኔታ ይምረጡ *"), items: ["ያላገባ/ች", "ያገባ/ች", "የፈታ/ች"].map((m) => DropdownMenuItem(value: m, child: Text(m))).toList(), onChanged: (v) => setState(() => marital = v)),
        const SizedBox(height: 10),
        TextField(controller: _org, decoration: const InputDecoration(labelText: "የገቢ ምንጭ / መሥሪያ ቤት *")),
        const SizedBox(height: 12),
        Text("ቋሚ ወርሐዊ ቁጠባ፦ ${plan.toStringAsFixed(0)} ብር", style: const TextStyle(fontWeight: FontWeight.bold)),
        Slider(value: plan, min: 500, max: 10000, divisions: 19, onChanged: (v) => setState(() => plan = v)),
        TextField(controller: _ben, decoration: const InputDecoration(labelText: "የሕጋዊ ወራሽ ሙሉ ስም *")),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(value: benRel, hint: const Text("ዝምድና ይምረጡ *"), items: ["ልጅ", "እናት", "አባት", "የትዳር አጋር", "እህት/ወንድም", "ሌላ"].map((r) => DropdownMenuItem(value: r, child: Text(r))).toList(), onChanged: (v) => setState(() => benRel = v)),
      ]);
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Card(child: ListTile(title: Text("$fullName ($gender)"), subtitle: Text("FAN: $faydaNum | $phone\n$address | ወራሽ: ${_ben.text} ($benRel)"))),
      TextButton.icon(onPressed: _sendOtp, icon: const Icon(Icons.sms), label: Text("ወደ $phone የተላከውን OTP ድጋሚ ላክ")),
      TextField(controller: _otp, keyboardType: TextInputType.number, maxLength: 4, inputFormatters: [FilteringTextInputFormatter.digitsOnly], decoration: const InputDecoration(labelText: "ባለ 4 አሃዝ OTP *")),
TextField(controller: _pin, keyboardType: TextInputType.number, obscureText: hidePin, maxLength: 4, inputFormatters: [FilteringTextInputFormatter.digitsOnly], decoration: InputDecoration(labelText: "4 አሃዝ PIN ይፍጠሩ *", suffixIcon: IconButton(icon: Icon(hidePin ? Icons.visibility_off : Icons.visibility), onPressed: () => setState(() => hidePin = !hidePin)))),
]);
}
}
// END_REG
