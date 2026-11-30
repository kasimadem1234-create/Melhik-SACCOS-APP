import 'package:flutter/material.dart';
import 'store.dart';

class AdminPanel extends StatefulWidget {
  const AdminPanel({super.key});
  @override
  State<AdminPanel> createState() => _AdminPanelState();
}

class _AdminPanelState extends State<AdminPanel> {
  @override
  Widget build(BuildContext context) {
    final pMem = AppStore.members.where((m) => m.status == 'Pending').toList();
    final pTx = AppStore.txs.where((t) => t.status == 'Pending').toList();
    final pLoan = AppStore.loans.where((l) => l.status == 'Pending').toList();

    return ListView(padding: const EdgeInsets.all(16), children: [
      const Text("👑 የአድሚን መቆጣጠሪያ (Admin)", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0B6E4F))),
      const SizedBox(height: 12),
      Text("1. አዲስ አባላት (${pMem.length})", style: const TextStyle(fontWeight: FontWeight.bold)),
      ...pMem.map((m) => Card(child: ListTile(title: Text("${m.name} (${m.phone})"), subtitle: Text("ID: ${m.idNum}"),
        trailing: ElevatedButton(onPressed: () => setState(() => m.status = 'Active'), style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white), child: const Text("አጽድቅ"))))),
      const SizedBox(height: 12),
      Text("2. የመጡ ክፍያዎች (${pTx.length})", style: const TextStyle(fontWeight: FontWeight.bold)),
      ...pTx.map((t) => Card(child: ListTile(title: Text("${t.memberName} - ${t.amount.toStringAsFixed(0)} ብር"), subtitle: Text("${t.type} | Ref: ${t.refId}"),
        trailing: ElevatedButton(onPressed: () => setState(() {
          t.status = 'Approved';
          final mem = AppStore.members.firstWhere((m) => m.phone == t.phone);
          if (t.type.contains("ሼር")) mem.shares += (t.amount ~/ 1000);
          else if (t.type.contains("2,530")) { mem.shares += 1; mem.regSav += 500; }
          else if (t.type.contains("ብድር")) mem.loanBal = (mem.loanBal - t.amount).clamp(0, 999999);
          else mem.regSav += (t.amount - 30).clamp(0, 999999);
        }), style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white), child: const Text("አጽድቅ"))))),
      const SizedBox(height: 12),
      Text("3. የብድር ጥያቄዎች (${pLoan.length})", style: const TextStyle(fontWeight: FontWeight.bold)),
      ...pLoan.map((l) => Card(child: ListTile(title: Text("${l.memberName} - ${l.amount.toStringAsFixed(0)} ብር"), subtitle: Text("ዋስ: ${l.guarantor}"),
        trailing: ElevatedButton(onPressed: () => setState(() { l.status = 'Approved'; AppStore.members.firstWhere((m) => m.phone == l.phone).loanBal += l.amount; }), style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white), child: const Text("አጽድቅ"))))),
    ]);
  }
}
