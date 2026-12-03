import 'dart:io';
import 'package:flutter/material.dart';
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

  Future<void> _pickExcelCsvFile() async {
    final res = await FilePicker.platform.pickFiles(type: FileType.custom, allowedExtensions: ['csv', 'txt']);
    if (res != null && res.files.single.path != null) {
      final content = await File(res.files.single.path!).readAsString();
      int n = AppStore.importFromCsv(content);
      setState(() {});
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("✅ የ $n አባላት መረጃ ከፋይል ተጭኗል!")));
    }
  }

  @override
  Widget build(BuildContext context) {
    final pMem = AppStore.members.where((m) => m.status == 'Pending').toList();
    final pTx = AppStore.txs.where((t) => t.status == 'Pending').toList();
    final pLoan = AppStore.loans.where((l) => l.status == 'Pending').toList();

    return Container(
      color: const Color(0xFF0D111C),
      child: ListView(padding: const EdgeInsets.all(16), children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          const Text("👑 የአድሚን ዳሽቦርድ", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFFD4AF37))),
          ElevatedButton.icon(
            onPressed: () async { await AppStore.syncOnline(); setState(() {}); },
            icon: const Icon(Icons.cloud_sync, size: 16),
            label: Text(AppStore.lastSyncTime, style: const TextStyle(fontSize: 10)),
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0B6E4F), foregroundColor: const Color(0xFFD4AF37)),
          ),
        ]),
        const SizedBox(height: 12),

        // 1. ቀጥታ ከስልክ ፋይል መርጦ Excel/CSV መጫኛ
        const Text("1. የአባላት Excel (CSV) ፋይል መጫኛ", style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFD4AF37), fontSize: 15)),
        Card(color: const Color(0xFF171D2D), child: Padding(padding: const EdgeInsets.all(12), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          const Text("• ከስልክዎ ላይ የመልሕቅ SACCO የExcel (CSV) ፋይል መርጠው ሲጭኑ የሁሉም አባላት ቁጠባ፣ ሼር፣ ብድር እና ትርፍ በራሱ ይዘምናል።", style: TextStyle(color: Colors.white70, fontSize: 11)),
          const SizedBox(height: 8),
          ElevatedButton.icon(
            onPressed: _pickExcelCsvFile,
            icon: const Icon(Icons.upload_file),
            label: const Text("📂 ፋይል ምረጥና ጫን (Select File from Phone)"),
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0B6E4F), foregroundColor: const Color(0xFFD4AF37)),
          ),
        ]))),

        const SizedBox(height: 14),
        const Text("2. አዲስ አባላት ማጽደቂያ", style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFD4AF37), fontSize: 15)),
        if (pMem.isEmpty) const Text("• ምንም አዲስ ምዝገባ የለም", style: TextStyle(color: Colors.white70, fontSize: 12)),
        ...pMem.map((m) => Card(color: const Color(0xFF171D2D), child: ListTile(
          title: Text("${m.memberId} — ${m.name}", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          subtitle: Text("ፋይዳ: ${m.faydaId} | ስልክ: ${m.phone}", style: const TextStyle(color: Colors.white70, fontSize: 11)),
          trailing: ElevatedButton(onPressed: () => setState(() => m.status = 'Active'), child: const Text("አጽድቅ")),
        ))),

        const SizedBox(height: 14),
        const Text("3. የመጡ ክፍያዎች ማረጋገጫ", style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFD4AF37), fontSize: 15)),
        if (pTx.isEmpty) const Text("• ማረጋገጫ የሚጠብቅ ክፍያ የለም", style: TextStyle(color: Colors.white70, fontSize: 12)),
        ...pTx.map((t) => Card(color: const Color(0xFF171D2D), child: ListTile(
          title: Text("${t.memberName} (${t.savingAmount.toStringAsFixed(0)} + ${t.serviceFee.toStringAsFixed(0)} ብር)", style: const TextStyle(color: Colors.white)),
          subtitle: Text("${t.category} | Ref: ${t.refId}", style: const TextStyle(color: Color(0xFFD4AF37), fontSize: 11)),
          trailing: ElevatedButton(onPressed: () => setState(() {
            t.status = 'Approved';
            final mem = AppStore.members.firstWhere((m) => m.phone == t.phone);
            if (t.category.contains("ሼር")) mem.shares += (t.savingAmount ~/ 1000);
            else if (t.category.contains("ብድር")) mem.loanPaid += t.savingAmount;
            else mem.regSav += t.savingAmount;
          }), child: const Text("አጽድቅ")),
        ))),

        const SizedBox(height: 14),
        const Text("4. የብድር ጥያቄዎች ማጽደቂያ", style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFD4AF37), fontSize: 15)),
        if (pLoan.isEmpty) const Text("• ምንም የብድር ጥያቄ የለም", style: TextStyle(color: Colors.white70, fontSize: 12)),
        ...pLoan.map((l) => Card(color: const Color(0xFF171D2D), child: ListTile(
          title: Text("${l.memberName} — ${l.amount.toStringAsFixed(0)} ብር", style: const TextStyle(color: Colors.white)),
          subtitle: Text("ዓላማ: ${l.purpose} | ዋስ: ${l.guarantor}", style: const TextStyle(color: Color(0xFFD4AF37), fontSize: 11)),
          trailing: ElevatedButton(onPressed: () => setState(() {
            l.status = 'Approved';
            AppStore.members.firstWhere((m) => m.phone == l.phone).loanTaken += l.amount;
          }), child: const Text("አጽድቅ")),
        ))),

        const SizedBox(height: 14),
        const Text("5. የማኅበሩ አጠቃላይ ካፒታል ማዘመኛ", style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFD4AF37), fontSize: 15)),
        Card(color: const Color(0xFF171D2D), child: Padding(padding: const EdgeInsets.all(10), child: Column(children: [
          Row(children: [
            Expanded(child: TextField(controller: _memCnt, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: "አባላት", labelStyle: TextStyle(color: Colors.white)))),
            const SizedBox(width: 8),
            Expanded(child: TextField(controller: _capCtrl, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: "ካፒታል", labelStyle: TextStyle(color: Colors.white)))),
          ]),
          ElevatedButton(onPressed: () { setState(() { AppStore.totalOrgMembers = int.tryParse(_memCnt.text) ?? 150; AppStore.totalOrgCapital = double.tryParse(_capCtrl.text) ?? 1250000; }); AppStore.syncOnline(); }, child: const Text("አዘምን እና Online ላክ")),
        ]))),
      ]),
    );
  }
}
// END_ADMIN
