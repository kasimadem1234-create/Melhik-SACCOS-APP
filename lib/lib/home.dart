import 'package:flutter/material.dart';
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
  double regSav = 18500;
  double volSav = 4000;
  int shares = 5;
  double calcAmt = 30000;
  int calcMon = 12;

  @override
  void initState() {
    super.initState();
    am = widget.am;
  }

  @override
  Widget build(BuildContext context) {
    final pages = [_dash(), _calc(), _loanForm(), _info()];
    return Scaffold(
      backgroundColor: const Color(0xFFF3F6F5),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0B6E4F),
        foregroundColor: Colors.white,
        title: Text(am ? "መልሕቅ SACCO" : "Melhik SACCO", style: const TextStyle(fontWeight: FontWeight.bold)),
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
          NavigationDestination(icon: const Icon(Icons.info), label: am ? "መረጃ" : "Info"),
        ],
      ),
    );
  }

  Widget _dash() {
    double total = regSav + volSav;
    double maxLoan = (total * 3) > 100000 ? 100000 : (total * 3);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF0B6E4F), Color(0xFF138D66)]), borderRadius: BorderRadius.circular(16)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text(am ? "ሰላም፣ መላክ ተካልኝ" : "Hello, Melak Tekalign", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                IconButton(icon: Icon(hide ? Icons.visibility_off : Icons.visibility, color: Colors.amberAccent), onPressed: () => setState(() => hide = !hide)),
              ]),
              Text(am ? "ጠቅላላ የቁጠባ ሂሳብ" : "Total Savings", style: const TextStyle(color: Colors.white70, fontSize: 12)),
              Text(hide ? "•••••• ብር" : "${total.toStringAsFixed(2)} ብር", style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold)),
              const Divider(color: Colors.white24, height: 20),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text(am ? "ዕጣ/ሼር: $shares (${shares * 1000} ብር)" : "Shares: $shares", style: const TextStyle(color: Colors.amberAccent, fontWeight: FontWeight.bold, fontSize: 12)),
                Text(am ? "የብድር አቅም: ${maxLoan.toStringAsFixed(0)} ብር" : "Loan Limit: ${maxLoan.toStringAsFixed(0)}", style: const TextStyle(color: Colors.amberAccent, fontWeight: FontWeight.bold, fontSize: 12)),
              ]),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Row(children: [
          Expanded(child: ElevatedButton.icon(onPressed: _payModal, icon: const Icon(Icons.add_card), label: Text(am ? "ቁጠባ / ክፍያ" : "Deposit"))),
          const SizedBox(width: 10),
          Expanded(child: ElevatedButton.icon(onPressed: _payModal, icon: const Icon(Icons.pie_chart), label: Text(am ? "ሼር ግዛ" : "Buy Shares"))),
        ]),
        const SizedBox(height: 16),
        Text(am ? "የቅርብ ጊዜ እንቅስቃሴዎች" : "Recent Transactions", style: const TextStyle(fontWeight: FontWeight.bold)),
        Card(child: ListTile(leading: const Icon(Icons.arrow_downward, color: Colors.green), title: Text(am ? "ወርሐዊ ቁጠባ (Telebirr)" : "Monthly Savings"), trailing: const Text("+1,500 ብር", style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold)))),
        Card(child: ListTile(leading: const Icon(Icons.arrow_upward, color: Colors.red), title: Text(am ? "የሥራ ማስኬጃ ክፍያ" : "Service Charge"), trailing: const Text("-30 ብር", style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)))),
      ],
    );
  }

  void _payModal() {
    showModalBottomSheet(
      context: context,
      builder: (_) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(am ? "💸 በቴሌብር ወይም CBE ክፍያ መፈጸሚያ" : "Pay via Telebirr / CBE", style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          const Text("• CBE: 1000XXXXXXXXX (መልሕቅ SACCO)\n• Telebirr: 0920714309"),
          const SizedBox(height: 12),
          TextField(decoration: InputDecoration(labelText: am ? "የደረሰኝ ቁጥር (FT... / TXN...)" : "Reference ID", border: const OutlineInputBorder())),
          const SizedBox(height: 12),
          ElevatedButton(onPressed: () => Navigator.pop(context), style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0B6E4F), foregroundColor: Colors.white), child: Text(am ? "ደረሰኝ ላክ" : "Submit")),
        ]),
      ),
    );
  }

  Widget _calc() {
    double mp = calcAmt / calcMon;
    double totInt = 0;
    double rem = calcAmt;
    for (int i = 0; i < calcMon; i++) {
      totInt += rem * (0.12 / 12);
      rem -= mp;
    }
    return ListView(padding: const EdgeInsets.all(16), children: [
      Text(am ? "🧮 የብድር ማስያ (12% Reducing Balance)" : "Loan Calculator (12%)", style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
      const SizedBox(height: 14),
      Text("${am ? 'የብድር መጠን' : 'Amount'}: ${calcAmt.toStringAsFixed(0)} ብር"),
      Slider(value: calcAmt, min: 3000, max: 100000, divisions: 97, onChanged: (v) => setState(() => calcAmt = v)),
      Text("${am ? 'ጊዜ' : 'Months'}: $calcMon ${am ? 'ወር' : 'Months'}"),
      Slider(value: calcMon.toDouble(), min: 3, max: 36, divisions: 33, onChanged: (v) => setState(() => calcMon = v.toInt())),
      Card(child: ListTile(title: Text(am ? "ጠቅላላ የ12% ወለድ" : "Total Interest"), trailing: Text("${totInt.toStringAsFixed(2)} ብር", style: const TextStyle(fontWeight: FontWeight.bold)))),
      Card(child: ListTile(title: Text(am ? "ጠቅላላ ተመላሽ" : "Total Repayment"), trailing: Text("${(calcAmt + totInt).toStringAsFixed(2)} ብር", style: const TextStyle(fontWeight: FontWeight.bold)))),
    ]);
  }

  Widget _loanForm() {
    return ListView(padding: const EdgeInsets.all(16), children: [
      Text(am ? "💳 የብድር መጠየቂያ ፎርም" : "Loan Application", style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
      const SizedBox(height: 12),
      TextField(keyboardType: TextInputType.number, decoration: InputDecoration(labelText: am ? "የብድር መጠን (እስከ 100,000 ብር)" : "Amount", border: const OutlineInputBorder())),
      const SizedBox(height: 12),
      TextField(decoration: InputDecoration(labelText: am ? "የዋስ (Guarantor) ስም እና ስልክ" : "Guarantor Info", border: const OutlineInputBorder())),
      const SizedBox(height: 16),
      ElevatedButton(onPressed: () => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(am ? "✅ ጥያቄዎ ተልኳል!" : "Submitted!"))), style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0B6E4F), foregroundColor: Colors.white), child: Text(am ? "ጥያቄውን ላክ" : "Submit")),
    ]);
  }

  Widget _info() {
    return ListView(padding: const EdgeInsets.all(16), children: const [
      Card(child: ListTile(title: Text("መነሻ ክፍያ (2,530 ብር)", style: TextStyle(fontWeight: FontWeight.bold)), subtitle: Text("መመዝገቢያ 1,000 + ሼር 1,000 + ቁጠባ 500 + ሥራ ማስኬጃ 30"))),
      Card(child: ListTile(title: Text("ያግኙን (Contact)", style: TextStyle(fontWeight: FontWeight.bold)), subtitle: Text("ስልክ፦ 0920714309 / 0912720531\nቴሌግራም፦ @Lifeismuchboring / @iyob31"))),
    ]);
  }
}
