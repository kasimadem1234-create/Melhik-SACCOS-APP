import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:file_picker/file_picker.dart';
import 'store.dart';

class AdminPanel extends StatefulWidget {
  const AdminPanel({super.key});
  @override
  State<AdminPanel> createState() => _AdminPanelState();
}

class _AdminPanelState extends State<AdminPanel> {
  final _memCnt = TextEditingController(text: "${AppStore.totalOrgMembers}");
  final _capCtrl = TextEditingController(text: "${AppStore.totalOrgCapital.toStringAsFixed(0)}");
  final _savCtrl = TextEditingController(text: "${AppStore.totalOrgSavings.toStringAsFixed(0)}");
  final _loanCtrl = TextEditingController(text: "${AppStore.totalOrgLoans.toStringAsFixed(0)}");
  final _expTitle = TextEditingController();
  final _expAmt = TextEditingController();
  String ledgerKind = "ወጪ";

  Future<void> _pickPdf(int slot) async {
    final res = await FilePicker.platform.pickFiles(type: FileType.custom, allowedExtensions: ['pdf']);
    if (res != null) {
      setState(() {
        if (slot == 0) AppStore.bylawPdf = res.files.single.name;
        else AppStore.policyPdfs[slot - 1] = res.files.single.name;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    double totalIncome = AppStore.serviceFeeIncome + AppStore.orgLedger.where((e) => e.kind == 'ገቢ').fold(0.0, (s, e) => s + e.amount);
    double totalExpense = AppStore.orgLedger.where((e) => e.kind == 'ወጪ').fold(0.0, (s, e) => s + e.amount);
    double netOrgBal = totalIncome - totalExpense;

    final pMem = AppStore.members.where((m) => m.status == 'Pending').toList();
    final pTx = AppStore.txs.where((t) => t.status == 'Pending').toList();
    final pLoan = AppStore.loans.where((l) => l.status == 'Pending').toList();

    return Container(
      color: const Color(0xFF0D111C),
      child: ListView(padding: const EdgeInsets.all(14), children: [
        const Text("👑 የአድሚን ዳሽቦርድ እና የማኅበሩ Statement", style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Color(0xFFD4AF37))),
        const SizedBox(height: 10),

        // 1. የማኅበሩ አጠቃላይ ገቢና ወጪ Statement (ሥራ ማስኬጃን ጨምሮ)
        Card(color: const Color(0xFF171D2D), child: Padding(padding: const EdgeInsets.all(12), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text("📊 የማኅበሩ አጠቃላይ ገቢና ወጪ Statement", style: TextStyle(color: Color(0xFFD4AF37), fontWeight: FontWeight.bold)),
          const Divider(color: Colors.white24),
          Text("• የሥራ ማስኬጃ ገቢ (30 ብር ቆጣሪ): ${AppStore.serviceFeeIncome.toStringAsFixed(2)} ብር", style: const TextStyle(color: Colors.white, fontSize: 12)),
          Text("• ጠቅላላ የማኅበሩ ገቢ (Total Income): ${totalIncome.toStringAsFixed(2)} ብር", style: const TextStyle(color: Colors.greenAccent, fontSize: 12)),
          Text("• ጠቅላላ የማኅበሩ ወጪ (Total Expense): ${totalExpense.toStringAsFixed(2)} ብር", style: const TextStyle(color: Colors.redAccent, fontSize: 12)),
          Text("• የተጣራ ቀሪ ሂሳብ (Net Balance): ${netOrgBal.toStringAsFixed(2)} ብር", style: const TextStyle(color: Color(0xFFD4AF37), fontWeight: FontWeight.bold, fontSize: 13)),
          const SizedBox(height: 8),
          Row(children: [
            DropdownButton<String>(value: ledgerKind, dropdownColor: const Color(0xFF171D2D), style: const TextStyle(color: Colors.white), items: ["ወጪ", "ገቢ"].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(), onChanged: (v) => setState(() => ledgerKind = v!)),
            const SizedBox(width: 6),
            Expanded(child: TextField(controller: _expTitle, style: const TextStyle(color: Colors.white, fontSize: 12), decoration: const InputDecoration(hintText: "ምክንያት (ለምሳሌ: የቢሮ ወጪ)", hintStyle: TextStyle(color: Colors.white38)))),
            const SizedBox(width: 6),
            SizedBox(width: 75, child: TextField(controller: _expAmt, style: const TextStyle(color: Colors.white, fontSize: 12), keyboardType: TextInputType.number, inputFormatters: [FilteringTextInputFormatter.digitsOnly], decoration: const InputDecoration(hintText: "ብር", hintStyle: TextStyle(color: Colors.white38)))),
            IconButton(icon: const Icon(Icons.add_circle, color: Color(0xFFD4AF37)), onPressed: () {
              double a = double.tryParse(_expAmt.text) ?? 0;
              if (_expTitle.text.isNotEmpty && a > 0) {
                setState(() { AppStore.orgLedger.add(OrgLedgerItem(_expTitle.text, ledgerKind, a, "2019 ዓ.ም")); _expTitle.clear(); _expAmt.clear(); });
              }
            }),
          ]),
        ]))),

        const SizedBox(height: 12),
        // 2. የማኅበሩ አጠቃላይ ካፒታል ማዘመኛ (Linked to Dashboard)
        const Text("2. የማኅበሩ ካፒታል እና አባላት ማዘመኛ (Linked)", style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFD4AF37))),
        Card(color: const Color(0xFF171D2D), child: Padding(padding: const EdgeInsets.all(10), child: Column(children: [
          Row(children: [
            Expanded(child: TextField(controller: _memCnt, style: const TextStyle(color: Colors.white), keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: "አባላት ብዛት", labelStyle: TextStyle(color: Colors.white70)))),
            const SizedBox(width: 6),
            Expanded(child: TextField(controller: _capCtrl, style: const TextStyle(color: Colors.white), keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: "ጠቅላላ ካፒታል", labelStyle: TextStyle(color: Colors.white70)))),
          ]),
          Row(children: [
            Expanded(child: TextField(controller: _savCtrl, style: const TextStyle(color: Colors.white), keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: "ጠቅላላ ቁጠባ", labelStyle: TextStyle(color: Colors.white70)))),
            const SizedBox(width: 6),
            Expanded(child: TextField(controller: _loanCtrl, style: const TextStyle(color: Colors.white), keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: "የተሰራጨ ብድር", labelStyle: TextStyle(color: Colors.white70)))),
          ]),
          const SizedBox(height: 8),
          ElevatedButton(
            onPressed: () {
              setState(() {
                AppStore.totalOrgMembers = int.tryParse(_memCnt.text) ?? AppStore.totalOrgMembers;
                AppStore.totalOrgCapital = double.tryParse(_capCtrl.text) ?? AppStore.totalOrgCapital;
                AppStore.totalOrgSavings = double.tryParse(_savCtrl.text) ?? AppStore.totalOrgSavings;
                AppStore.totalOrgLoans = double.tryParse(_loanCtrl.text) ?? AppStore.totalOrgLoans;
              });
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("✅ የማኅበሩ ካፒታልና አባላት ብዛት ታድሷል!")));
            },
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0B6E4F), foregroundColor: const Color(0xFFD4AF37)),
            child: const Text("መረጃውን አዘምን (Update & Sync)"),
          ),
        ]))),

        const SizedBox(height: 12),
        // 3. 1 መተዳደሪያ ደንብ እና 3 መመሪያ PDF መጫኛ ቦታዎች
        const Text("3. መተዳደሪያ ደንብ (1) እና መመሪያዎች (3) PDF መጫኛ", style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFD4AF37))),
        Card(color: const Color(0xFF171D2D), child: Padding(padding: const EdgeInsets.all(10), child: Column(children: [
          _uploadRow("መተዳደሪያ ደንብ (Bylaw PDF)", AppStore.bylawPdf, () => _pickPdf(0)),
          _uploadRow("መመሪያ 1 (ቁጠባና ብድር)", AppStore.policyPdfs.elementAt(0), () => _pickPdf(1)),
          _uploadRow("መመሪያ 2 (ዕጣ / ሼር)", AppStore.policyPdfs.elementAt(1), () => _pickPdf(2)),
          _uploadRow("መመሪያ 3 (አስተዳደር)", AppStore.policyPdfs.elementAt(2), () => _pickPdf(3)),
        ]))),

        const SizedBox(height: 12),
        // 4. ክፍያዎች፣ አባላት እና ብድር ማጽደቂያ
        Text("4. ክፍያዎች (${pTx.length}) | አባላት (${pMem.length}) | ብድር (${pLoan.length})", style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFD4AF37))),
        ...pTx.map((t) => Card(color: const Color(0xFF171D2D), child: ListTile(
          title: Text("${t.memberName} (${t.savingAmount} + ${t.serviceFee} ብር)", style: const TextStyle(color: Colors.white, fontSize: 12)),
          trailing: ElevatedButton(onPressed: () => setState(() {
            t.status = 'Approved';
            AppStore.serviceFeeIncome += t.serviceFee;
            final m = AppStore.members.firstWhere((x) => x.phone == t.phone);
            m.initialPaymentVerified = true;
            if (t.category.contains("ሼር")) m.shares += (t.savingAmount ~/ 1000);
            else if (t.category.contains("ብድር")) m.loanPaid += t.savingAmount;
            else m.regSav += t.savingAmount;
          }), child: const Text("አጽድቅ")),
        ))),
        ...pMem.map((m) => Card(color: const Color(0xFF171D2D), child: ListTile(
          title: Text("${m.memberId} — ${m.name}", style: const TextStyle(color: Colors.white, fontSize: 12)),
          subtitle: Text(m.initialPaymentVerified ? "✅ ክፍያ ተረጋግጧል" : "⚠️ ክፍያ አልተረጋገጠም", style: TextStyle(color: m.initialPaymentVerified ? Colors.greenAccent : Colors.orangeAccent, fontSize: 11)),
          trailing: m.initialPaymentVerified ? ElevatedButton(onPressed: () => setState(() => m.status = 'Active'), child: const Text("አጽድቅ")) : null,
        ))),
        ...pLoan.map((l) => Card(color: const Color(0xFF171D2D), child: ListTile(
          title: Text("${l.memberName} — ${l.amount} ብር (${l.loanType})", style: const TextStyle(color: Colors.white, fontSize: 12)),
          subtitle: Text("ዋስ: ${l.guarantorInfo}", style: const TextStyle(color: Color(0xFFD4AF37), fontSize: 11)),
          trailing: ElevatedButton(onPressed: () => setState(() { l.status = 'Approved'; AppStore.members.firstWhere((x) => x.phone == l.phone).loanTaken += l.amount; }), child: const Text("አጽድቅ")),
        ))),
      ]),
    );
  }

Widget _uploadRow(String label, String file, VoidCallback onTap) => ListTile(dense: true, title: Text(label, style: const TextStyle(color: Colors.white, fontSize: 12)), subtitle: Text(file.isEmpty ? "ፋይል አልተመረጠም" : "✅ $file", style: const TextStyle(color: Colors.white54, fontSize: 10)), trailing: ElevatedButton(onPressed: onTap, child: const Text("PDF ጫን")));
}
// END_ADMIN
