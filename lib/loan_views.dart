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
  String? selectedGuarantorId;
  String warnMsg = "";

  @override
  Widget build(BuildContext context) {
    final u = AppStore.currentUser!;
    double max3x = u.loanCapacity; // ቁጠባ x 3 (ያለ 100,000 ገደብ)
    double amt = double.tryParse(_amtCtrl.text) ?? 0;
    int mon = (int.tryParse(_monCtrl.text) ?? 12).clamp(1, 120);

    double mp = mon > 0 ? amt / mon : 0;
    double totInt = 0, rem = amt;
    for (int i = 0; i < mon; i++) {
      totInt += rem * (0.12 / 12);
      rem -= mp;
    }
    double totalReturn = amt + totInt;
    double monthlyPay = mon > 0 ? totalReturn / mon : 0;

    final otherMembers = AppStore.members.where((m) => m.memberId != u.memberId && m.status == 'Active').toList();
    Member? guar = selectedGuarantorId == null ? null : otherMembers.firstWhere((m) => m.memberId == selectedGuarantorId);

    return ValueListenableBuilder<bool>(
      valueListenable: AppStore.isAmharic,
      builder: (_, am, __) {
        return Container(
          color: const Color(0xFF0D111C),
          child: ListView(padding: const EdgeInsets.all(16), children: [
            Text(am ? "💳 የብድር ማመልከቻ እና ቀጥታ ማስያ" : "💳 Loan Application & Calculator", style: const TextStyle(color: Color(0xFFD4AF37), fontSize: 15, fontWeight: FontWeight.bold)),
            Text(am ? "ከፍተኛ የብድር አቅምዎ (3x ቁጠባ)፦ ${max3x.toStringAsFixed(0)} ብር" : "Your Max Loan Limit (3x Savings): ${max3x.toStringAsFixed(0)} ETB", style: const TextStyle(color: Colors.greenAccent, fontSize: 12)),
            const SizedBox(height: 12),

            DropdownButtonFormField<String>(
              value: loanType,
              dropdownColor: const Color(0xFF171D2D),
              hint: Text(am ? "የብድር አይነት ይምረጡ *" : "Select Loan Type *", style: const TextStyle(color: Colors.white70)),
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
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  onChanged: (val) {
                    double v = double.tryParse(val) ?? 0;
                    if (v > max3x) {
                      _amtCtrl.text = max3x.toStringAsFixed(0);
                      _amtCtrl.selection = TextSelection.collapsed(offset: _amtCtrl.text.length);
                      setState(() => warnMsg = am ? "⚠️ ማስጠንቀቂያ፦ ካለዎት ቁጠባ 3 እጥፍ (${max3x.toStringAsFixed(0)} ብር) በላይ ማስገባት አይችሉም!" : "⚠️ Cannot exceed 3x your savings!");
                    } else {
                      setState(() => warnMsg = "");
                    }
                  },
                  decoration: InputDecoration(labelText: am ? "የብድር መጠን (እስከ ${max3x.toStringAsFixed(0)} ብር) *" : "Loan Amount *", enabledBorder: const OutlineInputBorder(borderSide: BorderSide(color: Colors.white24))),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: _monCtrl,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(labelText: am ? "ጊዜ (ወር) *" : "Months *", enabledBorder: const OutlineInputBorder(borderSide: BorderSide(color: Colors.white24))),
                ),
              ),
            ]),

            if (warnMsg.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 6), child: Text(warnMsg, style: const TextStyle(color: Colors.redAccent, fontSize: 12, fontWeight: FontWeight.bold))),

            if (amt > 0)
              Container(
                margin: const EdgeInsets.symmetric(vertical: 10),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: const Color(0xFF171D2D), borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFD4AF37))),
                child: Column(children: [
                  _calcRow(am ? "ወርሐዊ ክፍያ (Monthly):" : "Monthly Payment:", "${monthlyPay.toStringAsFixed(2)} ብር"),
                  _calcRow(am ? "ጠቅላላ የ12% ወለድ (Interest):" : "Total Interest (12%):", "${totInt.toStringAsFixed(2)} ብር"),
                  _calcRow(am ? "ጠቅላላ ተመላሽ (Total Return):" : "Total Repayment:", "${totalReturn.toStringAsFixed(2)} ብር"),
                ]),
              ),

            const SizedBox(height: 8),
            TextField(
              controller: _purposeCtrl,
              inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z\u1200-\u137F\s]'))],
              decoration: InputDecoration(labelText: am ? "የብድሩ ዓላማ *" : "Loan Purpose *", enabledBorder: const OutlineInputBorder(borderSide: BorderSide(color: Colors.white24))),
            ),
            const SizedBox(height: 10),

            DropdownButtonFormField<String>(
              value: selectedGuarantorId,
              dropdownColor: const Color(0xFF171D2D),
              hint: Text(am ? "የአባል ዋስ መለያ ይምረጡ (Select Guarantor ID) *" : "Select Guarantor Member ID *", style: const TextStyle(color: Colors.white70)),
              items: otherMembers.map((m) => DropdownMenuItem(value: m.memberId, child: Text("${m.memberId} — ${m.name}"))).toList(),
              onChanged: (v) => setState(() => selectedGuarantorId = v),
              decoration: const InputDecoration(enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.white24))),
            ),

            if (guar != null)
              Card(
                color: const Color(0xFF171D2D),
                margin: const EdgeInsets.only(top: 10),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: guar.isEligibleGuarantor ? Colors.greenAccent : Colors.redAccent)),
                child: Padding(padding: const EdgeInsets.all(12), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text("👤 የዋሱ ሙሉ መረጃ (Guarantor Details)", style: TextStyle(color: guar.isEligibleGuarantor ? Colors.greenAccent : Colors.redAccent, fontWeight: FontWeight.bold)),
                  const Divider(color: Colors.white24),
                  Text("• ሙሉ ስም፦ ${guar.name} (${guar.memberId})"),
                  Text("• ቁጠባ፦ ${guar.regSav.toStringAsFixed(2)} ብር"),
                  Text("• ዕጣ / ሼር፦ ${guar.shares} ዕጣ (${guar.shareValue.toStringAsFixed(0)} ብር)"),
                  Text("• የብድር ሁኔታ፦ ቀሪ ብድር ${guar.loanBal.toStringAsFixed(0)} ብር"),
                  Text("• ለዋስትና ብቁነት፦ ${guar.isEligibleGuarantor ? '✅ ብቁ ነው (Eligible)' : '❌ ብቁ አይደለም (Not Eligible)'}", style: TextStyle(color: guar.isEligibleGuarantor ? Colors.greenAccent : Colors.redAccent, fontWeight: FontWeight.bold)),
                ])),
              ),

            const SizedBox(height: 14),
            ElevatedButton(
              onPressed: () {
                if (loanType == null || amt <= 0 || _purposeCtrl.text.trim().isEmpty || guar == null || !guar.isEligibleGuarantor) {
                  setState(() => warnMsg = "ሁሉንም መረጃዎች ይሙሉ፤ ብቁ የሆነ አባል ዋስ ይምረጡ!");
                  return;
                }
                AppStore.loans.add(LoanReq(
                  appId: "LN-${100 + AppStore.loans.length}", memberName: u.name, memberId: u.memberId,
                  phone: u.phone, loanType: loanType!, amount: amt, months: mon,
                  purpose: _purposeCtrl.text.trim(), guarantorId: guar.memberId, guarantorName: guar.name,
                ));
                _amtCtrl.clear(); _purposeCtrl.clear(); selectedGuarantorId = null;
                setState(() {});
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("✅ የብድር ጥያቄው ተልኳል! ለዋሱ (${guar.name}) የዋስትና ፈቃድ መልእክት ደርሶታል።")));
              },
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0B6E4F), foregroundColor: const Color(0xFFD4AF37), padding: const EdgeInsets.symmetric(vertical: 14)),
              child: Text(am ? "ማመልከቻውን ላክና ለዋሱ መልእክት ስደድ" : "Submit & Notify Guarantor", style: const TextStyle(fontWeight: FontWeight.bold)),
            ),
          ]),
        );
      },
    );
  }

  Widget _calcRow(String l, String v) => Padding(padding: const EdgeInsets.symmetric(vertical: 2), child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text(l, style: const TextStyle(color: Colors.white70)), Text(v, style: const TextStyle(color: Color(0xFFD4AF37), fontWeight: FontWeight.bold))]));
}
// END_LOAN
