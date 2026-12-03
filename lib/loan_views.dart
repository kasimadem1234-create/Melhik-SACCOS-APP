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
  final _amtCtrl = TextEditingController();
  final _monCtrl = TextEditingController(text: "12");
  final _purposeCtrl = TextEditingController();
  final _guarIdCtrl = TextEditingController();
  Member? foundGuarantor;
  String err = "";

  void _lookupGuarantor(String code) {
    final clean = code.trim().toUpperCase();
    final match = AppStore.members.where((m) => m.memberId.toUpperCase() == clean && m.memberId != AppStore.currentUser?.memberId).toList();
    setState(() => foundGuarantor = match.isNotEmpty ? match.first : null);
  }

  @override
  Widget build(BuildContext context) {
    final u = AppStore.currentUser!;
    double maxAllowed = u.loanCapacity;
    double amt = double.tryParse(_amtCtrl.text) ?? 0;
    int mon = (int.tryParse(_monCtrl.text) ?? 12).clamp(1, 60);

    // የ12% Reducing Balance ስሌት
    double mp = mon > 0 ? amt / mon : 0;
    double totInt = 0, rem = amt;
    for (int i = 0; i < mon; i++) {
      totInt += rem * (0.12 / 12);
      rem -= mp;
    }
    double totalReturn = amt + totInt;
    double monthlyPay = mon > 0 ? totalReturn / mon : 0;

    return Container(
      color: const Color(0xFF0D111C),
      child: ListView(padding: const EdgeInsets.all(16), children: [
        const Text("💳 የብድር ማመልከቻ እና ቀጥታ ማስያ", style: TextStyle(color: Color(0xFFD4AF37), fontSize: 16, fontWeight: FontWeight.bold)),
        Text("የእርስዎ ከፍተኛ የብድር አቅም (3x ቁጠባ)፦ ${maxAllowed.toStringAsFixed(0)} ብር", style: const TextStyle(color: Colors.greenAccent, fontSize: 12)),
        const SizedBox(height: 12),

        DropdownButtonFormField<String>(
          value: loanType,
          dropdownColor: const Color(0xFF171D2D),
          style: const TextStyle(color: Colors.white),
          hint: const Text("የብድር አይነት ይምረጡ *", style: TextStyle(color: Colors.white70)),
          items: ["መደበኛ ብድር", "የንግድ ማስፋፊያ ብድር", "የቤት መግዣ ብድር", "የመኪና መግዣ ብድር"].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
          onChanged: (v) => setState(() => loanType = v),
          decoration: const InputDecoration(enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.white24))),
        ),
        const SizedBox(height: 10),

        Row(children: [
          Expanded(
            flex: 2,
            child: TextField(
              controller: _amtCtrl,
              style: const TextStyle(color: Colors.white),
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              onChanged: (_) => setState(() => err = ""),
              decoration: const InputDecoration(labelText: "የገንዘብ መጠን (ብር) *", labelStyle: TextStyle(color: Colors.white70), enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.white24))),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: _monCtrl,
              style: const TextStyle(color: Colors.white),
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(labelText: "ጊዜ (ወር) *", labelStyle: TextStyle(color: Colors.white70), enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.white24))),
            ),
          ),
        ]),

        if (amt > maxAllowed)
          Padding(padding: const EdgeInsets.only(top: 6), child: Text("⚠️ ስህተት፦ ካለዎት ቁጠባ 3 እጥፍ (${maxAllowed.toStringAsFixed(0)} ብር) በላይ መጠየቅ አይችሉም!", style: const TextStyle(color: Colors.redAccent, fontSize: 12, fontWeight: FontWeight.bold))),

        // ቀጥታ የወለድና ወርሐዊ ክፍያ ማሳያ ሰሌዳ
        if (amt > 0)
          Container(
            margin: const EdgeInsets.symmetric(vertical: 10),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: const Color(0xFF171D2D), borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFD4AF37))),
            child: Column(children: [
              _calcRow("ወርሐዊ ክፍያ (Monthly Payment):", "${monthlyPay.toStringAsFixed(2)} ብር"),
              _calcRow("ጠቅላላ የ12% ወለድ (Total Interest):", "${totInt.toStringAsFixed(2)} ብር"),
              _calcRow("ጠቅላላ ተመላሽ (Total Repayment):", "${totalReturn.toStringAsFixed(2)} ብር"),
            ]),
          ),

        const SizedBox(height: 8),
        TextField(
          controller: _purposeCtrl,
          style: const TextStyle(color: Colors.white),
          inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z\u1200-\u137F\s]'))],
          decoration: const InputDecoration(labelText: "የብድሩ ዓላማ (በጽሑፍ ብቻ) *", labelStyle: TextStyle(color: Colors.white70), enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.white24))),
        ),
        const SizedBox(height: 10),

        // የአባል ዋስትና መለያ ኮድ ፍተሻ
        TextField(
          controller: _guarIdCtrl,
          style: const TextStyle(color: Colors.white),
          onChanged: _lookupGuarantor,
          decoration: const InputDecoration(labelText: "የአባል ዋስ መለያ ኮድ (ለምሳሌ: MLK/SAV/00001) *", labelStyle: TextStyle(color: Colors.white70), prefixIcon: Icon(Icons.verified_user, color: Color(0xFFD4AF37)), enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.white24))),
        ),
        if (foundGuarantor != null)
          Card(
            color: Colors.green.shade900.withOpacity(0.4),
            margin: const EdgeInsets.only(top: 8),
            child: Padding(padding: const EdgeInsets.all(10), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text("✅ የዋሱ ሙሉ መረጃ ተረጋግጧል (Guarantor Verified)", style: TextStyle(color: Colors.greenAccent, fontWeight: FontWeight.bold, fontSize: 12)),
              Text("• ሙሉ ስም፦ ${foundGuarantor!.name} (${foundGuarantor!.memberId})", style: const TextStyle(color: Colors.white, fontSize: 12)),
              Text("• ቁጠባ፦ ${foundGuarantor!.regSav.toStringAsFixed(0)} ብር | ዕጣ/ሼር፦ ${foundGuarantor!.shares} (${foundGuarantor!.shareValue.toStringAsFixed(0)} ብር)", style: const TextStyle(color: Color(0xFFD4AF37), fontSize: 12)),
              Text("• የብድር ታሪክ (ቀሪ ብድር)፦ ${foundGuarantor!.loanBal.toStringAsFixed(0)} ብር", style: const TextStyle(color: Colors.white70, fontSize: 12)),
            ])),
          ),

        if (err.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 8), child: Text(err, style: const TextStyle(color: Colors.redAccent, fontSize: 12))),
        const SizedBox(height: 14),
        ElevatedButton(
          onPressed: () {
            if (loanType == null || amt <= 0 || amt > maxAllowed || _purposeCtrl.text.trim().isEmpty || foundGuarantor == null) {
              setState(() => err = "እባክዎ ሁሉንም መረጃዎች በትክክል ይሙሉ (መጠኑ ከ3x መብለጥ የለበትም፣ ትክክለኛ የዋስ ኮድ ያስገቡ)!");
              return;
            }
            AppStore.loans.add(LoanReq(
              appId: "LN-${100 + AppStore.loans.length}", memberName: u.name, memberId: u.memberId,
              phone: u.phone, loanType: loanType!, amount: amt, months: mon,
              purpose: _purposeCtrl.text.trim(), guarantorId: foundGuarantor!.memberId, guarantorName: foundGuarantor!.name,
            ));
            _amtCtrl.clear(); _purposeCtrl.clear(); _guarIdCtrl.clear(); foundGuarantor = null;
            setState(() {});
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("✅ የብድር ማመልከቻዎ ከዋስ መረጃ ጋር ተልኳል!")));
          },
          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0B6E4F), foregroundColor: const Color(0xFFD4AF37), padding: const EdgeInsets.symmetric(vertical: 14)),
          child: const Text("የብድር ማመልከቻውን ላክ (Submit)", style: TextStyle(fontWeight: FontWeight.bold)),
        ),
      ]),
    );
  }

  Widget _calcRow(String l, String v) => Padding(padding: const EdgeInsets.symmetric(vertical: 2), child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text(l, style: const TextStyle(color: Colors.white70, fontSize: 12)), Text(v, style: const TextStyle(color: Color(0xFFD4AF37), fontWeight: FontWeight.bold, fontSize: 13))]));
}
// END_LOAN
