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
  final _firstName = TextEditingController();
  final _fatherName = TextEditingController();
  final _grandName = TextEditingController();
  String? gender;
  String? marital;

  String? region;
  String? subCity;
  String? woreda;
  final _phone = TextEditingController();

  final _fayda = TextEditingController();
  String frontIdImg = "";
  String backIdImg = "";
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
    setState(() {});
  }

  Future<void> _pickId(bool isFront) async {
    final img = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (img != null) {
      setState(() {
        if (isFront) frontIdImg = img.path; else backIdImg = img.path;
        if (frontIdImg.isNotEmpty && backIdImg.isNotEmpty && _rawFayda().length == 16) {
          region ??= "አዲስ አበባ";
          subCity ??= "ለሚ ኩራ";
          woreda ??= "ወረዳ 10";
        }
      });
    }
  }

  void _sendOtp() {
    final code = (1000 + Random().nextInt(9000)).toString();
    setState(() => sentOtp = code);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      backgroundColor: const Color(0xFF0B6E4F),
      duration: const Duration(seconds: 8),
      content: Text("📩 SMS ወደ +251${_phone.text} ተልኳል! የማረጋገጫ ኮድ (OTP): $code", style: const TextStyle(color: Color(0xFFD4AF37), fontWeight: FontWeight.bold)),
    ));
  }

  void _next() {
    setState(() => err = "");
    if (step == 0 && (_firstName.text.trim().isEmpty || _fatherName.text.trim().isEmpty || _grandName.text.trim().isEmpty || gender == null || marital == null)) {
      setState(() => err = "እባክዎ ስም፣ የአባት ስም፣ የአያት ስም፣ ጾታ እና የጋብቻ ሁኔታ ይሙሉ!"); return;
    }
    if (step == 1 && (region == null || subCity == null || woreda == null || !_validPhone(_phone.text))) {
      setState(() => err = "ክልል፣ ክ/ከተማ፣ ወረዳ ይምረጡ እና ትክክለኛ 9 አሃዝ ስልክ ያስገቡ!"); return;
    }
    if (step == 2 && (_rawFayda().length != 16 || frontIdImg.isEmpty || backIdImg.isEmpty || _orgName.text.trim().isEmpty || _income.text.trim().isEmpty)) {
      setState(() => err = "ባለ 16 አሃዝ ፋይዳ፣ የፊትና ጀርባ ፎቶ እና የሥራ/ገቢ መረጃ ያስገቡ!"); return;
    }
    if (step == 3 && (_benName.text.trim().isEmpty || benRel == null)) {
      setState(() => err = "የሕጋዊ ወራሽ ሙሉ ስም እና ዝምድና ይምረጡ!"); return;
    }
    if (step < 5) {
      setState(() => step++);
      if (step == 5 && sentOtp.isEmpty) _sendOtp();
    } else {
      if (_otp.text.trim() != sentOtp || sentOtp.isEmpty) {
        setState(() => err = "ወደ ስልክዎ የተላከውን ትክክለኛ ባለ 4 አሃዝ OTP ያስገቡ!"); return;
      }
      if (_pin.text.trim().length != 4) {
        setState(() => err = "የይለፍ ቃል (PIN) 4 አሃዝ ቁጥር ብቻ መሆን አለበት!"); return;
      }
      final newId = "MLK-0${100 + AppStore.members.length}";
      final m = Member(
        memberId: newId,
        name: "${_firstName.text.trim()} ${_fatherName.text.trim()} ${_grandName.text.trim()}",
        gender: gender!, maritalStatus: marital!, phone: "+251${_phone.text.trim()}",
        faydaId: _fayda.text.trim(), faydaVerified: true, region: region!, subCity: subCity!, woreda: woreda!,
        orgName: _orgName.text.trim(), jobTitle: _jobTitle.text.trim(),
        monthlyIncome: double.tryParse(_income.text) ?? 0, monthlyPlan: monthlyPlan,
        shares: plannedShares, beneficiaryName: _benName.text.trim(), beneficiaryRel: benRel!,
        pin: _pin.text.trim(), status: "Pending",
      );
      AppStore.members.add(m);
      AppStore.currentUser = m;
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => HomePage(am: widget.am)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final titles = ["1. የግል መረጃ", "2. አድራሻና ስልክ (+251)", "3. ፋይዳ ካርድ (ፊት/ጀርባ)", "4. ቁጠባ፣ ዕጣ እና ወራሽ", "5. መረጃዎን ያረጋግጡ", "6. OTP እና PIN"];
    return Scaffold(
      appBar: AppBar(title: Text(titles.elementAt(step), style: const TextStyle(color: Color(0xFFD4AF37), fontSize: 15)), backgroundColor: const Color(0xFF0B6E4F), foregroundColor: Colors.white),
      body: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(children: [
          LinearProgressIndicator(value: (step + 1) / 6, color: const Color(0xFF0B6E4F)),
          const SizedBox(height: 12),
          Expanded(child: SingleChildScrollView(child: _body())),
          if (err.isNotEmpty) Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(err, style: const TextStyle(color: Colors.red, fontSize: 12, fontWeight: FontWeight.bold))),
          Row(children: [
            if (step > 0) Expanded(child: OutlinedButton(onPressed: () => setState(() => step--), child: const Text("ተመለስ"))),
            if (step > 0) const SizedBox(width: 10),
            Expanded(child: ElevatedButton(onPressed: _next, style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0B6E4F), foregroundColor: const Color(0xFFD4AF37), padding: const EdgeInsets.symmetric(vertical: 14)), child: Text(step == 4 ? "ትክክል ነው (ቀጥል)" : (step == 5 ? "ምዝገባውን አጠናቅቅ" : "ቀጣይ"), style: const TextStyle(fontWeight: FontWeight.bold)))),
          ]),
        ]),
      ),
    );
  }

  Widget _body() {
    if (step == 0) {
      return Column(children: [
        TextField(controller: _firstName, decoration: const InputDecoration(labelText: "የአባሉ ስም *", border: OutlineInputBorder())),
        const SizedBox(height: 10),
        TextField(controller: _fatherName, decoration: const InputDecoration(labelText: "የአባት ስም *", border: OutlineInputBorder())),
        const SizedBox(height: 10),
        TextField(controller: _grandName, decoration: const InputDecoration(labelText: "የአያት ስም *", border: OutlineInputBorder())),
        const SizedBox(height: 10),
        DropdownButtonFormField<String>(value: gender, hint: const Text("ጾታ ይምረጡ *"), items: ["ወንድ", "ሴት"].map((g) => DropdownMenuItem(value: g, child: Text(g))).toList(), onChanged: (v) => setState(() => gender = v), decoration: const InputDecoration(border: OutlineInputBorder())),
        const SizedBox(height: 10),
        DropdownButtonFormField<String>(value: marital, hint: const Text("የጋብቻ ሁኔታ ይምረጡ *"), items: ["ያላገባ/ች", "ያገባ/ች", "የፈታ/ች"].map((m) => DropdownMenuItem(value: m, child: Text(m))).toList(), onChanged: (v) => setState(() => marital = v), decoration: const InputDecoration(border: OutlineInputBorder())),
      ]);
    } else if (step == 1) {
      return Column(children: [
        DropdownButtonFormField<String>(value: region, hint: const Text("ክልል / ከተማ አስተዳደር ይምረጡ *"), items: ["አዲስ አበባ", "ኦሮሚያ", "አማራ", "ትግራይ", "ሲዳማ", "ደቡብ ኢትዮጵያ", "ድሬዳዋ"].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(), onChanged: (v) => setState(() => region = v), decoration: const InputDecoration(border: OutlineInputBorder())),
        const SizedBox(height: 10),
        DropdownButtonFormField<String>(value: subCity, hint: const Text("ክፍለ ከተማ / ዞን ይምረጡ *"), items: ["ለሚ ኩራ", "ቦሌ", "የካ", "አራዳ", "ቂርቆስ", "ልደታ", "ንፋስ ስልክ ላፍቶ", "ኮልፌ ቀራኒዮ", "አቃቂ ቃሊቲ", "ጉለሌ", "አዲስ ከተማ", "ሌላ ዞን"].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(), onChanged: (v) => setState(() => subCity = v), decoration: const InputDecoration(border: OutlineInputBorder())),
        const SizedBox(height: 10),
        DropdownButtonFormField<String>(value: woreda, hint: const Text("ወረዳ ይምረጡ *"), items: List.generate(15, (i) => "ወረዳ ${i + 1}").map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(), onChanged: (v) => setState(() => woreda = v), decoration: const InputDecoration(border: OutlineInputBorder())),
        const SizedBox(height: 10),
        TextField(controller: _phone, keyboardType: TextInputType.number, maxLength: 9, inputFormatters: [FilteringTextInputFormatter.digitsOnly], decoration: const InputDecoration(labelText: "ሞባይል ስልክ (9 አሃዝ ብቻ) *", prefixText: "+251 ", counterText: "", border: OutlineInputBorder())),
      ]);
    } else if (step == 2) {
      return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        TextField(controller: _fayda, keyboardType: TextInputType.number, onChanged: _formatFayda, decoration: const InputDecoration(labelText: "የፋይዳ መታወቂያ ቁጥር (XXXX XXXX XXXX XXXX) *", prefixIcon: Icon(Icons.badge), border: OutlineInputBorder())),
        const SizedBox(height: 10),
        Row(children: [
          Expanded(child: OutlinedButton.icon(onPressed: () => _pickId(true), icon: const Icon(Icons.credit_card, color: Color(0xFF0B6E4F)), label: Text(frontIdImg.isEmpty ? "ፋይዳ ፊት (Front) *" : "✅ ፊት ገብቷል", style: const TextStyle(fontSize: 12)))),
          const SizedBox(width: 8),
Expanded(child: OutlinedButton.icon(onPressed: () => _pickId(false), icon: const Icon(Icons.flip_to_back, color: Color(0xFF0B6E4F)), label: Text(backIdImg.isEmpty ? "ፋይዳ ጀርባ (Back) *" : "✅ ጀርባ ገብቷል", style: const TextStyle(fontSize: 12)))),
]),
if (frontIdImg.isNotEmpty && backIdImg.isNotEmpty && _rawFayda().length == 16)
Container(padding: const EdgeInsets.all(10), margin: const EdgeInsets.symmetric(vertical: 8), decoration: BoxDecoration(color: Colors.green.shade50, borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.green)),
child: Text("✅ ከፋይዳ መታወቂያው ተነቧል (Auto-Filled)፦\n${_firstName.text} ${_fatherName.text} ${_grandName.text} | $gender | ${_fayda.text}", style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 12))),
const SizedBox(height: 8),
TextField(controller: _orgName, decoration: const InputDecoration(labelText: "የመሥሪያ ቤቱ/ድርጅቱ ስም *", border: OutlineInputBorder())),
const SizedBox(height: 8),
TextField(controller: _jobTitle, decoration: const InputDecoration(labelText: "የሥራ መደብ *", border: OutlineInputBorder())),
const SizedBox(height: 8),
TextField(controller: _income, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: "ወርሐዊ የተጣራ ገቢ (ብር) *", border: OutlineInputBorder())),
]);
} else if (step == 3) {
return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
Text("ቋሚ ወርሐዊ ቁጠባ፦ ${monthlyPlan.toStringAsFixed(0)} ብር", style: const TextStyle(fontWeight: FontWeight.bold)),
Slider(value: monthlyPlan, min: 500, max: 10000, divisions: 19, onChanged: (v) => setState(() => monthlyPlan = v)),
Text("የዕጣ/ሼር ብዛት፦ $plannedShares ዕጣ", style: const TextStyle(fontWeight: FontWeight.bold)),
Slider(value: plannedShares.toDouble(), min: 1, max: 50, divisions: 49, onChanged: (v) => setState(() => plannedShares = v.toInt())),
const Divider(),
const Text("የሕጋዊ ወራሽ (Beneficiary) መረጃ *", style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF0B6E4F))),
const SizedBox(height: 8),
TextField(controller: _benName, decoration: const InputDecoration(labelText: "የወራሽ ሙሉ ስም *", border: OutlineInputBorder())),
const SizedBox(height: 8),
DropdownButtonFormField(value: benRel, hint: const Text("ዝምድና ይምረጡ *"), items: ["ልጅ", "እናት", "አባት", "የትዳር አጋር", "እህት/ወንድም", "ሌላ"].map((r) => DropdownMenuItem(value: r, child: Text(r))).toList(), onChanged: (v) => setState(() => benRel = v), decoration: const InputDecoration(border: OutlineInputBorder())),
]);
} else if (step == 4) {
return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
const Text("መረጃዎን ያረጋግጡ፤ ስህተት ካለ «አስተካክል» ይጫኑ፦", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
_rev("ሙሉ ስም እና ጾታ", "${_firstName.text} ${_fatherName.text} ${_grandName.text} | $gender", 0),
_rev("አድራሻ እና ስልክ", "$region፣ $subCity፣ $woreda | +251${_phone.text}", 1),
_rev("ፋይዳ እና ሥራ", "${_fayda.text} | ${_orgName.text} (${_income.text} ብር)", 2),
_rev("ቁጠባ እና ሕጋዊ ወራሽ", "${monthlyPlan.toStringAsFixed(0)} ብር | $plannedShares ዕጣ | ወራሽ: ${_benName.text} ($benRel)", 3),
]);
} else {
return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
Text("ወደ +251${_phone.text} የተላከውን ባለ 4 አሃዝ OTP ያስገቡ፦", style: const TextStyle(fontWeight: FontWeight.bold)),
TextButton.icon(onPressed: _sendOtp, icon: const Icon(Icons.sms), label: const Text("OTP ኮድ ድጋሚ ላክ (Resend OTP)")),
TextField(controller: _otp, keyboardType: TextInputType.number, maxLength: 4, inputFormatters: [FilteringTextInputFormatter.digitsOnly], decoration: const InputDecoration(labelText: "ባለ 4 አሃዝ OTP ያስገቡ *", border: OutlineInputBorder())),
const SizedBox(height: 10),
TextField(
controller: _pin,
keyboardType: TextInputType.number,
obscureText: hidePin,
maxLength: 4,
inputFormatters: [FilteringTextInputFormatter.digitsOnly],
decoration: InputDecoration(
labelText: "የይለፍ ቃል (4 አሃዝ ቁጥር ብቻ) *",
suffixIcon: IconButton(icon: Icon(hidePin ? Icons.visibility_off : Icons.visibility), onPressed: () => setState(() => hidePin = !hidePin)),
border: const OutlineInputBorder(),
),
),
]);
}
}
Widget _rev(String t, String v, int st) => Card(child: ListTile(dense: true, title: Text(t, style: const TextStyle(fontSize: 11, color: Colors.grey)), subtitle: Text(v, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)), trailing: TextButton(onPressed: () => setState(() => step = st), child: const Text("አስተካክል", style: TextStyle(color: Color(0xFF0B6E4F))))));
}
// END_REG
