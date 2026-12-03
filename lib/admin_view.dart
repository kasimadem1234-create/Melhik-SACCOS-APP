import 'dart:io';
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
  final _expTitle = TextEditingController();
  final _expAmt = TextEditingController();

  Future<void> _importSheet(String sheetType, String label) async {
    final res = await FilePicker.platform.pickFiles(type: FileType.custom, allowedExtensions: ['csv', 'txt']);
    if (res != null && res.files.single.path != null) {
      final text = await File(res.files.single.path!).readAsString();
      int n = AppStore.importSheetCsv(text, sheetType);
      setState(() {});
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("✅ $label: የ $n አባላት መረጃ ተጭኗል!")));
    }
  }

  Future<void> _pickDoc(int slot) async {
    final res = await FilePicker.platform.pickFiles(type: FileType.custom, allowedExtensions: ['pdf']);
    if (res != null) {
      setState(() {
        final name = res.files.single.name;
        if (slot == 0) AppStore.bylawPdf = name;
        if (slot == 1) AppStore.policy1Pdf = name;
        if (slot == 2) AppStore.policy2Pdf = name;
        if (slot == 3) AppStore.policy3Pdf = name;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final pMem = AppStore.members.where((m) => m.status == 'Pending').toList();
    final pTx = AppStore.txs.where((t) => t.status == 'Pending').toList();
    final pLoan = AppStore.loans.where((l) => l.status == 'Pending').toList();

    return Container(
      color: const Color(0xFF0D111C),
      child: ListView(padding: const EdgeInsets.all(14), children: [
        const Text("👑 የአድሚን ዳሽቦርድ እና የማኅበሩ ወጪና ገቢ", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFFD4AF37))),
        const SizedBox(height: 10),

        Card(color: const Color(0xFF171D2D), child: Padding(padding: const EdgeInsets.all(12), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text("🏛 የማኅበሩ አጠቃላይ Statement & ካፒታል (Auto-Linked)", style: TextStyle(color: Color(0xFFD4AF37), fontWeight: FontWeight.bold)),
          const Divider(color: Colors.white24),
          Text("• ንቁ አባላት ብዛት: ${AppStore.activeMembersCount} አባላት", style: const TextStyle(color: Colors.white, fontSize: 12)),
          Text("• ጠቅላላ የቁጠባ ገቢ: ${AppStore.linkedTotalSavings.toStringAsFixed(2)} ብር", style: const TextStyle(color: Colors.white, fontSize: 12)),
          Text("• ጠቅላላ የሼር ካፒታል: ${AppStore.linkedTotalShares.toStringAsFixed(2)} ብር", style: const TextStyle(color: Colors.white, fontSize: 12)),
          Text("• የሥራ ማስኬጃ ገቢ (30 ብር): ${AppStore.orgServiceFeeIncome.toStringAsFixed(2)} ብር", style: const TextStyle(color: Colors.greenAccent, fontSize: 12)),
          Text("• ጠቅላላ የማኅበሩ ወጪ: ${AppStore.orgExpenseTotal.toStringAsFixed(2)} ብር", style: const TextStyle(color: Colors.redAccent, fontSize: 12)),
          Text("• የተሰራጨ ቀሪ ብድር: ${AppStore.linkedTotalLoans.toStringAsFixed(2)} ብር", style: const TextStyle(color: Colors.amberAccent, fontSize: 12)),
          const Divider(color: Colors.white24),
          Text("💰 የተጣራ አጠቃላይ ካፒታል: ${AppStore.linkedTotalCapital.toStringAsFixed(2)} ብር", style: const TextStyle(color: Color(0xFFD4AF37), fontWeight: FontWeight.bold, fontSize: 14)),
        ]))),

        Card(color: const Color(0xFF171D2D), child: Padding(padding: const EdgeInsets.all(10), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          const Text("💸 የማኅበሩ ወጪ መመዝገቢያ (Record Expense)", style: TextStyle(color: Color(0xFFD4AF37), fontWeight: FontWeight.bold, fontSize: 13)),
          Row(children: [
            Expanded(flex: 2, child: TextField(controller: _expTitle, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(hintText: "የወጪ ምክንያት", hintStyle: TextStyle(color: Colors.white54, fontSize: 12)))),
            const SizedBox(width: 8),
            Expanded(child: TextField(controller: _expAmt, style: const TextStyle(color: Colors.white), keyboardType: TextInputType.number, inputFormatters: [FilteringTextInputFormatter.digitsOnly], decoration: const InputDecoration(hintText: "ብር", hintStyle: TextStyle(color: Colors.white54, fontSize: 12)))),
          ]),
          ElevatedButton(onPressed: () {
            double v = double.tryParse(_expAmt.text) ?? 0;
            if (v > 0 && _expTitle.text.isNotEmpty) {
              setState(() { AppStore.orgExpenseTotal += v; AppStore.orgLedger.add(OrgLedgerItem(_expTitle.text, "ወጪ", v)); _expTitle.clear(); _expAmt.clear(); });
            }
          }, child: const Text("ወጪ መዝግብ")),
        ]))),

        const SizedBox(height: 10),
        const Text("1. የExcel Sheets ለየብቻ ከስልክ መጫኛ", style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFD4AF37))),
        Wrap(spacing: 6, runSpacing: 6, children: [
          ElevatedButton(onPressed: () => _importSheet('members', 'የአባላት መዝገብ'), child: const Text("📂 አባላት")),
          ElevatedButton(onPressed: () => _importSheet('savings', 'የቁጠባ መዝገብ'), child: const Text("📂 ቁጠባ")),
          ElevatedButton(onPressed: () => _importSheet('shares', 'የሼር መዝገብ'), child: const Text("📂 ሼር")),
          ElevatedButton(onPressed: () => _importSheet('loans', 'የብድር መዝገብ'), child: const Text("📂 ብድር")),
          ElevatedButton(onPressed: () => _importSheet('dividend', 'የትርፍ ክፍፍል'), child: const Text("📂 ትርፍ")),
        ]),

        const SizedBox(height: 10),
        const Text("2. አዲስ አባላት ማጽደቂያ", style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFD4AF37))),
        ...pMem.map((m) => Card(color: const Color(0xFF171D2D), child: ListTile(
          title: Text("${m.memberId} — ${m.name}", style: const TextStyle(color: Colors.white)),
          subtitle: Text(m.initialPaymentVerified ? "✅ ክፍያ ተረጋግጧል" : "⚠️ ክፍያ አልተረጋገጠም", style: TextStyle(color: m.initialPaymentVerified ? Colors.greenAccent : Colors.orangeAccent, fontSize: 11)),
          trailing: m.initialPaymentVerified ? ElevatedButton(onPressed: () => setState(() => m.status = 'Active'), child: const Text("አጽድቅ")) : null,
        ))),

        const SizedBox(height: 10),
        const Text("3. የመጡ ክፍያዎች ማረጋገጫ", style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFD4AF37))),
        ...pTx.map((t) => Card(color: const Color(0xFF171D2D), child: ListTile(
          title: Text("${t.memberName} (${t.savingAmount.toStringAsFixed(0)} + ${t.serviceFee.toStringAsFixed(0)} ብር)", style: const TextStyle(color: Colors.white)),
          subtitle: Text("${t.category} | Ref: ${t.refId}", style: const TextStyle(color: Color(0xFFD4AF37), fontSize: 11)),
          trailing: ElevatedButton(onPressed: () => setState(() {
            t.status = 'Approved';
            AppStore.orgServiceFeeIncome += t.serviceFee;
            final mem = AppStore.members.firstWhere((m) => m.phone == t.phone);
            mem.initialPaymentVerified = true;
            if (t.category.contains("ሼር")) mem.shares += (t.savingAmount ~/ 1000);
            else if (t.category.contains("ብድር")) mem.loanPaid += t.savingAmount;
            else if (t.category.contains("ቁጠባ")) mem.regSav += t.savingAmount;
          }), child: const Text("አጽድቅ")),
        ))),

        const SizedBox(height: 10),
        const Text("4. የብድር ጥያቄዎች ማጽደቂያ", style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFD4AF37))),
        ...pLoan.map((l) => Card(color: const Color(0xFF171D2D), child: ListTile(
          title: Text("${l.memberName} — ${l.amount.toStringAsFixed(0)} ብር (${l.loanType})", style: const TextStyle(color: Colors.white)),
          subtitle: Text("ዋስ: ${l.guarantorName} (${l.guarantorId})", style: const TextStyle(color: Color(0xFFD4AF37), fontSize: 11)),
          trailing: ElevatedButton(onPressed: () => setState(() { l.status = 'Approved'; AppStore.members.firstWhere((m) => m.phone == l.phone).loanTaken += l.amount; }), child: const Text("አጽድቅ")),
        ))),

        const SizedBox(height: 10),
        const Text("5. መተዳደሪያ ደንብ (1) እና መመሪያዎች (3) PDF መጫኛ", style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFD4AF37))),
        Card(color: const Color(0xFF171D2D), child: Padding(padding: const EdgeInsets.all(10), child: Column(children: [
          ListTile(dense: true, title: const Text("መተዳደሪያ ደንብ (Bylaw PDF)", style: TextStyle(color: Colors.white)), subtitle: Text(AppStore.bylawPdf.isEmpty ? "አልተጫነም" : AppStore.bylawPdf, style: const TextStyle(color: Colors.white54)), trailing: ElevatedButton(onPressed: () => _pickDoc(0), child: const Text("ጫን"))),
          ListTile(dense: true, title: const Text("መመሪያ 1 (Policy 1 PDF)", style: TextStyle(color: Colors.white)), subtitle: Text(AppStore.policy1Pdf.isEmpty ? "አልተጫነም" : AppStore.policy1Pdf, style: const TextStyle(color: Colors.white54)), trailing: ElevatedButton(onPressed: () => _pickDoc(1), child: const Text("ጫን"))),
          ListTile(dense: true, title: const Text("መመሪያ 2 (Policy 2 PDF)", style: TextStyle(color: Colors.white)), subtitle: Text(AppStore.policy2Pdf.isEmpty ? "አልተጫነም" : AppStore.policy2Pdf, style: const TextStyle(color: Colors.white54)), trailing: ElevatedButton(onPressed: () => _pickDoc(2), child: const Text("ጫን"))),
          ListTile(dense: true, title: const Text("መመሪያ 3 (Policy 3 PDF)", style: TextStyle(color: Colors.white)), subtitle: Text(AppStore.policy3Pdf.isEmpty ? "አልተጫነም" : AppStore.policy3Pdf, style: const TextStyle(color: Colors.white54)), trailing: ElevatedButton(onPressed: () => _pickDoc(3), child: const Text("ጫን"))),
        ]))),
      ]),
    );
  }
}
// END_ADMIN
