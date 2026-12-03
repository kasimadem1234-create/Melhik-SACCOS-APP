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
  final _pdfTitle = TextEditingController();

  Future<void> _importSheet(String sheetType, String label) async {
    final res = await FilePicker.platform.pickFiles(type: FileType.custom, allowedExtensions: ['csv', 'txt']);
    if (res != null && res.files.single.path != null) {
      final text = await File(res.files.single.path!).readAsString();
      int n = AppStore.importSheetCsv(text, sheetType);
      setState(() {});
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("✅ $label: የ $n አባላት መረጃ ተጭኗል!")));
    }
  }

  Future<void> _uploadPdf() async {
    if (_pdfTitle.text.trim().isEmpty) return;
    final res = await FilePicker.platform.pickFiles(type: FileType.custom, allowedExtensions: ['pdf']);
    if (res != null && res.files.single.path != null) {
      setState(() {
        AppStore.policies.add(DocItem(_pdfTitle.text.trim(), res.files.single.name));
        _pdfTitle.clear();
      });
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("✅ የPDF መመሪያው ለአባላት ተሰራጭቷል!")));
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
        const Text("👑 የአድሚን ዳሽቦርድ (Admin)", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFFD4AF37))),
        const SizedBox(height: 12),

        // 1. ለየብቻ ከስልክ Excel/CSV መጫኛ
        const Text("1. የExcel Sheets ለየብቻ ከስልክ መጫኛ", style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFD4AF37), fontSize: 14)),
        Card(color: const Color(0xFF171D2D), child: Padding(padding: const EdgeInsets.all(10), child: Wrap(spacing: 8, runSpacing: 8, children: [
          ElevatedButton(onPressed: () => _importSheet('members', 'የአባላት መዝገብ'), child: const Text("📂 1. የአባላት መዝገብ")),
          ElevatedButton(onPressed: () => _importSheet('savings', 'የቁጠባ መዝገብ'), child: const Text("📂 2. የቁጠባ መዝገብ")),
          ElevatedButton(onPressed: () => _importSheet('shares', 'የዕጣ/ሼር መዝገብ'), child: const Text("📂 3. የሼር መዝገብ")),
          ElevatedButton(onPressed: () => _importSheet('loans', 'የብድር መዝገብ'), child: const Text("📂 4. የብድር መዝገብ")),
          ElevatedButton(onPressed: () => _importSheet('dividend', 'የትርፍ ክፍፍል'), child: const Text("📂 5. የትርፍ ክፍፍል")),
        ]))),

        const SizedBox(height: 12),
        // 2. አዲስ አባላት ማጽደቂያ (ክፍያ መፈጸሙን ሳያረጋግጥ አያጸድቅም)
        const Text("2. አዲስ አባላት ማጽደቂያ (ክፍያ ማረጋገጫ ያለው)", style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFD4AF37), fontSize: 14)),
        if (pMem.isEmpty) const Text("• ምንም አዲስ ምዝገባ የለም", style: TextStyle(color: Colors.white70, fontSize: 12)),
        ...pMem.map((m) => Card(color: const Color(0xFF171D2D), child: Padding(padding: const EdgeInsets.all(10), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text("${m.memberId} — ${m.name} (${m.phone})", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          Text("FAN: ${m.faydaId} | ወራሽ: ${m.kinName}", style: const TextStyle(color: Colors.white70, fontSize: 11)),
          const SizedBox(height: 6),
          m.initialPaymentVerified
              ? ElevatedButton(onPressed: () => setState(() => m.status = 'Active'), style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0B6E4F), foregroundColor: const Color(0xFFD4AF37)), child: const Text("✅ ክፍያ ተረጋግጧል — አባልነቱን አጽድቅ"))
              : const Text("⚠️ ማሳሰቢያ፦ ክፍያው ገና አልተረጋገጠም! መጀመሪያ ክፍያውን ከታች ያጽድቁ።", style: TextStyle(color: Colors.orangeAccent, fontSize: 11, fontWeight: FontWeight.bold)),
        ])))),

        const SizedBox(height: 12),
        // 3. የመጡ ክፍያዎች ማረጋገጫ
        const Text("3. የመጡ ክፍያዎች ማረጋገጫ", style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFD4AF37), fontSize: 14)),
        if (pTx.isEmpty) const Text("• ማረጋገጫ የሚጠብቅ ክፍያ የለም", style: TextStyle(color: Colors.white70, fontSize: 12)),
        ...pTx.map((t) => Card(color: const Color(0xFF171D2D), child: ListTile(
          title: Text("${t.memberName} (${t.savingAmount.toStringAsFixed(0)} + ${t.serviceFee.toStringAsFixed(0)} ብር)", style: const TextStyle(color: Colors.white)),
          subtitle: Text("${t.category} | Ref: ${t.refId}", style: const TextStyle(color: Color(0xFFD4AF37), fontSize: 11)),
          trailing: ElevatedButton(onPressed: () => setState(() {
            t.status = 'Approved';
            final mem = AppStore.members.firstWhere((m) => m.phone == t.phone);
            mem.initialPaymentVerified = true;
            if (t.category.contains("ሼር")) mem.shares += (t.savingAmount ~/ 1000);
            else if (t.category.contains("ብድር")) mem.loanPaid += t.savingAmount;
            else if (t.category.contains("ቁጠባ")) mem.regSav += t.savingAmount;
          }), child: const Text("አጽድቅ")),
        ))),

        const SizedBox(height: 12),
        // 4. መተዳደሪያ ደንብና መመሪያዎች በPDF መጫኛ
        const Text("4. መተዳደሪያ ደንብና መመሪያዎች (PDF Upload)", style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFD4AF37), fontSize: 14)),
        Card(color: const Color(0xFF171D2D), child: Padding(padding: const EdgeInsets.all(10), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          TextField(controller: _pdfTitle, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: "የሰነዱ ርዕስ (ለምሳሌ፡ መተዳደሪያ ደንብ / የብድር መመሪያ)", labelStyle: TextStyle(color: Colors.white70, fontSize: 12))),
          const SizedBox(height: 6),
          ElevatedButton.icon(onPressed: _uploadPdf, icon: const Icon(Icons.picture_as_pdf), label: const Text("📄 PDF ምረጥና ለአባላት ጫን")),
        ]))),

        const SizedBox(height: 12),
        // 5. የማኅበሩ አጠቃላይ ካፒታል ማዘመኛ
        const Text("5. የማኅበሩ አጠቃላይ ካፒታል ማዘመኛ", style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFD4AF37), fontSize: 14)),
        Card(color: const Color(0xFF171D2D), child: Padding(padding: const EdgeInsets.all(10), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            Expanded(child: TextField(controller: _memCnt, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: "አባላት", labelStyle: TextStyle(color: Colors.white)))),
            const SizedBox(width: 8),
            Expanded(child: TextField(controller: _capCtrl, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: "ካፒታል", labelStyle: TextStyle(color: Colors.white)))),
          ]),
          const SizedBox(height: 8),
          ElevatedButton(
            onPressed: () {
              setState(() {
                AppStore.totalOrgMembers = int.tryParse(_memCnt.text) ?? 150;
                AppStore.totalOrgCapital = double.tryParse(_capCtrl.text) ?? 1250000;
              });
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("✅ መረጃው ተዘምኖ ለሁሉም አባላት ተደርሷል!")));
            },
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0B6E4F), foregroundColor: const Color(0xFFD4AF37)),
            child: const Text("መረጃውን አዘምን (Save & Publish)"),
          ),
        ]))),
      ]),
    );
  }
}
// END_ADMIN
