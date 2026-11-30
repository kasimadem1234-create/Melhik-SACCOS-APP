import 'package:flutter/material.dart';
import 'store.dart';
import 'login.dart';

class HomePage extends StatefulWidget {
  final bool am;
  const HomePage({super.key, required this.am});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int idx = 0;
  late bool am;
  bool hide = false;
  double calcAmt = 30000;
  int calcMon = 12;

  @override
  void initState() {
    super.initState();
    am = widget.am;
  }

  @override
  Widget build(BuildContext context) {
    final isAdm = AppStore.isAdmin();
    final pages = isAdm ? [_dash(), _calc(), _loanForm(), _adminPanel()] : [_dash(), _calc(), _loanForm(), _info()];
    return Scaffold(
      backgroundColor: const Color(0xFFF3F6F5),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0B6E4F),
        foregroundColor: Colors.white,
        title: Text(am ? "መልሕቅ|MELHIK" : "MELHIK|መልሕቅ", style: const TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(icon: const Icon(Icons.language), onPressed: () => setState(() => am = !am)),
          IconButton(icon: const Icon(Icons.logout), onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => LoginPage(am: am, onLang: () {})))),
        ],
      ),
      body: pages[idx],
      bottomNavigationBar: NavigationBar(
        selectedIndex: idx,
        onDestinationSelected: (i) => setState(() => idx = i),
        destinations: [
          NavigationDestination(icon: const Icon(Icons.dashboard), label: am ? "ዋና ገጽ" : "Home"),
          NavigationDestination(icon: const Icon(Icons.calculate), label: am ? "ብድር ማስያ" : "Calculator"),
          NavigationDestination(icon: const Icon(Icons.request_quote), label: am ? "ብድር ጠይቅ" : "Loan"),
          NavigationDestination(icon: Icon(isAdm ? Icons.admin_panel_settings : Icons.info), label: isAdm ? (am ? "አድሚን" : "Admin") : (am ? "መረጃ" : "Info")),
        ],
      ),
    );
  }

  Widget _dash() {
    final u = AppStore.currentUser!;
    double total = u.regSav + u.volSav;
    double maxLoan = (total * 3) > 100000 ? 100000 : (total * 3);
    final myTxs = AppStore.txs.where((t) => t.phone == u.phone).toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (u.status == 'Pending')
          Container(
            padding: const EdgeInsets.all(10),
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(color: Colors.amber.shade100, borderRadius: BorderRadius.circular(10)),
            child: Text(am ? "⏳ የአባልነት ምዝገባዎ በአድሚን እስኪጸድቅ በመጠባበቅ ላይ ነው።" : "⏳ Membership pending approval.", style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
          ),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF0B6E4F), Color(0xFF138D66)]), borderRadius: BorderRadius.circular(16)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text(am ? "ሰላም፣ ${u.name}" : "Hello, ${u.name}", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
              IconButton(icon: Icon(hide ? Icons.visibility_off : Icons.visibility, color: Colors.amberAccent), onPressed: () => setState(() => hide = !hide)),
            ]),
            Text(am ? "ጠቅላላ የቁጠባ ሂሳብ" : "Total Savings", style: const TextStyle(color: Colors.white70, fontSize: 12)),
            Text(hide ? "•••••• ብር" : "${total.toStringAsFixed(2)} ብር", style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold)),
            const Divider(color: Colors.white24, height: 20),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text(am ? "ዕጣ/ሼር: ${u.shares} (${u.shares * 1000} ብር)" : "Shares: ${u.shares}", style: const TextStyle(color: Colors.amberAccent, fontWeight: FontWeight.bold, fontSize: 12)),
              Text(am ? "የብድር አቅም: ${maxLoan.toStringAsFixed(0)} ብር" : "Loan Limit: ${maxLoan.toStringAsFixed(0)}", style: const TextStyle(color: Colors.amberAccent, fontWeight: FontWeight.bold, fontSize: 12)),
            ]),
          ]),
        ),
        const SizedBox(height: 16),
        Row(children: [
          Expanded(child: ElevatedButton.icon(onPressed: () => _payModal("ወርሐዊ ቁጠባ (500+30 ብር)"), icon: const Icon(Icons.savings), label: Text(am ? "ቁጠባ ክፈል" : "Pay Savings"))),
          const SizedBox(width: 8),
          Expanded(child: ElevatedButton.icon(onPressed: () => _payModal("የዕጣ/ሼር ግዢ (1,000 ብር)"), icon: const Icon(Icons.pie_chart), label: Text(am ? "ሼር ግዛ" : "Buy Share"))),
        ]),
        const SizedBox(height: 8),
        Row(children: [
          Expanded(child: OutlinedButton.icon(onPressed: () => _payModal("መነሻ ክፍያ (2,530 ብር)"), icon: const Icon(Icons.person_add), label: Text(am ? "መመዝገቢያ 2,530" : "Reg Fee 2,530"))),
          const SizedBox(width: 8),
          Expanded(child: OutlinedButton.icon(onPressed: () => _payModal("የብድር መመለሻ"), icon: const Icon(Icons.payments), label: Text(am ? "ብድር መልስ" : "Repay Loan"))),
        ]),
        const SizedBox(height: 18),
        Text(am ? "የእርስዎ የክፍያ እንቅስቃሴዎች" : "Your Transactions", style: const TextStyle(fontWeight: FontWeight.bold)),
        if (myTxs.isEmpty) Padding(padding: const EdgeInsets.all(16), child: Text(am ? "እስካሁን ምንም ክፍያ አልተመዘገበም።" : "No transactions yet.", style: const TextStyle(color: Colors.grey))),
        ...myTxs.map((t) => Card(child: ListTile(
          title: Text(t.type, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
          subtitle: Text("${t.method} | Ref: ${t.refId}"),
          trailing: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Text("${t.amount.toStringAsFixed(0)} ብር", style: const TextStyle(fontWeight: FontWeight.bold)),
            Text(t.status, style: TextStyle(fontSize: 11, color: t.status == 'Approved' ? Colors.green : Colors.orange)),
          ]),
        ))),
      ],
    );
  }

  void _payModal(String defaultType) {
    String selectedType = defaultType;
    String method = "Telebirr";
    final amtCtrl = TextEditingController(text: defaultType.contains("2,530") ? "2530" : (defaultType.contains("1,000") ? "1000" : "530"));
    final refCtrl = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => StatefulBuilder(builder: (ctx, setM) => Padding(
        padding: EdgeInsets.only(left: 20, right: 20, top: 20, bottom: MediaQuery.of(ctx).viewInsets.bottom + 20),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(am ? "💸 የክፍያ ማስገቢያ ፎርም" : "Submit Payment", style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          const Text("• CBE: 1000XXXXXXXXX (መልሕቅ SACCO)\n• Telebirr: 0920714309", style: TextStyle(fontSize: 12, color: Colors.teal)),
          const SizedBox(height: 10),
          DropdownButtonFormField<String>(
            value: selectedType,
            items: ["መነሻ ክፍያ (2,530 ብር)", "ወርሐዊ ቁጠባ (500+30 ብር)", "የዕጣ/ሼር ግዢ (1,000 ብር)", "የብድር መመለሻ"]
                .map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
            onChanged: (v) => setM(() => selectedType = v!),
            decoration: const InputDecoration(border: OutlineInputBorder()),
          ),
          const SizedBox(height: 10),
          TextField(controller: amtCtrl, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: am ? "የከፈሉት የገንዘብ መጠን (ብር)" : "Amount (ETB)", border: const OutlineInputBorder())),
          const SizedBox(height: 10),
          TextField(controller: refCtrl, decoration: InputDecoration(labelText: am ? "የደረሰኝ ቁጥር (FT... / TXN...)" : "Transaction Reference ID", border: const OutlineInputBorder())),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: () {
              final u = AppStore.currentUser!;
              final amt = double.tryParse(amtCtrl.text) ?? 0;
              if (amt > 0 && refCtrl.text.isNotEmpty) {
                setState(() {
                  AppStore.txs.add(TxItem(u.name, u.phone, selectedType, amt, method, refCtrl.text.trim()));
                });
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(am ? "✅ ደረሰኝዎ ለአድሚን ተልኳል!" : "Receipt sent to Admin!")));
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0B6E4F), foregroundColor: Colors.white),
            child: Text(am ? "ደረሰኝ ላክ (Submit)" : "Submit Receipt"),
          ),
        ]),
      )),
    );
  }

  Widget _calc() {
    double mp = calcAmt / calcMon;
    double totInt = 0, rem = calcAmt;
    for (int i = 0; i < calcMon; i++) { totInt += rem * (0.12 / 12); rem -= mp; }
    return ListView(padding: const EdgeInsets.all(16), children: [
      Text(am ? "🧮 የብድር ማስያ (12% Reducing Balance)" : "Loan Calculator (12%)", style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
      Slider(value: calcAmt, min: 3000, max: 100000, divisions: 97, onChanged: (v) => setState(() => calcAmt = v)),
      Text("${am ? 'መጠን' : 'Amount'}: ${calcAmt.toStringAsFixed(0)} ብር | $calcMon ${am ? 'ወር' : 'Mo'}"),
      Slider(value: calcMon.toDouble(), min: 3, max: 36, divisions: 33, onChanged: (v) => setState(() => calcMon = v.toInt())),
      Card(child: ListTile(title: Text(am ? "ጠቅላላ የ12% ወለድ" : "Total Interest"), trailing: Text("${totInt.toStringAsFixed(2)} ብር", style: const TextStyle(fontWeight: FontWeight.bold)))),
