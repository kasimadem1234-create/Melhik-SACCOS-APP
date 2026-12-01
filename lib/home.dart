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

    final historyPage = Container(
      color: const Color(0xFF0D111C),
      child: ListView(padding: const EdgeInsets.all(16), children: [
        const Text("📜 የክፍያ እና ግብይት ታሪክ (History)", style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        if (myTxs.isEmpty) const Text("እስካሁን ምንም ግብይት አልተመዘገበም።", style: TextStyle(color: Colors.white54)),
        ...myTxs.map((t) => Card(color: const Color(0xFF171D2D), child: ListTile(
          title: Text(t.type, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
          subtitle: Text("Ref: ${t.refId}", style: const TextStyle(color: Colors.white60, fontSize: 11)),
          trailing: Text("ETB ${t.amount.toStringAsFixed(0)} (${t.status})", style: TextStyle(color: t.status == 'Approved' ? Colors.greenAccent : Colors.amberAccent, fontWeight: FontWeight.bold, fontSize: 12)),
        ))),
      ]),
    );

    final creditPage = DefaultTabController(
      length: 2,
      child: Column(children: [
        Container(color: const Color(0xFF0B6E4F), child: const TabBar(labelColor: Colors.amberAccent, unselectedLabelColor: Colors.white70, tabs: [Tab(text: "🧮 ብድር ማስያ"), Tab(text: "💳 ብድር ጠይቅ")])),
        const Expanded(child: TabBarView(children: [LoanCalcView(), LoanApplyView()])),
      ]),
    );

    final pages = [const DashView(), historyPage, creditPage, isAdm ? const AdminPanel() : _profileView(u)];

    return Scaffold(
      backgroundColor: const Color(0xFF0D111C),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0D111C),
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text("መልሕቅ|MELHIK", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.amberAccent)),
        actions: [IconButton(icon: const Icon(Icons.logout, color: Colors.white70), onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginPage(am: true, onLang: _noop))))],
      ),
      body: pages.elementAt(idx),
      bottomNavigationBar: NavigationBar(
        backgroundColor: const Color(0xFF171D2D),
        indicatorColor: const Color(0xFF0B6E4F),
        selectedIndex: idx,
        onDestinationSelected: (i) => setState(() => idx = i),
        destinations: [
          const NavigationDestination(icon: Icon(Icons.home, color: Colors.white), label: "Home"),
          const NavigationDestination(icon: Icon(Icons.history, color: Colors.white), label: "History"),
          const NavigationDestination(icon: Icon(Icons.credit_score, color: Colors.white), label: "Credit"),
          NavigationDestination(icon: Icon(isAdm ? Icons.admin_panel_settings : Icons.person, color: Colors.white), label: isAdm ? "Admin" : "Profile"),
        ],
      ),
    );
  }

  Widget _profileView(Member u) {
    return ListView(padding: const EdgeInsets.all(16), children: [
      Card(color: const Color(0xFF171D2D), child: ListTile(title: Text("${u.name} ${u.fatherName}", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)), subtitle: Text("ID: ${u.memberId} | ${u.phone}\nFayda: ${u.faydaId}", style: const TextStyle(color: Colors.white70)))),
      const Card(color: Color(0xFF171D2D), child: ListTile(title: Text("ያግኙን (Contact)", style: TextStyle(color: Colors.amberAccent, fontWeight: FontWeight.bold)), subtitle: Text("ስልክ፦ +251920714309 / +251912720531", style: const TextStyle(color: Colors.white70)))),
    ]);
  }
}
void _noop() {}
// END_HOME
