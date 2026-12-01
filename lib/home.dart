import 'package:flutter/material.dart';
import 'store.dart';
import 'login.dart';
import 'dash_view.dart';
import 'loan_views.dart';
import 'admin_view.dart';

class HomePage extends StatefulWidget {
  final bool am;
  const HomePage({super.key, required this.am});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int idx = 0;

  @override
  Widget build(BuildContext context) {
    final isAdm = AppStore.isAdmin();
    final u = AppStore.currentUser!;
    final myTxs = AppStore.txs.where((t) => t.phone == u.phone).toList();
    final myLoans = AppStore.loans.where((l) => l.phone == u.phone).toList();

    final historyPage = Container(
      color: const Color(0xFF0D111C),
      child: ListView(padding: const EdgeInsets.all(16), children: [
        const Text("📜 የክፍያ እና የብድር ታሪክ (Transactions)", style: TextStyle(color: Color(0xFFD4AF37), fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        if (myTxs.isEmpty && myLoans.isEmpty) const Text("እስካሁን ምንም እንቅስቃሴ አልተመዘገበም።", style: TextStyle(color: Colors.white54)),
        ...myTxs.map((t) => Card(color: const Color(0xFF171D2D), child: ListTile(
          leading: const Icon(Icons.receipt_long, color: Color(0xFFD4AF37)),
          title: Text(t.type, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
          subtitle: Text("Ref: ${t.refId} | ${t.date}", style: const TextStyle(color: Colors.white60, fontSize: 11)),
          trailing: Text("ETB ${t.amount.toStringAsFixed(0)}\n(${t.status})", textAlign: TextAlign.right, style: TextStyle(color: t.status == 'Approved' ? Colors.greenAccent : const Color(0xFFD4AF37), fontWeight: FontWeight.bold, fontSize: 11)),
        ))),
        ...myLoans.map((l) => Card(color: const Color(0xFF171D2D), child: ListTile(
          leading: const Icon(Icons.credit_score, color: Colors.greenAccent),
          title: Text("የብድር ጥያቄ: ${l.amount.toStringAsFixed(0)} ብር", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
          subtitle: Text("ዓላማ: ${l.purpose} | ዋስ: ${l.guarantor}", style: const TextStyle(color: Colors.white60, fontSize: 11)),
          trailing: Text(l.status, style: TextStyle(color: l.status == 'Approved' ? Colors.greenAccent : const Color(0xFFD4AF37), fontWeight: FontWeight.bold)),
        ))),
      ]),
    );

    final creditPage = DefaultTabController(
      length: 2,
      child: Column(children: [
        Container(color: const Color(0xFF0B6E4F), child: const TabBar(labelColor: Color(0xFFD4AF37), unselectedLabelColor: Colors.white70, indicatorColor: Color(0xFFD4AF37), tabs: [Tab(text: "🧮 ብድር ማስያ"), Tab(text: "💳 ብድር ማመልከቻ")])),
        const Expanded(child: TabBarView(children: [LoanCalcView(), LoanApplyView()])),
      ]),
    );

    final pages = [const DashView(), historyPage, creditPage, isAdm ? const AdminPanel() : _myFullFile(u)];

    return Scaffold(
      backgroundColor: const Color(0xFF0D111C),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0B6E4F),
        foregroundColor: const Color(0xFFD4AF37),
        elevation: 0,
        title: const Text("መልሕቅ|MELHIK", style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [IconButton(icon: const Icon(Icons.logout, color: Color(0xFFD4AF37)), onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginPage(am: true, onLang: _noop))))],
      ),
      body: pages.elementAt(idx),
      bottomNavigationBar: NavigationBar(
        backgroundColor: const Color(0xFF171D2D),
        indicatorColor: const Color(0xFF0B6E4F),
        selectedIndex: idx,
        onDestinationSelected: (i) => setState(() => idx = i),
        destinations: [
          const NavigationDestination(icon: Icon(Icons.home, color: Color(0xFFD4AF37)), label: "ዋና ገጽ"),
          const NavigationDestination(icon: Icon(Icons.history, color: Color(0xFFD4AF37)), label: "ታሪክ"),
          const NavigationDestination(icon: Icon(Icons.credit_score, color: Color(0xFFD4AF37)), label: "ብድር"),
          NavigationDestination(icon: Icon(isAdm ? Icons.admin_panel_settings : Icons.folder_shared, color: const Color(0xFFD4AF37)), label: isAdm ? "አድሚን" : "መረጃዬ"),
        ],
      ),
    );
  }

  Widget _myFullFile(Member u) {
    return Container(
      color: const Color(0xFF0D111C),
      child: ListView(padding: const EdgeInsets.all(16), children: [
        const Text("📁 የአባልነት ሙሉ መረጃዬ (Member File)", style: TextStyle(color: Color(0xFFD4AF37), fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        Card(color: const Color(0xFF171D2D), child: Padding(padding: const EdgeInsets.all(14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text("• ሙሉ ስም፦ ${u.name}", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          Text("• የአባልነት መለያ፦ ${u.memberId} | ጾታ፦ ${u.gender}", style: const TextStyle(color: Colors.white70)),
          Text("• ስልክ፦ ${u.phone}", style: const TextStyle(color: Colors.white70)),
          Text("• ፋይዳ (FIN)፦ ${u.faydaId} ✅", style: const TextStyle(color: Colors.greenAccent)),
          Text("• አድራሻ፦ ${u.region}፣ ${u.subCity}፣ ወረዳ ${u.woreda}", style: const TextStyle(color: Colors.white70)),
          Text("• ሕጋዊ ወራሽ፦ ${u.beneficiaryName} (${u.beneficiaryRel})", style: const TextStyle(color: Colors.white70)),
          const Divider(color: Colors.white24),
          Text("• ጠቅላላ ቁጠባ፦ ${(u.regSav + u.volSav).toStringAsFixed(2)} ብር", style: const TextStyle(color: Color(0xFFD4AF37), fontWeight: FontWeight.bold)),
          Text("• ዕጣ / ሼር፦ ${u.shares} ዕጣ (${u.shares * 1000} ብር)", style: const TextStyle(color: Color(0xFFD4AF37), fontWeight: FontWeight.bold)),
          Text("• ቀሪ ብድር፦ ${u.loanBal.toStringAsFixed(2)} ብር", style: const TextStyle(color: Colors.amberAccent)),
        ]))),
      ]),
    );
  }
}
void _noop() {}
// END_HOME
