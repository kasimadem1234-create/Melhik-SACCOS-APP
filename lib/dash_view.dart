import 'package:flutter/material.dart';
import 'store.dart';

class DashView extends StatefulWidget {
  const DashView({super.key});
  @override
  State<DashView> createState() => _DashViewState();
}

class _DashViewState extends State<DashView> {
  bool hide = false;

  @override
  Widget build(BuildContext context) {
    final u = AppStore.currentUser!;
    double total = u.regSav + u.volSav;
    double maxLoan = (total * 3) > 100000 ? 100000 : (total * 3);
    final myTxs = AppStore.txs.where((t) => t.phone == u.phone).toList();

    return ListView(padding: const EdgeInsets.all(16), children: [
      if (u.status == 'Pending')
        Container(padding: const EdgeInsets.all(10), margin: const EdgeInsets.only(bottom: 12), decoration: BoxDecoration(color: Colors.amber.shade100, borderRadius: BorderRadius.circular(10)),
          child: const Text("⏳ ምዝገባዎ በአድሚን እስኪጸድቅ በመጠባበቅ ላይ ነው።", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold))),
      Container(padding: const EdgeInsets.all(18), decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF0B6E4F), Color(0xFF138D66)]), borderRadius: BorderRadius.circular(16)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text("ሰላም፣ ${u.name}", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
            IconButton(icon: Icon(hide ? Icons.visibility_off : Icons.visibility, color: Colors.amberAccent), onPressed: () => setState(() => hide = !hide)),
          ]),
          const Text("ጠቅላላ የቁጠባ ሂሳብ", style: TextStyle(color: Colors.white70, fontSize: 12)),
          Text(hide ? "•••••• ብር" : "${total.toStringAsFixed(2)} ብር", style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold)),
          const Divider(color: Colors.white24, height: 20),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text("ዕጣ/ሼር: ${u.shares} (${u.shares * 1000} ብር)", style: const TextStyle(color: Colors.amberAccent, fontWeight: FontWeight.bold, fontSize: 12)),
            Text("የብድር አቅም: ${maxLoan.toStringAsFixed(0)} ብር", style: const TextStyle(color: Colors.amberAccent, fontWeight: FontWeight.bold, fontSize: 12)),
          ]),
        ])),
      const SizedBox(height: 14),
      Row(children: [
        Expanded(child: ElevatedButton.icon(onPressed: () => _pay("ወርሐዊ ቁጠባ (530 ብር)"), icon: const Icon(Icons.savings), label: const Text("ቁጠባ ክፈል"))),
        const SizedBox(width: 8),
        Expanded(child: ElevatedButton.icon(onPressed: () => _pay("የዕጣ/ሼር ግዢ (1,000 ብር)"), icon: const Icon(Icons.pie_chart), label: const Text("ሼር ግዛ"))),
      ]),
      const SizedBox(height: 8),
      Row(children: [
        Expanded(child: OutlinedButton.icon(onPressed: () => _pay("መነሻ ክፍያ (2,530 ብር)"), icon: const Icon(Icons.person_add), label: const Text("መመዝገቢያ 2,530"))),
        const SizedBox(width: 8),
        Expanded(child: OutlinedButton.icon(onPressed: () => _pay("የብድር መመለሻ"), icon: const Icon(Icons.payments), label: const Text("ብድር መልስ"))),
      ]),
      const SizedBox(height: 16),
      const Text("የእርስዎ የክፍያ እንቅስቃሴዎች", style: TextStyle(fontWeight: FontWeight.bold)),
      ...myTxs.map((t) => Card(child: ListTile(title: Text(t.type), subtitle: Text("Ref: ${t.refId}"), trailing: Text("${t.amount.toStringAsFixed(0)} ብር (${t.status})")))),
    ]);
  }

  void _pay(String defType) {
    String sel = defType;
    final amtCtrl = TextEditingController(text: defType.contains("2,530") ? "2530" : (defType.contains("1,000") ? "1000" : "530"));
    final refCtrl = TextEditingController();
    showModalBottomSheet(context: context, isScrollControlled: true, builder: (_) => StatefulBuilder(builder: (ctx, setM) => Padding(
      padding: EdgeInsets.only(left: 20, right: 20, top: 20, bottom: MediaQuery.of(ctx).viewInsets.bottom + 20),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const Text("💸 የክፍያ ማስገቢያ (CBE: 1000XXX | Telebirr: 0920714309)", style: TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(value: sel, items: ["መነሻ ክፍያ (2,530 ብር)", "ወርሐዊ ቁጠባ (530 ብር)", "የዕጣ/ሼር ግዢ (1,000 ብር)", "የብድር መመለሻ"].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(), onChanged: (v) => setM(() => sel = v!)),
        TextField(controller: amtCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: "መጠን (ብር)")),
        TextField(controller: refCtrl, decoration: const InputDecoration(labelText: "የደረሰኝ ቁጥር (FT... / TXN...)")),
        const SizedBox(height: 10),
        ElevatedButton(onPressed: () {
          final u = AppStore.currentUser!;
          final a = double.tryParse(amtCtrl.text) ?? 0;
          if (a > 0 && refCtrl.text.isNotEmpty) { setState(() => AppStore.txs.add(TxItem(u.name, u.phone, sel, a, "Telebirr/CBE", refCtrl.text.trim()))); Navigator.pop(ctx); }
        }, style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0B6E4F), foregroundColor: Colors.white), child: const Text("ደረሰኝ ላክ")),
      ]))));
  }
}
// END_DASH
