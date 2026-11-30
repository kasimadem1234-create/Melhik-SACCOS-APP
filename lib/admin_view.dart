import 'package:flutter/material.dart';
import 'store.dart';

class AdminPanel extends StatefulWidget {
  const AdminPanel({super.key});
  @override
  State<AdminPanel> createState() => _AdminPanelState();
}

class _AdminPanelState extends State<AdminPanel> {
  final _csvCtrl = TextEditingController();
  final _memCntCtrl = TextEditingController(text: "${AppStore.totalOrgMembers}");
  final _capCtrl = TextEditingController(text: "${AppStore.totalOrgCapital.toStringAsFixed(0)}");

  @override
  Widget build(BuildContext context) {
    final pMem = AppStore.members.where((m) => m.status == 'Pending').toList();
    final pTx = AppStore.txs.where((t) => t.status == 'Pending').toList();
    final pLoan = AppStore.loans.where((l) => l.status == 'Pending').toList();

    return ListView(padding: const EdgeInsets.all(16), children: [
      const Text("👑 የአድሚን መቆጣጠሪያ (Admin)", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0B6E4F))),
      const SizedBox(height: 12),

      // 1. የExcel (CSV) መረጃ መጫኛ
      Card(color: Colors.white, child: Padding(padding: const EdgeInsets.all(12), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const Text("📊 ከExcel (CSV) የአባላት መረጃ መጫኛ", style: TextStyle(fontWeight: FontWeight.bold)),
        const Text("ቅርጸት: መለያ,ስም,ስልክ,PIN,ቁጠባ,ሼር,ብድር\nምሳሌ: MLK-02,አበበ,0911223344,1234,5000,2,0", style: TextStyle(fontSize: 11, color: Colors.grey)),
        const SizedBox(height: 8),
        TextField(controller: _csvCtrl, maxLines: 3, decoration: const InputDecoration(hintText: "የExcel መረጃውን እዚህ ይለጥፉ...", border: OutlineInputBorder())),
        const SizedBox(height: 8),
        ElevatedButton(
          onPressed: () {
            int n = AppStore.importFromCsv(_csvCtrl.text);
            _csvCtrl.clear();
            setState(() {});
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("✅ የ $n አባላት መረጃ ከExcel ተጭኗል!")));
          },
          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0B6E4F), foregroundColor: Colors.white),
          child: const Text("መረጃውን ጫን (Import Excel)"),
        ),
      ]))),

      // 2. የማኅበሩ አጠቃላይ ካፒታል ማዘመኛ
      Card(color: Colors.white, child: Padding(padding: const EdgeInsets.all(12), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const Text("🏛 የማኅበሩ አባላት እና ካፒታል ማዘመኛ", style: TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Row(children: [
          Expanded(child: TextField(controller: _memCntCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: "ጠቅላላ አባላት"))),
          const SizedBox(width: 8),
          Expanded(child: TextField(controller: _capCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: "ጠቅላላ ካፒታል"))),
        ]),
        ElevatedButton(
          onPressed: () {
            setState(() {
              AppStore.totalOrgMembers = int.tryParse(_memCntCtrl.text) ?? AppStore.totalOrgMembers;
              AppStore.totalOrgCapital = double.tryParse(_capCtrl.text) ?? AppStore.totalOrgCapital;
            });
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("✅ የማኅበሩ መረጃ ታድሷል!")));
          },
          child: const Text("አዘምን (Update Stats)"),
        ),
      ]))),

      const SizedBox(height: 12),
      Text("3. አዲስ አባላት ማጽደቂያ (${pMem.length})", style: const TextStyle(fontWeight: FontWeight.bold)),
      ...pMem.map((m) => Card(child: ListTile(title: Text("${m.name} (${m.phone})"), subtitle: Text("ID: ${m.faydaId} | እቅድ: ${m.monthlyPlan} ብር"),
        trailing: ElevatedButton(onPressed: () => setState(() => m.status = 'Active'), style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white), child: const Text("አጽድቅ"))))),

      Text("4. የመጡ ክፍያዎች (${pTx.length})", style: const TextStyle(fontWeight: FontWeight.bold)),
      ...pTx.map((t) => Card(child: ListTile(title: Text("${t.memberName} - ${t.amount.toStringAsFixed(0)} ብር"), subtitle: Text("${t.type} | Ref: ${t.refId}"),
        trailing: ElevatedButton(onPressed: () => setState(() {
          t.status = 'Approved';
          final mem = AppStore.members.firstWhere((m) => m.phone == t.phone);
          if (t.type.contains("ሼር")) mem.shares += (t.amount ~/ 1000);
          else if (t.type.contains("2,530")) { mem.shares += 1; mem.regSav += 500; }
          else if (t.type.contains("ብድር")) mem.loanBal = (mem.loanBal - t.amount).clamp(0, 999999);
          else mem.regSav += (t.amount - 30).clamp(0, 999999);
        }), style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white), child: const Text("አጽድቅ"))))),

      Text("5. የብድር ጥያቄዎች (${pLoan.length})", style: const TextStyle(fontWeight: FontWeight.bold)),
      ...pLoan.map((l) => Card(child: ListTile(title: Text("${l.memberName} - ${l.amount.toStringAsFixed(0)} ብር"), subtitle: Text("ዋስ: ${l.guarantor}"),
        trailing: ElevatedButton(onPressed: () => setState(() { l.status = 'Approved'; AppStore.members.firstWhere((m) => m.phone == l.phone).loanBal += l.amount; }), style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white), child: const Text("አጽድቅ"))))),
    ]);
  }
}
// END_ADMIN
