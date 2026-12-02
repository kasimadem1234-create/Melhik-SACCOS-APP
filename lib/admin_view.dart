import 'dart:io';
import 'package:flutter/material.dart';
import 'store.dart';

class AdminPanel extends StatefulWidget {
  const AdminPanel({super.key});
  @override
  State<AdminPanel> createState() => _AdminPanelState();
}

class _AdminPanelState extends State<AdminPanel> {
  final _csvCtrl = TextEditingController();
  final _memCnt = TextEditingController(text: "${AppStore.totalOrgMembers}");
  final _capCtrl = TextEditingController(text: "${AppStore.totalOrgCapital.toStringAsFixed(0)}");
  final _savCtrl = TextEditingController(text: "${AppStore.totalOrgSavings.toStringAsFixed(0)}");
  final _loanCtrl = TextEditingController(text: "${AppStore.totalOrgLoans.toStringAsFixed(0)}");

  @override
  Widget build(BuildContext context) {
    final pMem = AppStore.members.where((m) => m.status == 'Pending').toList();
    final pTx = AppStore.txs.where((t) => t.status == 'Pending').toList();
    final pLoan = AppStore.loans.where((l) => l.status == 'Pending').toList();

    return Container(
      color: const Color(0xFF0D111C),
      child: ListView(padding: const EdgeInsets.all(16), children: [
        const Text("👑 የአድሚን ዳሽቦርድ (Admin)", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFFD4AF37))),
        const SizedBox(height: 10),
        Row(children: [
          _box("አዲስ አባላት", "${pMem.length}"),
          const SizedBox(width: 6),
          _box("ክፍያዎች", "${pTx.length}"),
          const SizedBox(width: 6),
          _box("ብድር ጥያቄ", "${pLoan.length}"),
          const SizedBox(width: 6),
          _box("ሥራ ማስኬጃ", "${AppStore.totalServiceFeesCollected.toStringAsFixed(0)}"),
        ]),
        const SizedBox(height: 16),

        const Text("1. አዲስ የተመዘገቡ አባላት ዝርዝር", style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFD4AF37), fontSize: 15)),
        if (pMem.isEmpty) const Text("• ምንም አዲስ ምዝገባ የለም", style: TextStyle(color: Colors.white70, fontSize: 12)),
        ...pMem.map((m) => Card(color: const Color(0xFF171D2D), child: Padding(padding: const EdgeInsets.all(10), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text("${m.name} (${m.gender}) | ${m.phone}", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          Text("ፋይዳ: ${m.faydaId} | ${m.region}፣ ${m.subCity}፣ ${m.woreda}", style: const TextStyle(color: Colors.white70, fontSize: 12)),
          Text("ሥራ: ${m.orgName} | ቁጠባ: ${m.monthlyPlan} ብር | ወራሽ: ${m.beneficiaryName}", style: const TextStyle(color: Color(0xFFD4AF37), fontSize: 12)),
          ElevatedButton(onPressed: () => setState(() => m.status = 'Active'), style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0B6E4F), foregroundColor: const Color(0xFFD4AF37)), child: const Text("✅ አጽድቅ")),
        ])))),

        const SizedBox(height: 16),
        const Text("2. የመጡ ክፍያዎች እና ደረሰኝ ስክሪንሾት", style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFD4AF37), fontSize: 15)),
        if (pTx.isEmpty) const Text("• ማረጋገጫ የሚጠብቅ ክፍያ የለም", style: TextStyle(color: Colors.white70, fontSize: 12)),
        ...pTx.map((t) => Card(color: const Color(0xFF171D2D), child: Padding(padding: const EdgeInsets.all(10), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text("${t.memberName} (${t.phone})", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          Text("${t.category}: ${t.savingAmount.toStringAsFixed(0)} + ${t.serviceFee.toStringAsFixed(0)} ብር | Ref: ${t.refId}", style: const TextStyle(color: Color(0xFFD4AF37), fontSize: 12)),
          if (t.screenshotPath.isNotEmpty)
            Padding(padding: const EdgeInsets.symmetric(vertical: 6), child: GestureDetector(onTap: () => showDialog(context: context, builder: (_) => Dialog(child: Image.file(File(t.screenshotPath)))), child: Image.file(File(t.screenshotPath), height: 100, width: double.infinity, fit: BoxFit.cover))),
          ElevatedButton(
            onPressed: () => setState(() {
              t.status = 'Approved';
              AppStore.totalServiceFeesCollected += t.serviceFee;
              final mem = AppStore.members.firstWhere((m) => m.phone == t.phone);
              if (t.category.contains("ሼር")) mem.shares += (t.savingAmount ~/ 1000);
              else if (t.category.contains("ብድር")) mem.loanBal = (mem.loanBal - t.savingAmount).clamp(0, 999999);
              else mem.regSav += t.savingAmount;
            }),
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0B6E4F), foregroundColor: const Color(0xFFD4AF37)),
            child: const Text("✅ ክፍያውን አጽድቅ"),
          ),
        ])))),

        const SizedBox(height: 16),
        const Text("3. የብድር ማመልከቻዎች ዝርዝር", style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFD4AF37), fontSize: 15)),
        if (pLoan.isEmpty) const Text("• ምንም የብድር ጥያቄ የለም", style: TextStyle(color: Colors.white70, fontSize: 12)),
        ...pLoan.map((l) => Card(color: const Color(0xFF171D2D), child: Padding(padding: const EdgeInsets.all(10), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text("${l.memberName} - ${l.amount.toStringAsFixed(0)} ብር (${l.months} ወር)", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          Text("ዓላማ: ${l.purpose} | ዋስ: ${l.guarantor}", style: const TextStyle(color: Color(0xFFD4AF37), fontSize: 12)),
          ElevatedButton(onPressed: () => setState(() { l.status = 'Approved'; AppStore.members.firstWhere((m) => m.phone == l.phone).loanBal += l.amount; }), style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0B6E4F), foregroundColor: const Color(0xFFD4AF37)), child: const Text("✅ ብድሩን አጽድቅ")),
        ])))),

        const SizedBox(height: 16),
        const Text("4. ከExcel (CSV) መረጃ መጫኛ", style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFD4AF37), fontSize: 15)),
        Card(color: const Color(0xFF171D2D), child: Padding(padding: const EdgeInsets.all(10), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          TextField(controller: _csvCtrl, style: const TextStyle(color: Colors.white), maxLines: 2, decoration: const InputDecoration(hintText: "መለያ,ስም,ጾታ,ስልክ,ፋይዳ,PIN,ቁጠባ,ሼር,ብድር", hintStyle: TextStyle(color: Colors.white54, fontSize: 11))),
          ElevatedButton(onPressed: () { int n = AppStore.importFromCsv(_csvCtrl.text); _csvCtrl.clear(); setState(() {}); ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("✅ የ $n አባላት መረጃ ተጭኗል!"))); }, child: const Text("ጫን (Import CSV)")),
        ]))),

        const SizedBox(height: 16),
        const Text("5. የማኅበሩ አጠቃላይ ካፒታል ማዘመኛ", style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFD4AF37), fontSize: 15)),
        Card(color: const Color(0xFF171D2D), child: Padding(padding: const EdgeInsets.all(10), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            Expanded(child: TextField(controller: _memCnt, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: "አባላት", labelStyle: TextStyle(color: Colors.white)))),
            const SizedBox(width: 6),
            Expanded(child: TextField(controller: _capCtrl, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: "ካፒታል", labelStyle: TextStyle(color: Colors.white)))),
          ]),
          Row(children: [
            Expanded(child: TextField(controller: _savCtrl, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: "ቁጠባ", labelStyle: TextStyle(color: Colors.white)))),
            const SizedBox(width: 6),
            Expanded(child: TextField(controller: _loanCtrl, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: "ብድር", labelStyle: TextStyle(color: Colors.white)))),
          ]),
          const SizedBox(height: 8),
          ElevatedButton(onPressed: () { setState(() { AppStore.totalOrgMembers = int.tryParse(_memCnt.text) ?? 150; AppStore.totalOrgCapital = double.tryParse(_capCtrl.text) ?? 1250000; AppStore.totalOrgSavings = double.tryParse(_savCtrl.text) ?? 850000; AppStore.totalOrgLoans = double.tryParse(_loanCtrl.text) ?? 600000; }); }, style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0B6E4F), foregroundColor: const Color(0xFFD4AF37)), child: const Text("አዘምን (Update Stats)")),
        ]))),
      ]),
    );
  }

  Widget _box(String l, String v) => Expanded(child: Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: const Color(0xFF171D2D), borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.white24)), child: Column(children: [Text(v, style: const TextStyle(color: Color(0xFFD4AF37), fontWeight: FontWeight.bold, fontSize: 15)), Text(l, style: const TextStyle(color: Colors.white, fontSize: 10))])));
}
// END_ADMIN
