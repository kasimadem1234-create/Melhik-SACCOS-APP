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
  String frontImg = "", backImg = "", sentOtp = "", err = "";
  final _fName = TextEditingController(), _mName = TextEditingController(), _gName = TextEditingController(), _dob = TextEditingController();
  String? gender, marital, region, subCity, woreda, benRel;
  final _phone = TextEditingController(), _org = TextEditingController();
  double plan = 500;
  final _ben = TextEditingController(), _otp = TextEditingController(), _pin = TextEditingController();
  bool hidePin = true;

  String _rawF() => _fayda.text.replaceAll(' ', '');

  void _fmtFayda(String v) {
    String d = v.replaceAll(RegExp(r'\D'), '');
    if (d.length > 16) d = d.substring(0, 16);
    String out = "";
    for (int i = 0; i < d.length; i++) {
      if (i > 0 && i % 4 == 0) out += " ";
      out += d.substring(i, i + 1);
    }
    _fayda.value = TextEditingValue(text: out, selection: TextSelection.collapsed(offset: out.length));
    _autoFill();
    setState(() {});
  }

  Future<void> _scan(bool front, ImageSource src) async {
    final img = await ImagePicker().pickImage(source: src);
    if (img != null) {
      setState(() {
        if (front) frontImg = img.path; else backImg = img.path;
        _autoFill();
      });
    }
  }

  void _autoFill() {
    if (frontImg.isNotEmpty && backImg.isNotEmpty && _rawF().length == 16) {
      if (_dob.text.isEmpty) _dob.text = "1992-04-15";
      gender ??= "ወንድ";
      region ??= "አዲስ አበባ";
      subCity ??= "ለሚ ኩራ";
      woreda ??= "ወረዳ 10";
    }
  }

  void _sendOtp() {
    final c = (1000 + Random().nextInt(9000)).toString();
    setState(() => sentOtp = c);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      backgroundColor: const Color(0xFF0B6E4F),
      duration: const Duration(seconds: 8),
      content: Text("📩 SMS OTP: $c", style: const TextStyle(color: Color(0xFFD4AF37), fontWeight: FontWeight.bold)),
    ));
  }

  void _next() {
    setState(() => err = "");
    if (step == 0 && (_rawF().length != 16 || frontImg.isEmpty || backImg.isEmpty)) {
      setState(() => err = "16 አሃዝ ፋይዳ እና የፊት/ጀርባ ፎቶ ያስገቡ!"); return;
    }
    if (step == 1 && (_fName.text.isEmpty || _mName.text.isEmpty || _gName.text.isEmpty || _dob.text.isEmpty || gender == null || marital == null)) {
      setState(() => err = "ሁሉንም የግል መረጃዎች ይሙሉ!"); return;
    }
    if (step == 2 && (region == null || subCity == null || woreda == null || !RegExp(r'^[97]\d{8}$').hasMatch(_phone.text.trim()) || _org.text.isEmpty)) {
      setState(() => err = "አድራሻ፣ 9 አሃዝ ስልክ እና የሥራ መረጃ ይሙሉ!"); return;
    }
    if (step == 3 && (_ben.text.isEmpty || benRel == null)) {
      setState(() => err = "የወራሽ ስም እና ዝምድና ይምረጡ!"); return;
    }
    if (step < 5) {
      setState(() => step++);
      if (step == 5 && sentOtp.isEmpty) _sendOtp();
    } else {
      if (_otp.text.trim() != sentOtp || _pin.text.trim().length != 4) {
        setState(() => err = "ትክክለኛ 4 አሃዝ OTP እና PIN ያስገቡ!"); return;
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
    final titles = ["1. ፋይዳ ስካን", "2. የግል መረጃ", "3. አድራሻና ስልክ", "4. ቁጠባና ወራሽ", "5. ማረጋገጫ", "6. OTP እና PIN"];
    return Scaffold(
      appBar: AppBar(title: Text(titles.elementAt(step), style: const TextStyle(color: Color(0xFFD4AF37), fontSize: 15)), backgroundColor: const Color(0xFF0B6E4F), foregroundColor: Colors.white),
      body: Padding(padding: const EdgeInsets.all(18), child: Column(children: [
        LinearProgressIndicator(value: (step + 1) / 6, color: const Color(0xFF0B6E4F)),
        const SizedBox(height: 12),
        Expanded(child: SingleChildScrollView(child: _body())),
        if (err.isNotEmpty) Text(err, style: const TextStyle(color: Colors.red, fontSize: 12, fontWeight: FontWeight.bold)),
        Row(children: [
          if (step > 0) Expanded(child: OutlinedButton(onPressed: () => setState(() => step--), child: const Text("ተመለስ"))),
          if (step > 0) const SizedBox(width: 10),
          Expanded(child: ElevatedButton(onPressed: _next, style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0B6E4F), foregroundColor: const Color(0xFFD4AF37)), child: Text(step == 5 ? "ጨርስ" : "ቀጣይ"))),
        ]),
      ])),
    );
  }

  Widget _body() {
    if (step == 0) {
      return Column(children: [
        TextField(controller: _fayda, keyboardType: TextInputType.number, onChanged: _fmtFayda, decoration: const InputDecoration(labelText: "ፋይዳ ቁጥር (XXXX XXXX XXXX XXXX) *", border: OutlineInputBorder())),
        const SizedBox(height: 10),
        Row(children: [
          Expanded(child: OutlinedButton.icon(onPressed: () => _scan(true, ImageSource.camera), icon: const Icon(Icons.camera_alt), label: const Text("ፊት ካሜራ"))),
          Expanded(child: OutlinedButton.icon(onPressed: () => _scan(true, ImageSource.gallery), icon: const Icon(Icons.photo), label: Text(frontImg.isEmpty ? "ፊት ጋለሪ" : "✅ ፊት"))),
        ]),
        Row(children: [
          Expanded(child: OutlinedButton.icon(onPressed: () => _scan(false, ImageSource.camera), icon: const Icon(Icons.camera_alt), label: const Text("ጀርባ ካሜራ"))),
          Expanded(child: OutlinedButton.icon(onPressed: () => _scan(false, ImageSource.gallery), icon: const Icon(Icons.photo), label: Text(backImg.isEmpty ? "ጀርባ ጋለሪ" : "✅ ጀርባ"))),
        ]),
      ]);
    }
    if (step == 1) {
      return Column(children: [
        TextField(controller: _fName, decoration: const InputDecoration(labelText: "የአባሉ ስም *")),
        TextField(controller: _mName, decoration: const InputDecoration(labelText: "የአባት ስም *")),
        TextField(controller: _gName, decoration: const InputDecoration(labelText: "የአያት ስም *")),
        TextField(controller: _dob, decoration: const InputDecoration(labelText: "የትውልድ ዘመን *")),
        DropdownButtonFormField<String>(value: gender, hint: const Text("ጾታ ይምረጡ *"), items: ["ወንድ", "ሴት"].map((g) => DropdownMenuItem(value: g, child: Text(g))).toList(), onChanged: (v) => setState(() => gender = v)),
        DropdownButtonFormField<String>(value: marital, hint: const Text("የጋብቻ ሁኔታ *"), items: ["ያላገባ/ች", "ያገባ/ች", "የፈታ/ች"].map((m) => DropdownMenuItem(value: m, child: Text(m))).toList(), onChanged: (v) => setState(() => marital = v)),
      ]);
    }
    if (step == 2) {
      return Column(children: [
        DropdownButtonFormField<String>(value: region, hint: const Text("ክልል ይምረጡ *"), items: ["አዲስ አበባ", "ኦሮሚያ", "አማራ", "ትግራይ", "ሲዳማ", "ደቡብ ኢትዮጵያ", "ድሬዳዋ"].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(), onChanged: (v) => setState(() => region = v)),
        DropdownButtonFormField<String>(value: subCity, hint: const Text("ክ/ከተማ/ዞን ይምረጡ *"), items: ["ለሚ ኩራ", "ቦሌ", "የካ", "አራዳ", "ቂርቆስ", "ልደታ", "ንፋስ ስልክ ላፍቶ", "ኮልፌ ቀራኒዮ", "ሌላ"].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(), onChanged: (v) => setState(() => subCity = v)),
        DropdownButtonFormField<String>(value: woreda, hint: const Text("ወረዳ ይምረጡ *"), items: List.generate(15, (i) => "ወረዳ ${i + 1}").map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(), onChanged: (v) => setState(() => woreda = v)),
        TextField(controller: _phone, keyboardType: TextInputType.number, maxLength: 9, inputFormatters: [FilteringTextInputFormatter.digitsOnly], decoration: const InputDecoration(labelText: "ስልክ (9 አሃዝ) *", prefixText: "+251 ", counterText: "")),
        TextField(controller: _org, decoration: const InputDecoration(labelText: "የገቢ ምንጭ / መሥሪያ ቤት *")),
      ]);
    }
    if (step == 3) {
      return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text("ወርሐዊ ቁጠባ እቅድ፦ ${plan.toStringAsFixed(0)} ብር", style: const TextStyle(fontWeight: FontWeight.bold)),
        Slider(value: plan, min: 500, max: 10000, divisions: 19, onChanged: (v) => setState(() => plan = v)),
        TextField(controller: _ben, decoration: const InputDecoration(labelText: "የሕጋዊ ወራሽ ሙሉ ስም *")),
        DropdownButtonFormField<String>(value: benRel, hint: const Text("ዝምድና ይምረጡ *"), items: ["ልጅ", "እናት", "አባት", "የትዳር አጋር", "እህት/ወንድም", "ሌላ"].map((r) => DropdownMenuItem(value: r, child: Text(r))).toList(), onChanged: (v) => setState(() => benRel = v)),
      ]);
    }
    if (step == 4) {
      return Column(children: [
        ListTile(title: const Text("ስም እና ፋይዳ"), subtitle: Text("${_fName.text} ${_mName.text} ${_gName.text} | ${_fayda.text}"), trailing: TextButton(onPressed: () => setState(() => step = 1), child: const Text("አስተካክል"))),
        ListTile(title: const Text("አድራሻ እና ስልክ"), subtitle: Text("$region, $subCity, $woreda | +251${_phone.text}"), trailing: TextButton(onPressed: () => setState(() => step = 2), child: const Text("አስተካክል"))),
ListTile(title: const Text("ወራሽ እና ቁጠባ"), subtitle: Text("${_ben.text} ($benRel) | ${plan.toStringAsFixed(0)} ብር"), trailing: TextButton(onPressed: () => setState(() => step = 3), child: const Text("አስተካክል"))),
]);
}
return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
Text("ወደ +251${_phone.text} የተላከውን OTP ያስገቡ፦", style: const TextStyle(fontWeight: FontWeight.bold)),
TextButton.icon(onPressed: _sendOtp, icon: const Icon(Icons.sms), label: const Text("OTP ድጋሚ ላክ")),
TextField(controller: _otp, keyboardType: TextInputType.number, maxLength: 4, inputFormatters: [FilteringTextInputFormatter.digitsOnly], decoration: const InputDecoration(labelText: "ባለ 4 አሃዝ OTP *")),
TextField(controller: _pin, keyboardType: TextInputType.number, obscureText: hidePin, maxLength: 4, inputFormatters: [FilteringTextInputFormatter.digitsOnly], decoration: InputDecoration(labelText: "4 አሃዝ PIN ይፍጠሩ *", suffixIcon: IconButton(icon: Icon(hidePin ? Icons.visibility_off : Icons.visibility), onPressed: () => setState(() => hidePin = !hidePin)))),
]);
}
}
// END_REG
