import 'package:flutter/material.dart';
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
  final _fullName = TextEditingController();
  String gender = "ወንድ";
  String marital = "ያላገባ/ች";
  final _phone = TextEditingController();
  final _fayda = TextEditingController();
  final _region = TextEditingController(text: "አዲስ አበባ");
  final _subCity = TextEditingController();
  final _woreda = TextEditingController();
  final _orgName = TextEditingController();
  final _jobTitle = TextEditingController();
  final _income = TextEditingController();
  double monthlyPlan = 500;
  int plannedShares = 1;
  final _benName = TextEditingController();
  final _benRel = TextEditingController();
  final _otp = TextEditingController();
  final _pin = TextEditingController();
  String err = "";

  bool _validPhone(String p) => RegExp(r'^[97]\d{8}$').hasMatch(p.trim());
  bool _validFayda(String f) => RegExp(r'^\d{16}$').hasMatch(f.trim());

  void _next() {
    setState(() => err = "");
    if (step == 0 && _fullName.text.trim().isEmpty) { setState(() => err = "ሙሉ ስም (ከነአያት) ያስገቡ"); return; }
    if (step == 1 && (!_validPhone(_phone.text) || !_validFayda(_fayda.text))) {
      setState(() => err = "ስልክ (9XXXXXXXX) እና ባለ 16 አሃዝ ፋይዳ (FIN) በትክክል ያስገቡ!"); return;
    }
    if (step < 5) {
      setState(() => step++);
    } else {
      if (_otp.text.trim() == "123456" && _pin.text.trim().length == 4) {
        final newId = "MLK-0${100 + AppStore.members.length}";
        final m = Member(
          memberId: newId, name: _fullName.text.trim(), gender: gender, maritalStatus: marital,
          phone: "+251${_phone.text.trim()}", faydaId: _fayda.text.trim(), faydaVerified: true,
          region: _region.text.trim(), subCity: _subCity.text.trim(), woreda: _woreda.text.trim(),
          orgName: _orgName.text.trim(), jobTitle: _jobTitle.text.trim(),
          monthlyIncome: double.tryParse(_income.text) ?? 0, monthlyPlan: monthlyPlan,
          shares: plannedShares, beneficiaryName: _benName.text.trim(), beneficiaryRel: _benRel.text.trim(),
          pin: _pin.text.trim(), status: "Pending",
        );
        AppStore.members.add(m);
        AppStore.currentUser = m;
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => HomePage(am: widget.am)));
      } else {
        setState(() => err = "ትክክለኛ OTP (123456) እና ባለ 4 አሃዝ PIN ያስገቡ");
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final titles = ["1. የግል መረጃ", "2. አድራሻና ፋይዳ (16-Digit)", "3. የሥራና ገቢ መረጃ", "4. ቁጠባ፣ ዕጣ እና ወራሽ", "5. ቃል መሐላና ማረጋገጫ", "6. OTP እና PIN"];
    return Scaffold(
      appBar: AppBar(title: Text(titles.elementAt(step), style: const TextStyle(color: Color(0xFFD4AF37), fontSize: 16)), backgroundColor: const Color(0xFF0B6E4F), foregroundColor: Colors.white),
      body: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(children: [
          LinearProgressIndicator(value: (step + 1) / 6, color: const Color(0xFF0B6E4F)),
          const SizedBox(height: 14),
          Expanded(child: SingleChildScrollView(child: _body())),
          if (err.isNotEmpty) Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(err, style: const TextStyle(color: Colors.red, fontSize: 12, fontWeight: FontWeight.bold))),
          Row(children: [
            if (step > 0) Expanded(child: OutlinedButton(onPressed: () => setState(() => step--), child: const Text("ተመለስ"))),
            if (step > 0) const SizedBox(width: 10),
            Expanded(child: ElevatedButton(onPressed: _next, style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0B6E4F), foregroundColor: const Color(0xFFD4AF37), padding: const EdgeInsets.symmetric(vertical: 14)), child: Text(step == 4 ? "ቃል ገብቼ አረጋግጣለሁ" : (step == 5 ? "ምዝገባውን አጠናቅቅ" : "ቀጣይ"), style: const TextStyle(fontWeight: FontWeight.bold)))),
          ]),
        ]),
      ),
    );
  }

  Widget _body() {
    if (step == 0) {
      return Column(children: [
        TextField(controller: _fullName, decoration: const InputDecoration(labelText: "ሙሉ ስም (ከነአያት)", border: OutlineInputBorder())),
        const SizedBox(height: 10),
        DropdownButtonFormField<String>(value: gender, items: ["ወንድ", "ሴት"].map((g) => DropdownMenuItem(value: g, child: Text(g))).toList(), onChanged: (v) => setState(() => gender = v!), decoration: const InputDecoration(labelText: "ጾታ", border: OutlineInputBorder())),
        const SizedBox(height: 10),
        DropdownButtonFormField<String>(value: marital, items: ["ያላገባ/ች", "ያገባ/ች"].map((m) => DropdownMenuItem(value: m, child: Text(m))).toList(), onChanged: (v) => setState(() => marital = v!), decoration: const InputDecoration(labelText: "የጋብቻ ሁኔታ", border: OutlineInputBorder())),
      ]);
    } else if (step == 1) {
      return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        TextField(controller: _phone, keyboardType: TextInputType.phone, maxLength: 9, decoration: const InputDecoration(labelText: "ሞባይል ስልክ (9XXXXXXXX)", prefixText: "+251 ", border: OutlineInputBorder())),
        TextField(controller: _fayda, keyboardType: TextInputType.number, maxLength: 16, onChanged: (_) => setState(() {}), decoration: const InputDecoration(labelText: "የፋይዳ መታወቂያ ቁጥር (16 አሃዝ FIN)", border: OutlineInputBorder())),
        if (_validFayda(_fayda.text))
          Container(padding: const EdgeInsets.all(10), margin: const EdgeInsets.only(bottom: 10), decoration: BoxDecoration(color: Colors.green.shade50, borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.green)),
            child: Text("✅ ፋይዳ ተረጋግጧል፦ ${_fullName.text} ($gender) | FIN: ${_fayda.text}", style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 12))),
        Row(children: [
          Expanded(child: TextField(controller: _region, decoration: const InputDecoration(labelText: "ክልል/ከተማ", border: OutlineInputBorder()))),
          const SizedBox(width: 8),
          Expanded(child: TextField(controller: _subCity, decoration: const InputDecoration(labelText: "ክ/ከተማ/ዞን", border: OutlineInputBorder()))),
          const SizedBox(width: 8),
          Expanded(child: TextField(controller: _woreda, decoration: const InputDecoration(labelText: "ወረዳ", border: OutlineInputBorder()))),
        ]),
      ]);
    } else if (step == 2) {
      return Column(children: [
        TextField(controller: _orgName, decoration: const InputDecoration(labelText: "የመሥሪያ ቤቱ/ድርጅቱ ስም", border: OutlineInputBorder())),
        const SizedBox(height: 10),
        TextField(controller: _jobTitle, decoration: const InputDecoration(labelText: "የሥራ መደብ", border: OutlineInputBorder())),
        const SizedBox(height: 10),
        TextField(controller: _income, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: "መደበኛ ወርሐዊ የተጣራ ገቢ (ብር)", border: OutlineInputBorder())),
      ]);
    } else if (step == 3) {
      return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text("ቋሚ ወርሐዊ ቁጠባ፦ ${monthlyPlan.toStringAsFixed(0)} ብር (ዝቅተኛ 500 ብር)", style: const TextStyle(fontWeight: FontWeight.bold)),
        Slider(value: monthlyPlan, min: 500, max: 10000, divisions: 19, onChanged: (v) => setState(() => monthlyPlan = v)),
        Text("ለመግዛት የታቀደ የዕጣ ብዛት፦ $plannedShares ዕጣ (${plannedShares * 1000} ብር)", style: const TextStyle(fontWeight: FontWeight.bold)),
        Slider(value: plannedShares.toDouble(), min: 1, max: 50, divisions: 49, onChanged: (v) => setState(() => plannedShares = v.toInt())),
        const Divider(),
        const Text("ክፍል 3፦ የሕጋዊ ወራሽ (Beneficiary) መረጃ", style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF0B6E4F))),
        const SizedBox(height: 8),
        TextField(controller: _benName, decoration: const InputDecoration(labelText: "የወራሽ ሙሉ ስም", border: OutlineInputBorder())),
        const SizedBox(height: 8),
        TextField(controller: _benRel, decoration: const InputDecoration(labelText: "ዝምድና (ለምሳሌ፡ ልጅ፣ የትዳር አጋር፣ ወላጅ)", border: OutlineInputBorder())),
      ]);
    } else if (step == 4) {
      return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text("መረጃዎ ትክክል መሆኑን ያረጋግጡ፤ ስህተት ካለ «አስተካክል» ይጫኑ፦", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
        _rev("ሙሉ ስም እና ጾታ", "${_fullName.text} ($gender)", 0),
        _rev("ስልክ እና ፋይዳ (16-Digit)", "+251${_phone.text} | ${_fayda.text}", 1),
        _rev("አድራሻ", "${_region.text}፣ ${_subCity.text}፣ ወረዳ ${_woreda.text}", 1),
        _rev("ሥራ እና ገቢ", "${_orgName.text} (${_jobTitle.text}) - ${_income.text} ብር", 2),
        _rev("ቁጠባ፣ ዕጣ እና ወራሽ", "${monthlyPlan.toStringAsFixed(0)} ብር | $plannedShares ዕጣ | ወራሽ: ${_benName.text}", 3),
        const SizedBox(height: 8),
        const Text("📜 ቃል መሐላ፦ እኔ ስሜ ከላይ የተጠቀሰው አመልካች በዚህ ቅጽ ላይ የሰጠሁት መረጃ በሙሉ እውነተኛ መሆኑን አረጋግጣለሁ፤ የማኅበሩን መተዳደሪያ ደንብ አክብሬ ለመሥራት ቃል እገባለሁ።", style: TextStyle(fontSize: 11, color: Colors.teal)),
      ]);
    } else {
      return Column(children: [
        Text("ወደ +251${_phone.text} የተላከውን OTP (123456) እና PIN ያስገቡ", style: const TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        TextField(controller: _otp, keyboardType: TextInputType.number, maxLength: 6, decoration: const InputDecoration(labelText: "OTP (123456)", border: OutlineInputBorder())),
        TextField(controller: _pin, keyboardType: TextInputType.number, obscureText: true, maxLength: 4, decoration: const InputDecoration(labelText: "ባለ 4 አሃዝ PIN ይፍጠሩ", border: OutlineInputBorder())),
      ]);
    }
  }

Widget _rev(String t, String v, int st) => Card(child: ListTile(dense: true, title: Text(t, style: const TextStyle(fontSize: 11, color: Colors.grey)), subtitle: Text(v, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)), trailing: TextButton(onPressed: () => setState(() => step = st), child: const Text("አስተካክል", style: TextStyle(color: Color(0xFF0B6E4F))))));
}
// END_REG
