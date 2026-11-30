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
    return ListView(padding: const EdgeInsets.all(16), children: [
      const Text("🧮 የብድር ማስያ (12% Reducing Balance)", style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
      Slider(value: amt, min: 3000, max: 100000, divisions: 97, onChanged: (v) => setState(() => amt = v)),
      Text("መጠን: ${amt.toStringAsFixed(0)} ብር | $mon ወር"),
      Slider(value: mon.toDouble(), min: 3, max: 36, divisions: 33, onChanged: (v) => setState(() => mon = v.toInt())),
      Card(child: ListTile(title: const Text("ጠቅላላ የ12% ወለድ"), trailing: Text("${totInt.toStringAsFixed(2)} ብር", style: const TextStyle(fontWeight: FontWeight.bold)))),
      Card(child: ListTile(title: const Text("ጠቅላላ ተመላሽ"), trailing: Text("${(amt + totInt).toStringAsFixed(2)} ብር", style: const TextStyle(fontWeight: FontWeight.bold)))),
    ]);
  }
}

class LoanApplyView extends StatelessWidget {
  const LoanApplyView({super.key});
  @override
  Widget build(BuildContext context) {
    final amtCtrl = TextEditingController();
    final guarCtrl = TextEditingController();
    return ListView(padding: const EdgeInsets.all(16), children: [
      const Text("💳 የብድር መጠየቂያ ፎርም", style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
      const SizedBox(height: 12),
      TextField(controller: amtCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: "የብድር መጠን (እስከ 100,000 ብር)", border: OutlineInputBorder())),
      const SizedBox(height: 12),
      TextField(controller: guarCtrl, decoration: const InputDecoration(labelText: "የዋስ (Guarantor) ስም እና ስልክ", border: OutlineInputBorder())),
      const SizedBox(height: 14),
      ElevatedButton(
        onPressed: () {
          final u = AppStore.currentUser!;
          final a = double.tryParse(amtCtrl.text) ?? 0;
          if (a > 0 && guarCtrl.text.isNotEmpty) {
            AppStore.loans.add(LoanReq(u.name, u.phone, a, 12, guarCtrl.text.trim()));
            amtCtrl.clear(); guarCtrl.clear();
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("✅ የብድር ጥያቄዎ ለአድሚን ተልኳል!")));
          }
        },
        style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0B6E4F), foregroundColor: Colors.white),
        child: const Text("ጥያቄውን ላክ"),
      ),
    ]);
  }
}
// END_LOAN
