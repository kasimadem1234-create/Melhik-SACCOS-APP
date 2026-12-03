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
    for (int i = 0; i < mon; i++) { totInt += rem * (0.12 / 12); rem -= mp; }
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
  String loanType = "መደበኛ ብድር";
  final _amt = TextEditingController();
  final _months = TextEditingController(text: "12");
  final _purpose = TextEditingController();
  final _income = TextEditingController();
  final _expense = TextEditingController();
  final _guarantor = TextEditingController();
  String collateral = "የአባል ዋስትና (Guarantor)";

  @override
  Widget build(BuildContext context) {
    double inc = double.tryParse(_income.text) ?? 0;
    double exp = double.tryParse(_expense.text) ?? 0;
    double capacity = inc - exp;

    return Container(
      color: const Color(0xFF0D111C),
      child: ListView(padding: const EdgeInsets.all(16), children: [
        const Text("💳 የብድር ማመልከቻ (Excel Loan Sheet)", style: TextStyle(color: Color(0xFFD4AF37), fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        DropdownButtonFormField<String>(value: loanType, dropdownColor: const Color(0xFF171D2D), style: const TextStyle(color: Colors.white), items: ["መደበኛ ብድር", "የንግድ ማስፋፊያ ብድር", "አስቸኳይ ብድር"].map((e) => DropdownMenuItem(value: e, child: Text("የብድር አይነት: $e"))).toList(), onChanged: (v) => setState(() => loanType = v!)),
        const SizedBox(height: 8),
        TextField(controller: _amt, style: const TextStyle(color: Colors.white), keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: "የተጠየቀ መጠን (እስከ 100,000 ብር)", labelStyle: TextStyle(color: Colors.white70), enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.white24)))),
        const SizedBox(height: 8),
        TextField(controller: _months, style: const TextStyle(color: Colors.white), keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: "የተጠየቀ ጊዜ (በወር)", labelStyle: TextStyle(color: Colors.white70), enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.white24)))),
        const SizedBox(height: 8),
        TextField(controller: _purpose, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: "የብድር ዓላማ", labelStyle: TextStyle(color: Colors.white70), enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.white24)))),
        const SizedBox(height: 8),
        Row(children: [
          Expanded(child: TextField(controller: _income, onChanged: (_) => setState(() {}), style: const TextStyle(color: Colors.white), keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: "የገቢ መጠን (ብር)", labelStyle: TextStyle(color: Colors.white70), enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.white24))))),
          const SizedBox(width: 8),
          Expanded(child: TextField(controller: _expense, onChanged: (_) => setState(() {}), style: const TextStyle(color: Colors.white), keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: "የወር ወጪ (ብር)", labelStyle: TextStyle(color: Colors.white70), enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.white24))))),
        ]),
        if (inc > 0)
          Padding(padding: const EdgeInsets.only(top: 6), child: Text("📊 የመክፈያ ችሎታ (ገቢ - ወጪ): ${capacity.toStringAsFixed(0)} ብር", style: const TextStyle(color: Colors.greenAccent, fontWeight: FontWeight.bold, fontSize: 12))),
        const SizedBox(height: 8),
        TextField(controller: _guarantor, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: "የዋስ ስም እና ስልክ", labelStyle: TextStyle(color: Colors.white70), enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.white24)))),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(value: collateral, dropdownColor: const Color(0xFF171D2D), style: const TextStyle(color: Colors.white), items: ["የአባል ዋስትና (Guarantor)", "የደመወዝ ዋስትና", "የቁጠባና ዕጣ ዋስትና"].map((e) => DropdownMenuItem(value: e, child: Text("የመያዣ አይነት: $e"))).toList(), onChanged: (v) => setState(() => collateral = v!)),
        const SizedBox(height: 14),
        ElevatedButton(
          onPressed: () {
            final u = AppStore.currentUser!;
            final a = double.tryParse(_amt.text) ?? 0;
            if (a > 0 && _guarantor.text.isNotEmpty) {
              AppStore.loans.add(LoanReq(
                appId: "LN-${100 + AppStore.loans.length}", memberName: u.name, memberId: u.memberId,
                phone: u.phone, loanType: loanType, amount: a, months: int.tryParse(_months.text) ?? 12,
                purpose: _purpose.text, monthlyIncome: inc, monthlyExpense: exp,
                guarantor: _guarantor.text, collateral: collateral,
              ));
              _amt.clear(); _purpose.clear(); _guarantor.clear();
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
