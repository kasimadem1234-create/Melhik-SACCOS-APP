```dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'store.dart';

class LoanCombinedView extends StatefulWidget {
  const LoanCombinedView({super.key});
  @override
  State<LoanCombinedView> createState() => _LoanCombinedViewState();
}

class _LoanCombinedViewState extends State<LoanCombinedView> {
  String? loanType;
  String collateral = "የአባል ዋስትና";
  final _amtCtrl = TextEditingController();
  final _monCtrl = TextEditingController(text: "12");
  final _purposeCtrl = TextEditingController();
  final _guarIdCtrl = TextEditingController();
  Member? foundGuarantor;
  String err = "";

  void _lookupGuarantor(String id) {
    final clean = id.trim().toUpperCase();
    final list = AppStore.members.where((m) => m.memberId.toUpperCase() == clean).toList();
    setState(() => foundGuarantor = list.isNotEmpty ? list.first : null);
  }

  @override
  Widget build(BuildContext context) {
    final u = AppStore.currentUser!;
    double maxAllowed = u.loanCapacity;
    double amt = double.tryParse(_amtCtrl.text) ?? 0;
    int mon = (int.tryParse(_monCtrl.text) ?? 12).clamp(1, 60);

    // 12% Reducing Balance ቀጥታ ስሌት (Live Calculation)
    double mp = mon > 0 ? amt / mon : 0;
    double totInt = 0, rem = amt;
    for (int i = 0; i < mon; i++) { totInt += rem * (0.12 / 12); rem -= mp; }
    double totalPayable = amt + totInt;
    double avgMonthly = mon > 0 ? totalPayable / mon : 0;

    return Container(
      color: const Color(0xFF0D111C),
      child: ListView(padding: const EdgeInsets.all(16), children: [
        const Text("💳 የብድር ማመልከቻ እና ቀጥታ ማስያ", style: TextStyle(color: Color(0xFFD4AF37), fontSize: 16, fontWeight: FontWeight.bold)),
        Text("ከፍተኛ የብድር አቅምዎ (3x ቁጠባ)፦ ${maxAllowed.toStringAsFixed(0)} ብር", style: const TextStyle(color: Colors.greenAccent, fontSize: 12)),
        const SizedBox(height: 10),

        DropdownButtonFormField<String>(
          value: loanType,
          dropdownColor: const Color(0xFF171D2D),
          style: const TextStyle(color: Colors.white),
          hint: const Text("የብድር አይነት ይምረጡ *", style: TextStyle(color: Colors.white70)),
          items: ["የቤት መግዣ ብድር", "የመኪና መግዣ ብድር", "የንግድ ማስፋፊያ ብድር", "መደበኛ ብድር", "አስቸኳይ ብድር"].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
          onChanged: (v) => setState(() => loanType = v),
        ),
        const SizedBox(height: 8),

        Row(children: [
          Expanded(child: TextField(
            controller: _amtCtrl,
            style: const TextStyle(color: Colors.white),
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            onChanged: (_) => setState(() => err = ""),
            decoration: const InputDecoration(labelText: "የብድር መጠን (ብር) *", labelStyle: TextStyle(color: Colors.white70), enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.white24))),
          )),
          const SizedBox(width: 8),
          Expanded(child: TextField(
            controller: _monCtrl,
            style: const TextStyle(color: Colors.white),
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(labelText: "ጊዜ ገደብ (በወር) *", labelStyle: TextStyle(color: Colors.white70), enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.white24))),
          )),
        ]),

        if (amt > maxAllowed)
          Padding(padding: const EdgeInsets.only(top: 6), child: Text("⚠️ ከቁጠባዎ 3 እጥፍ (${maxAllowed.toStringAsFixed(0)} ብር) በላይ ማስገባት አይችሉም!", style: const TextStyle(color: Colors.redAccent, fontSize: 12, fontWeight: FontWeight.bold))),

        // ቀጥታ የወለድ፣ የወርሐዊ ክፍያ እና ጠቅላላ ተመላሽ ሰንጠረዥ
        if (amt > 0)
          Card(color: const Color(0xFF171D2D), margin: const EdgeInsets.symmetric(vertical: 10), child: Padding(padding: const EdgeInsets.all(12), child: Column(children: [
            _calcRow("• የ12% ጠቅላላ ወለድ፦", "${totInt.toStringAsFixed(2)} ብር"),
            _calcRow("• ወርሐዊ ክፍያ (በየወሩ)፦", "${avgMonthly.toStringAsFixed(2)} ብር"),
            _calcRow("• ጠቅላላ ተመላሽ (ዋና + ወለድ)፦", "${totalPayable.toStringAsFixed(2)} ብር"),
          ]))),

        const SizedBox(height: 6),
        TextField(controller: _purposeCtrl, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: "የብድሩ ዓላማ (ጽሑፍ ብቻ) *", labelStyle: TextStyle(color: Colors.white70), enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.white24)))),
        const SizedBox(height: 8),

        DropdownButtonFormField<String>(
          value: collateral,
          dropdownColor: const Color(0xFF171D2D),
          style: const TextStyle(color: Colors.white),
          items: ["የአባል ዋስትና", "የደመወዝ ዋስትና", "የንብረት ዋስትና"].map((e) => DropdownMenuItem(value: e, child: Text("የዋስትና አይነት: $e"))).toList(),
          onChanged: (v) => setState(() => collateral = v!),
        ),
        const SizedBox(height: 8),

        if (collateral == "የአባል ዋስትና") ...[
          TextField(
            controller: _guarIdCtrl,
            style: const TextStyle(color: Colors.white),
            onChanged: _lookupGuarantor,
            decoration: const InputDecoration(labelText: "የዋሱ አባል መለያ ኮድ (ምሳሌ: MLK/SAV/00001) *", labelStyle: TextStyle(color: Colors.white70), enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.white24))),
          ),
          if (foundGuarantor != null)
            Card(color: Colors.green.shade900.withOpacity(0.4), margin: const EdgeInsets.only(top: 8), child: Padding(padding: const EdgeInsets.all(10), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text("✅ የዋሱ ሙሉ መረጃ ተገኝቷል፦", style: TextStyle(color: Colors.greenAccent, fontWeight: FontWeight.bold, fontSize: 12)),
              Text("• ስም፦ ${foundGuarantor!.name} (${foundGuarantor!.memberId})", style: const TextStyle(color: Colors.white, fontSize: 12)),
              Text("• ቁጠባ፦ ${foundGuarantor!.regSav.toStringAsFixed(0)} ብር | ዕጣ፦ ${foundGuarantor!.shares} (${foundGuarantor!.shareValue.toStringAsFixed(0)} ብር)", style: const TextStyle(color: Color(0xFFD4AF37), fontSize: 12)),
              Text("• የብድር ታሪክ (ቀሪ ብድር)፦ ${foundGuarantor!.loanBal.toStringAsFixed(0)} ብር", style: const TextStyle(color: Colors.white70, fontSize: 12)),
            ]))),
        ],

        if (err.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 6), child: Text(err, style: const TextStyle(color: Colors.redAccent, fontSize: 12))),
        const SizedBox(height: 12),
        ElevatedButton(
          onPressed: () {
            if (loanType == null || amt <= 0 || amt > maxAllowed || _purposeCtrl.text.isEmpty) {
              setState(() => err = "እባክዎ ትክክለኛ የብድር አይነት እና ከ3x ቁጠባ ያልበለጠ መጠን ያስገቡ!");
              return;
            }
            if (collateral == "የአባል ዋስትና" && foundGuarantor == null) {
              setState(() => err = "ትክክለኛ የዋስ አባል መለያ ኮድ ያስገቡ!");
              return;
            }
            AppStore.loans.add(LoanReq(
              appId: "LN-${100 + AppStore.loans.length}", memberName: u.name, memberId: u.memberId,
              phone: u.phone, loanType: loanType!, amount: amt, months: mon,
              purpose: _purposeCtrl.text.trim(), guarantorId: foundGuarantor?.memberId ?? "",
              guarantorName: foundGuarantor?.name ?? collateral, collateral: collateral,
            ));
            _amtCtrl.clear(); _purposeCtrl.clear();
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("✅ የብድር ማመልከቻዎ ተልኳል!")));
          },
          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0B6E4F), foregroundColor: const Color(0xFFD4AF37), padding: const EdgeInsets.symmetric(vertical: 14)),
          child: const Text("ማመልከቻውን ላክ (Submit)", style: TextStyle(fontWeight: FontWeight.bold)),
        ),
      ]),
    );
  }

  Widget _calcRow(String l, String v) => Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text(l, style: const TextStyle(color: Colors.white70, fontSize: 12)), Text(v, style: const TextStyle(color: Color(0xFFD4AF37), fontWeight: FontWeight.bold, fontSize: 13))]);
}
// END_LOAN
