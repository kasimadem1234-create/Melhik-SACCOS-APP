import 'package:flutter/material.dart';
import 'store.dart';

class LoanCalcView extends StatefulWidget {
  const LoanCalcView({super.key});
  @override
  State<LoanCalcView> createState() => _LoanCalcViewState();
}

class _LoanCalcViewState extends State<LoanCalcView> {
  double amt = 30000;
  int mon = 12;

  @override
  Widget build(BuildContext context) {
    double mp = amt / mon, totInt = 0, rem = amt;
    for (int i = 0; i < mon; i++) {
      totInt += rem * (0.12 / 12);
      rem -= mp;
    }
    return Container(
      color: const Color(0xFF0D111C),
      child: ListView(padding: const EdgeInsets.all(16), children: [
        const Text("🧮 የብድር ማስያ (12% Reducing Balance)", style: TextStyle(color: Color(0xFFD4AF37), fontSize: 16, fontWeight: FontWeight.bold)),
        Slider(value: amt, activeColor: const Color(0xFFD4AF37), min: 3000, max: 100000, divisions: 97, onChanged: (v) => setState(() => amt = v)),
        Text("የብድር መጠን: ${amt.toStringAsFixed(0)} ብር | ጊዜ: $mon ወር", style: const TextStyle(color: Colors.white)),
        Slider(value: mon.toDouble(), activeColor: const Color(0xFFD4AF37), min: 3, max: 36, divisions: 33, onChanged: (v) => setState(() => mon = v.toInt())),
        Card(color: const Color(0xFF171D2D), child: ListTile(title: const Text("ጠቅላላ የ12% ወለድ", style: TextStyle(color: Colors.white70)), trailing: Text("${totInt.toStringAsFixed(2)} ብር", style: const TextStyle(color: Color(0xFFD4AF37), fontWeight: FontWeight.bold)))),
        Card(color: const Color(0xFF171D2D), child: ListTile(title: const Text("ጠቅላላ ተመላሽ", style: TextStyle(color: Colors.white70)), trailing: Text("${(amt + totInt).toStringAsFixed(2)} ብር", style: const TextStyle(color: Colors.greenAccent, fontWeight: FontWeight.bold)))),
      ]),
    );
  }
}

class LoanApplyView extends StatefulWidget {
  const LoanApplyView({super.key});
  @override
  State<LoanApplyView> createState() => _LoanApplyViewState();
}

class _LoanApplyViewState extends State<LoanApplyView> {
  final _amt = TextEditingController();
  final _months = TextEditingController(text: "12");
  final _purpose = TextEditingController();
  final _salary = TextEditingController();
  final _guarantor = TextEditingController();
  String jobType = "የግል ድርጅት ሠራተኛ";
  String housing = "የኪራይ";
  String otherDebt = "የለም";

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF0D111C),
      child: ListView(padding: const EdgeInsets.all(16), children: [
        const Text("💳 የብድር መጠየቂያ ማመልከቻ ቅጽ", style: TextStyle(color: Color(0xFFD4AF37), fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        DropdownButtonFormField<String>(value: housing, dropdownColor: const Color(0xFF171D2D), style: const TextStyle(color: Colors.white), items: ["የግል", "የኪራይ"].map((e) => DropdownMenuItem(value: e, child: Text("የመኖሪያ ሁኔታ: $e"))).toList(), onChanged: (v) => setState(() => housing = v!)),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(value: jobType, dropdownColor: const Color(0xFF171D2D), style: const TextStyle(color: Colors.white), items: ["የመንግሥት ሠራተኛ", "የግል ድርጅት ሠራተኛ", "ነጋዴ"].map((e) => DropdownMenuItem(value: e, child: Text("የሥራ ሁኔታ: $e"))).toList(), onChanged: (v) => setState(() => jobType = v!)),
        const SizedBox(height: 8),
        TextField(controller: _salary, style: const TextStyle(color: Colors.white), keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: "የተጣራ ወርሃዊ ደመወዝ/ገቢ (ብር)", labelStyle: TextStyle(color: Colors.white70), enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.white24)))),
        const SizedBox(height: 8),
        TextField(controller: _amt, style: const TextStyle(color: Colors.white), keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: "የሚፈለገው የብድር መጠን (እስከ 100,000 ብር)", labelStyle: TextStyle(color: Colors.white70), enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.white24)))),
        const SizedBox(height: 8),
        TextField(controller: _months, style: const TextStyle(color: Colors.white), keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: "ብድሩ ተከፍሎ የሚያልቅበት ጊዜ (በወራት)", labelStyle: TextStyle(color: Colors.white70), enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.white24)))),
        const SizedBox(height: 8),
        TextField(controller: _purpose, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: "የብድሩ የተወሰነ ዓላማ (በዝርዝር)", labelStyle: TextStyle(color: Colors.white70), enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.white24)))),
        const SizedBox(height: 8),
        TextField(controller: _guarantor, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: "የዋስ (Guarantor) ስም እና ስልክ", labelStyle: TextStyle(color: Colors.white70), enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.white24)))),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(value: otherDebt, dropdownColor: const Color(0xFF171D2D), style: const TextStyle(color: Colors.white), items: ["የለም", "አለ"].map((e) => DropdownMenuItem(value: e, child: Text("ሌላ ያልተከፈለ ብድር አለብዎት?: $e"))).toList(), onChanged: (v) => setState(() => otherDebt = v!)),
        const SizedBox(height: 14),
        ElevatedButton(
          onPressed: () {
            final u = AppStore.currentUser!;
            final a = double.tryParse(_amt.text) ?? 0;
            if (a > 0 && _guarantor.text.isNotEmpty) {
              AppStore.loans.add(LoanReq(memberName: u.name, memberId: u.memberId, phone: u.phone, amount: a, months: int.tryParse(_months.text) ?? 12, purpose: _purpose.text, guarantor: _guarantor.text, jobType: jobType, housingType: housing, netSalary: double.tryParse(_salary.text) ?? 0, hasOtherDebt: otherDebt));
              _amt.clear();
              _purpose.clear();
              _guarantor.clear();
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("✅ የብድር ማመልከቻዎ ለኮሚቴ ተልኳል!")));
            }
          },
          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0B6E4F), foregroundColor: const Color(0xFFD4AF37), padding: const EdgeInsets.symmetric(vertical: 14)),
          child: const Text("ማመልከቻውን ላክ (Submit)", style: TextStyle(fontWeight: FontWeight.bold)),
        ),
      ]),
    );
  }
}
// END_LOAN
