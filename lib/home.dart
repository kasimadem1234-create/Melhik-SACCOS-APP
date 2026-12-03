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
    return ValueListenableBuilder<bool>(
      valueListenable: AppStore.isAmharic,
      builder: (_, am, __) {
        final isAdm = AppStore.isAdmin();
        final u = AppStore.currentUser!;
        final myTxs = AppStore.txs.where((t) => t.phone == u.phone).toList();

        final historyPage = Container(
          color: const Color(0xFF0D111C),
          child: ListView(padding: const EdgeInsets.all(16), children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF0B6E4F), Color(0xFF1B4332)]), borderRadius: BorderRadius.circular(14)),
              child: Row(children: [
                const Icon(Icons.bar_chart_rounded, color: Color(0xFFD4AF37), size: 36),
                const SizedBox(width: 12),
                Expanded(child: Text(am ? "የቁጠባ፣ የዕጣ እና የብድር እንቅስቃሴ ታሪክ" : "Savings, Shares & Loan Activity", style: const TextStyle(color: Color(0xFFD4AF37), fontWeight: FontWeight.bold, fontSize: 15))),
              ]),
            ),
            const SizedBox(height: 12),
            if (myTxs.isEmpty) Text(am ? "እስካሁን ምንም ግብይት አልተመዘገበም።" : "No transactions yet.", style: const TextStyle(color: Colors.white54)),
            ...myTxs.map((t) => Card(color: const Color(0xFF171D2D), child: ListTile(
              leading: const CircleAvatar(backgroundColor: Color(0xFF0B6E4F), child: Icon(Icons.receipt_long, color: Color(0xFFD4AF37), size: 18)),
              title: Text(t.type, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
              subtitle: Text("Ref: ${t.refId}", style: const TextStyle(color: Colors.white60, fontSize: 11)),
              trailing: Text("ETB ${t.amount.toStringAsFixed(0)} (${t.status})", style: TextStyle(color: t.status == 'Approved' ? Colors.greenAccent : const Color(0xFFD4AF37), fontWeight: FontWeight.bold, fontSize: 11)),
            ))),
          ]),
        );

        final creditPage = DefaultTabController(
          length: 2,
          child: Column(children: [
            Container(color: const Color(0xFF0B6E4F), child: TabBar(labelColor: const Color(0xFFD4AF37), unselectedLabelColor: Colors.white70, indicatorColor: const Color(0xFFD4AF37), tabs: [Tab(text: am ? "🧮 ብድር ማስያ" : "🧮 Calculator"), Tab(text: am ? "💳 ብድር ማመልከቻ" : "💳 Apply Loan")])),
            const Expanded(child: TabBarView(children: [LoanCalcView(), LoanApplyView()])),
          ]),
        );

        final pages = [const DashView(), historyPage, creditPage, isAdm ? const AdminPanel() : _memberStatementAndFile(u, am)];

        return Scaffold(
          backgroundColor: const Color(0xFF0D111C),
          appBar: AppBar(
            backgroundColor: const Color(0xFF0B6E4F),
            foregroundColor: const Color(0xFFD4AF37),
            title: const Text("መልሕቅ|MELHIK", style: TextStyle(fontWeight: FontWeight.bold)),
            actions: [
              TextButton.icon(
                onPressed: () => AppStore.isAmharic.value = !am,
                icon: const Icon(Icons.language, color: Color(0xFFD4AF37), size: 18),
                label: Text(am ? "EN" : "አማ", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
              IconButton(icon: const Icon(Icons.logout, color: Color(0xFFD4AF37)), onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => LoginPage(am: am, onLang: _noop)))),
            ],
          ),
          body: pages.elementAt(idx),
          bottomNavigationBar: NavigationBar(
            backgroundColor: const Color(0xFF171D2D),
            indicatorColor: const Color(0xFF0B6E4F),
            selectedIndex: idx,
            onDestinationSelected: (i) => setState(() => idx = i),
            destinations: [
              NavigationDestination(icon: const Icon(Icons.home, color: Color(0xFFD4AF37)), label: am ? "ዋና ገጽ" : "Home"),
              NavigationDestination(icon: const Icon(Icons.history, color: Color(0xFFD4AF37)), label: am ? "ታሪክ" : "History"),
              NavigationDestination(icon: const Icon(Icons.credit_score, color: Color(0xFFD4AF37)), label: am ? "ብድር" : "Credit"),
              NavigationDestination(icon: Icon(isAdm ? Icons.admin_panel_settings : Icons.folder_shared, color: const Color(0xFFD4AF37)), label: isAdm ? (am ? "አድሚን" : "Admin") : (am ? "መግለጫዬ" : "Statement")),
            ],
          ),
        );
      },
    );
  }

  // ከExcel Member Statement እና Member Registry የተወሰደ ሙሉ መግለጫ (5% የቁጠባ ወለድ)
  Widget _memberStatementAndFile(Member u, bool am) {
    return ListView(padding: const EdgeInsets.all(16), children: [
      Card(color: const Color(0xFF171D2D), child: Padding(padding: const EdgeInsets.all(14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(am ? "📄 የአባል የሂሳብ መግለጫ (Member Statement)" : "📄 Member Statement", style: const TextStyle(color: Color(0xFFD4AF37), fontWeight: FontWeight.bold, fontSize: 15)),
        const Divider(color: Colors.white24),
        Text("• የአባል መለያ (Member ID): ${u.memberId}", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        Text("• ሙሉ ስም: ${u.name} (${u.gender})", style: const TextStyle(color: Colors.white70)),
        Text("• ፋይዳ (FIN): ${u.faydaId} ✅", style: const TextStyle(color: Colors.greenAccent)),
        Text("• የአባልነት ዓመት: ${u.ecYear}", style: const TextStyle(color: Colors.white70)),
        const Divider(color: Colors.white24),
        Text("• ጠቅላላ ተቀማጭ (Deposits): ${u.regSav.toStringAsFixed(2)} ብር", style: const TextStyle(color: Colors.white)),
        Text("• የቁጠባ ወለድ (5% Interest): ${u.savingsInterest5.toStringAsFixed(2)} ብር", style: const TextStyle(color: Colors.greenAccent)),
        Text("• ቁጠባ + ወለድ (Closing Balance): ${u.totalWithInterest.toStringAsFixed(2)} ብር", style: const TextStyle(color: Color(0xFFD4AF37), fontWeight: FontWeight.bold)),
        const Divider(color: Colors.white24),
        Text("• የተገዛ ዕጣ ብዛት: ${u.shares} ዕጣ (${u.shareValue.toStringAsFixed(0)} ብር)", style: const TextStyle(color: Color(0xFFD4AF37))),
        Text("• የብድር ዋና ገንዘብ (Loan Principal): ${u.loanBal.toStringAsFixed(2)} ብር (12%)", style: const TextStyle(color: Colors.amberAccent)),
      ]))),
    ]);
  }
}
void _noop() {}
// END_HOME
