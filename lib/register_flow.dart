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
  final _name = TextEditingController();
  final _father = TextEditingController();
  final _grand = TextEditingController();
  String gender = "ወንድ (Male)";
  final _phone = TextEditingController();
  final _fayda = TextEditingController();
  bool faydaOk = false;
  final _job = TextEditingController();
  final _kin = TextEditingController();
  double monthlyPlan = 500;
  final _otp = TextEditingController();
  final _pin = TextEditingController();
  String err = "";

  bool _validPhone(String p) => RegExp(r'^[97]\d{8}$').hasMatch(p.trim());
  bool _validFayda(String f) => RegExp(r'^\d{16}$').hasMatch(f.trim());

  void _next() {
    setState(() => err = "");
    if (step == 0 && (_name.text.trim().isEmpty || _father.text.trim().isEmpty)) {
      setState(() => err = "እባክዎ ስም እና የአባት ስም ያስገቡ");
      return;
    }
    if (step == 1 && !_validPhone(_phone.text)) {
      setState(() => err = "ከ +251 ቀጥሎ በ 9 ወይም 7 የሚጀምር 9 አሃዝ ቁጥር ያስገቡ!");
      return;
    }
    if (step == 2 && !_validFayda(_fayda.text)) {
      setState(() => err = "የፋይዳ መታወቂያ (FIN) ትክክለኛ 16 አሃዝ ቁጥር መሆን አለበት!");
      return;
    }
    if (step < 5) {
      setState(() => step++);
    } else {
      if (_otp.text.trim() == "123456" && _pin.text.trim().length == 4) {
        final newId = "MLK-0${100 + AppStore.members.length}";
        final m = Member(
          memberId: newId, name: _name.text.trim(), fatherName: _father.text.trim(),
          grandName: _grand.text.trim(), gender: gender, phone: "+251${_phone.text.trim()}",
          faydaId: _fayda.text.trim(), faydaVerified: true, job: _job.text.trim(),
          nextOfKin: _kin.text.trim(), pin: _pin.text.trim(), monthlyPlan: monthlyPlan, status: "Pending",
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
    final titles = ["1. የግል መረጃ", "2. ስልክ (+251)", "3. ፋይዳ (16-Digit FIN)", "4. ወርሐዊ ቁጠባ", "5. መረጃዎን ያረጋግጡ", "6. OTP እና PIN"];
    return Scaffold(
      appBar: AppBar(title: Text(titles.elementAt(step)), backgroundColor: const Color(0xFF0B6E4F), foregroundColor: Colors.white),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(children: [
          LinearProgressIndicator(value: (step + 1) / 6, color: const Color(0xFF0B6E4F)),
          const SizedBox(height: 16),
          Expanded(child: SingleChildScrollView(child: _stepBody())),
          if (err.isNotEmpty) Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(err, style: const TextStyle(color: Colors.red, fontSize: 12, fontWeight: FontWeight.bold))),
          Row(children: [
            if (step > 0) Expanded(child: OutlinedButton(onPressed: () => setState(() => step--), child: const Text("ተመለስ"))),
            if (step > 0) const SizedBox(width: 10),
            Expanded(child: ElevatedButton(onPressed: _next, style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0B6E4F), foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 14)), child: Text(step == 4 ? "መረጃው ትክክል ነው (ቀጥል)" : (step == 5 ? "ምዝገባውን አጠናቅቅ" : "ቀጣይ")))),
          ]),
        ]),
      ),
    );
  }

  Widget _stepBody() {
    if (step == 0) {
      return Column(children: [
        TextField(controller: _name, decoration: const InputDecoration(labelText: "የአባሉ ስም", border: OutlineInputBorder())),
        const SizedBox(height: 10),
        TextField(controller: _father, decoration: const InputDecoration(labelText: "የአባት ስም", border: OutlineInputBorder())),
        const SizedBox(height: 10),
        TextField(controller: _grand, decoration: const InputDecoration(labelText: "የአያት ስም", border: OutlineInputBorder())),
        const SizedBox(height: 10),
        DropdownButtonFormField<String>(
          value: gender,
          items: ["ወንድ (Male)", "ሴት (Female)"].map((g) => DropdownMenuItem(value: g, child: Text(g))).toList(),
          onChanged: (v) => setState(() => gender = v!),
          decoration: const InputDecoration(labelText: "ጾታ (Gender)", border: OutlineInputBorder()),
        ),
      ]);
    } else if (step == 1) {
      return Column(children: [
        TextField(controller: _phone, keyboardType: TextInputType.phone, maxLength: 9, decoration: const InputDecoration(labelText: "ስልክ ቁጥር (9XXXXXXXX)", prefixText: "+251 ", prefixIcon: Icon(Icons.phone), border: OutlineInputBorder())),
      ]);
    } else if (step == 2) {
      return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        TextField(
          controller: _fayda,
          keyboardType: TextInputType.number,
          maxLength: 16,
          onChanged: (v) => setState(() => faydaOk = _validFayda(v)),
          decoration: const InputDecoration(labelText: "የፋይዳ መታወቂያ ቁጥር (16 አሃዝ FIN)", prefixIcon: Icon(Icons.badge), border: OutlineInputBorder()),
        ),
        if (faydaOk)
          Container(
            padding: const EdgeInsets.all(12),
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(color: Colors.green.shade50, borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.green)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Row(children: [Icon(Icons.verified, color: Colors.green, size: 18), SizedBox(width: 6), Text("የፋይዳ መታወቂያ ተረጋግጧል (16-Digit Verified)", style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 12))]),
              const SizedBox(height: 4),
              Text("ሙሉ ስም፦ ${_name.text} ${_father.text} ${_grand.text} | ጾታ፦ $gender", style: const TextStyle(fontSize: 12)),
              Text("FIN: ${_fayda.text} | ስልክ፦ +251${_phone.text}", style: const TextStyle(fontSize: 12)),
            ]),
          ),
        TextField(controller: _job, decoration: const InputDecoration(labelText: "የሥራ ሁኔታ", border: OutlineInputBorder())),
        const SizedBox(height: 10),
        TextField(controller: _kin, decoration: const InputDecoration(labelText: "የቅርብ ተጠሪ (Next of Kin) ስምና ስልክ", border: OutlineInputBorder())),
      ]);
    } else if (step == 3) {
      return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text("ወርሐዊ ቁጠባ ምርጫ፦ ${monthlyPlan.toStringAsFixed(0)} ብር", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        Slider(value: monthlyPlan, min: 500, max: 10000, divisions: 19, onChanged: (v) => setState(() => monthlyPlan = v)),
      ]);
    } else if (step == 4) {
      return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text("እባክዎ ከመመዝገብዎ በፊት መረጃዎ ትክክል መሆኑን ያረጋግጡ፤ ስህተት ካለ «አስተካክል» ይጫኑ፦", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
        const SizedBox(height: 10),
        _reviewTile("ሙሉ ስምና ጾታ", "${_name.text} ${_father.text} ${_grand.text} ($gender)", 0),
        _reviewTile("ስልክ ቁጥር", "+251${_phone.text}", 1),
        _reviewTile("ፋይዳ (16-Digit FIN)", _fayda.text, 2),
        _reviewTile("ወርሐዊ ቁጠባ እቅድ", "${monthlyPlan.toStringAsFixed(0)} ብር", 3),
      ]);
    } else {
      return Column(children: [
        Text("ወደ +251${_phone.text} የተላከውን OTP ያስገቡ (ለሙከራ: 123456)", style: const TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        TextField(controller: _otp, keyboardType: TextInputType.number, maxLength: 6, decoration: const InputDecoration(labelText: "OTP (123456)", border: OutlineInputBorder())),
        TextField(controller: _pin, keyboardType: TextInputType.number, obscureText: true, maxLength: 4, decoration: const InputDecoration(labelText: "ባለ 4 አሃዝ PIN ይፍጠሩ", border: OutlineInputBorder())),
      ]);
    }
  }

  Widget _reviewTile(String title, String val, int targetStep) {
    return Card(
      color: Colors.white,
      child: ListTile(
        title: Text(title, style: const TextStyle(fontSize: 11, color: Colors.grey)),
        subtitle: Text(val, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.black)),
        trailing: TextButton.icon(
          onPressed: () => setState(() => step = targetStep),
          icon: const Icon(Icons.edit, size: 16, color: Color(0xFF0B6E4F)),
          label: const Text("አስተካክል", style: TextStyle(color: Color(0xFF0B6E4F), fontSize: 12)),
        ),
      ),
    );
  }
}
// END_REG
