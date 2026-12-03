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
  final _fayda = TextEditingController();
  String frontImg = "", backImg = "", sentOtp = "", err = "";
  bool frontVerified = false, backVerified = false, scanning = false;

  final _fName = TextEditingController(), _mName = TextEditingController(), _gName = TextEditingController(), _dob = TextEditingController();
  String? gender, marital, region, subCity, woreda, benRel;
  final _phone = TextEditingController(), _org = TextEditingController();
  double plan = 500;
  final _ben = TextEditingController(), _otp = TextEditingController(), _pin = TextEditingController();
  bool hidePin = true;

  Future<void> _scanFaydaCard(bool isFront, ImageSource src) async {
    final img = await ImagePicker().pickImage(source: src);
    if (img == null) return;
    setState(() { scanning = true; err = ""; });

    try {
      final input = InputImage.fromFilePath(img.path);
      final recognizer = TextRecognizer(script: TextRecognitionScript.latin);
      final recognized = await recognizer.processImage(input);
      await recognizer.close();
      final text = recognized.text;
      final upper = text.toUpperCase();

      if (isFront) {
        // የፋይዳ ፊት ገጽ መሆኑን ማረጋገጥ
        bool isFayda = upper.contains("ETHIOPIAN") || upper.contains("DIGITAL") || upper.contains("FCN") || upper.contains("FIN") || upper.contains("NATIONAL ID");
        if (!isFayda) {
          setState(() {
            scanning = false;
            frontVerified = false;
            err = AppStore.t("❌ ስህተት፦ የገባው ፎቶ ትክክለኛ የፋይዳ መታወቂያ (Ethiopian Digital ID) አይደለም! እባክዎ ትክክለኛ የፋይዳ መታወቂያ ያስገቡ።", "❌ Error: Invalid Fayda ID card! Please upload a valid Ethiopian Digital ID.");
          });
          return;
        }
        // ከፋይዳ ፊት ገጽ ላይ FCN/FIN ቁጥር፣ ስም፣ ጾታ እና የትውልድ ቀን ማውጣት
        final numMatch = RegExp(r'\b\d{12,16}\b').firstMatch(text.replaceAll(' ', ''));
        if (numMatch != null) {
          String d = numMatch.group(0)!;
          String fmt = "";
          for (int i = 0; i < d.length; i++) { if (i > 0 && i % 4 == 0) fmt += " "; fmt += d.substring(i, i + 1); }
          _fayda.text = fmt;
        }
        if (upper.contains("FEMALE")) gender = "ሴት";
        else if (upper.contains("MALE")) gender = "ወንድ";

        final dobMatch = RegExp(r'\d{2}/[A-Za-z]{3}/\d{4}').firstMatch(text);
        if (dobMatch != null) _dob.text = dobMatch.group(0)!;

        for (var line in text.split('\n')) {
          final clean = line.trim();
          final words = clean.split(' ');
          if (words.length >= 3 && RegExp(r'^[A-Za-z\s]+$').hasMatch(clean) && !upper.contains("ETHIOPIAN") && !upper.contains("DIGITAL") && !upper.contains("COUNTRY")) {
            _fName.text = words.elementAt(0);
            _mName.text = words.elementAt(1);
            _gName.text = words.elementAt(2);
            break;
          }
        }
        setState(() { frontImg = img.path; frontVerified = true; scanning = false; });
      } else {
        // የፋይዳ ጀርባ ገጽ መሆኑን ማረጋገጥ
        bool isBack = upper.contains("ADDRESS") || upper.contains("SUBCITY") || upper.contains("WOREDA") || upper.contains("PHONE") || upper.contains("FIN") || upper.contains("ETHIOPIA") || text.length > 25;
        if (!isBack) {
          setState(() {
            scanning = false;
            backVerified = false;
            err = AppStore.t("❌ ስህተት፦ የፋይዳ መታወቂያ የጀርባ ገጽ ትክክል አይደለም! እባክዎ ትክክለኛ የፋይዳ ጀርባ ያስገቡ።", "❌ Error: Invalid Fayda ID Back side!");
          });
          return;
        }
        if (upper.contains("ADDIS")) region = "አዲስ አበባ";
        else if (upper.contains("OROMIA")) region = "ኦሮሚያ";
        else if (upper.contains("AMHARA")) region = "አማራ";
        if (upper.contains("LEMI")) subCity = "ለሚ ኩራ";
        else if (upper.contains("BOLE")) subCity = "ቦሌ";
        else if (upper.contains("YEKA")) subCity = "የካ";
        final phMatch = RegExp(r'09\d{8}').firstMatch(text.replaceAll(' ', ''));
        if (phMatch != null) _phone.text = phMatch.group(0)!.substring(1);

        setState(() { backImg = img.path; backVerified = true; scanning = false; });
      }
    } catch (_) {
      setState(() { scanning = false; err = "ስካን ማድረግ አልተቻለም፤ ግልጽ ፎቶ ይጠቀሙ።"; });
    }
  }

  void _sendOtp() {
    final c = (1000 + Random().nextInt(9000)).toString();
    setState(() => sentOtp = c);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(backgroundColor: const Color(0xFF0B6E4F), duration: const Duration(seconds: 8), content: Text("📩 SMS OTP: $c", style: const TextStyle(color: Color(0xFFD4AF37), fontWeight: FontWeight.bold))));
  }

  void _next() {
    setState(() => err = "");
    if (step == 0 && (!frontVerified || !backVerified || _fayda.text.replaceAll(' ', '').length < 12)) {
      setState(() => err = AppStore.t("እባክዎ ትክክለኛ የፋይዳ መታወቂያ ፊትና ጀርባ ስካን ያድርጉ!", "Please scan valid Fayda Front & Back ID!")); return;
    }
    if (step == 1 && (_fName.text.isEmpty || _mName.text.isEmpty || _gName.text.isEmpty || _dob.text.isEmpty || gender == null || marital == null)) {
      setState(() => err = AppStore.t("ሁሉንም የግል መረጃዎች ይሙሉ!", "Fill all personal fields!")); return;
    }
    if (step == 2 && (region == null || subCity == null || woreda == null || !RegExp(r'^[97]\d{8}$').hasMatch(_phone.text.trim()) || _org.text.isEmpty)) {
      setState(() => err = AppStore.t("አድራሻ፣ 9 አሃዝ ስልክ እና የሥራ መረጃ ይሙሉ!", "Fill address, 9-digit phone & income source!")); return;
    }
    if (step == 3 && (_ben.text.isEmpty || benRel == null)) {
      setState(() => err = AppStore.t("የወራሽ ስም እና ዝምድና ይምረጡ!", "Select beneficiary & relationship!")); return;
    }
    if (step < 5) {
      setState(() => step++);
      if (step == 5 && sentOtp.isEmpty) _sendOtp();
    } else {
      if (_otp.text.trim() != sentOtp || _pin.text.trim().length != 4) {
        setState(() => err = AppStore.t("ትክክለኛ 4 አሃዝ OTP እና PIN ያስገቡ!", "Enter valid 4-digit OTP & PIN!")); return;
      }
      final m = Member(
        memberId: "MLK/SAV/00${100 + AppStore.members.length}",
        name: "${_fName.text} ${_mName.text} ${_gName.text}",
        fatherName: _mName.text, dob: _dob.text, gender: gender!,
        phone: "+251${_phone.text.trim()}", faydaId: _fayda.text, faydaVerified: true,
        region: region!, subCity: subCity!, woreda: woreda!, incomeSource: _org.text,
        kinName: _ben.text, kinPhone: benRel!, monthlyPlan: plan, pin: _pin.text.trim(), status: "Pending",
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
        final titles = am ? ["1. ፋይዳ ስካን (Auto-Fill)", "2. የግል መረጃ", "3. አድራሻና ስልክ", "4. ቁጠባና ወራሽ", "5. ማረጋገጫ", "6. OTP እና PIN"] : ["1. Fayda OCR Scan", "2. Personal Info", "3. Address & Phone", "4. Plan & Kin", "5. Review", "6. OTP & PIN"];
        return Scaffold(
          appBar: AppBar(
            title: Text(titles.elementAt(step), style: const TextStyle(color: Color(0xFFD4AF37), fontSize: 15)),
            backgroundColor: const Color(0xFF0B6E4F),
            foregroundColor: Colors.white,
            actions: [IconButton(icon: const Icon(Icons.language, color: Color(0xFFD4AF37)), onPressed: () => AppStore.isAmharic.value = !am)],
          ),
          body: Padding(padding: const EdgeInsets.all(18), child: Column(children: [
            LinearProgressIndicator(value: (step + 1) / 6, color: const Color(0xFF0B6E4F)),
            const SizedBox(height: 12),
            Expanded(child: SingleChildScrollView(child: _body(am))),
            if (scanning) const Padding(padding: EdgeInsets.all(8), child: CircularProgressIndicator()),
            if (err.isNotEmpty) Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(err, style: const TextStyle(color: Colors.red, fontSize: 12, fontWeight: FontWeight.bold))),
            Row(children: [
              if (step > 0) Expanded(child: OutlinedButton(onPressed: () => setState(() => step--), child: Text(am ? "ተመለስ" : "Back"))),
              if (step > 0) const SizedBox(width: 10),
              Expanded(child: ElevatedButton(onPressed: _next, style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0B6E4F), foregroundColor: const Color(0xFFD4AF37)), child: Text(step == 5 ? (am ? "ጨርስ" : "Finish") : (am ? "ቀጣይ" : "Next")))),
            ]),
          ])),
        );
      },
    );
  }

  Widget _body(bool am) {
    if (step == 0) {
      return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(am ? "🪪 የፋይዳ መታወቂያ ፊት ገጽ (Front) *" : "🪪 Fayda Front Side *", style: const TextStyle(fontWeight: FontWeight.bold)),
        Row(children: [
          Expanded(child: OutlinedButton.icon(onPressed: () => _scanFaydaCard(true, ImageSource.camera), icon: const Icon(Icons.camera_alt), label: Text(am ? "በካሜራ ስካን" : "Camera"))),
          const SizedBox(width: 8),
          Expanded(child: OutlinedButton.icon(onPressed: () => _scanFaydaCard(true, ImageSource.gallery), icon: const Icon(Icons.photo), label: Text(frontVerified ? "✅ ፊት ተረጋግጧል" : (am ? "ከጋለሪ ምረጥ" : "Gallery")))),
        ]),
        const SizedBox(height: 12),
        Text(am ? "🪪 የፋይዳ መታወቂያ ጀርባ ገጽ (Back) *" : "🪪 Fayda Back Side *", style: const TextStyle(fontWeight: FontWeight.bold)),
        Row(children: [
style: const TextStyle(fontWeight: FontWeight.bold)),
TextButton.icon(onPressed: _sendOtp, icon: const Icon(Icons.sms), label: const Text("OTP ድጋሚ ላክ")),
TextField(controller: _otp, keyboardType: TextInputType.number, maxLength: 4, inputFormatters: [FilteringTextInputFormatter.digitsOnly], decoration: const InputDecoration(labelText: "ባለ 4 አሃዝ OTP *")),
TextField(controller: _pin, keyboardType: TextInputType.number, obscureText: hidePin, maxLength: 4, inputFormatters: [FilteringTextInputFormatter.digitsOnly], decoration: InputDecoration(labelText: "4 አሃዝ PIN ይፍጠሩ *", suffixIcon: IconButton(icon: Icon(hidePin ? Icons.visibility_off : Icons.visibility), onPressed: () => setState(() => hidePin = !hidePin)))),
]);
}
}
// END_REG
