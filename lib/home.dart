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

        // ታሪክ ገጽ (የአባሉ መለያ ቁጥር፣ ስም እና ሁሉም የሂሳብ ክፍፍሎች)
        final historyPage = Container(
          color: const Color(0xFF0D111C),
          child: ListView(padding: const EdgeInsets.all(16), children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF0B6E4F), Color(0xFF1B4332)]), borderRadius: BorderRadius.circular(14)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text("${u.memberId} — ${u.name}", style: const TextStyle(color: Color(0xFFD4AF37), fontWeight: FontWeight.bold, fontSize: 16)),
                Text(am ? "የአባሉ የተሟላ የፋይናንስ ታሪክ እና ክፍፍል" : "Member Complete Financial Breakdown", style: const TextStyle(color: Colors.white70, fontSize: 12)),
              ]),
            ),
            const SizedBox(height: 12),
            _statRow(am ? "1. አጠቃላይ ቁጠባ (Total Savings)" : "1. Total Savings", "${u.regSav.toStringAsFixed(2)} ብር"),
            _statRow(am ? "2. የቁጠባ ወለድ (5% Interest)" : "2. Savings Interest (5%)", "${u.savingsInterest5.toStringAsFixed(2)} ብር"),
            _statRow(am ? "3. አጠቃላይ ሼር / ዕጣ (Shares)" : "3. Total Shares", "${u.shares} ዕጣ (${u.shareValue.toStringAsFixed(0)} ብር)"),
            _statRow(am ? "4. የብድር አቅም (Loan Capacity 3x)" : "4. Loan Capacity", "${u.loanCapacity.toStringAsFixed(0)} ብር"),
            _statRow(am ? "5. የተወሰደ ብድር (Loan Taken)" : "5. Loan Taken", "${u.loanTaken.toStringAsFixed(2)} ብር"),
            _statRow(am ? "6. የተከፈለ ብድር (Loan Repaid)" : "6. Loan Repaid", "${u.loanPaid.toStringAsFixed(2)} ብር"),
            _statRow(am ? "7. ቀሪ ብድር (Remaining Loan)" : "7. Remaining Loan", "${u.loanBal.toStringAsFixed(2)} ብር"),
            _statRow(am ? "8. የትርፍ ድርሻና ክፍፍል (Dividend)" : "8. Dividend Share", "${u.dividendEarned.toStringAsFixed(2)} ብር"),
            const SizedBox(height: 14),
            Text(am ? "📜 የግብይት መዝገብ (Transactions)" : "📜 Transactions", style: const TextStyle(color: Color(0xFFD4AF37), fontWeight: FontWeight.bold)),
            ...myTxs.map((t) => Card(color: const Color(0xFF171D2D), child: ListTile(
              title: Text(t.type, style: const TextStyle(color: Colors.white, fontSize: 13)),
              subtitle: Text("Ref: ${t.refId}", style: const TextStyle(color: Colors.white60, fontSize: 11)),
              trailing: Text("ETB ${t.amount.toStringAsFixed(0)} (${t.status})", style: const TextStyle(color: Color(0xFFD4AF37), fontSize: 11)),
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

        final pages = [const DashView(), historyPage, creditPage, isAdm ? const AdminPanel() : _memberStatement(u, am)];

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
              NavigationDestination(icon: Icon(isAdm ? Icons.admin_panel_settings : Icons.receipt_long, color: const Color(0xFFD4AF37)), label: isAdm ? (am ? "አድሚን" : "Admin") : "Statement"),
            ],
          ),
        );
      },
    );
  }

  Widget _statRow(String label, String val) => Card(color: const Color(0xFF171D2D), child: ListTile(dense: true, title: Text(label, style: const TextStyle(color: Colors.white70, fontSize: 13)), trailing: Text(val, style: const TextStyle(color: Color(0xFFD4AF37), fontWeight: FontWeight.bold, fontSize: 13))));

  Widget _memberStatement(Member u, bool am) {
    return ListView(padding: const EdgeInsets.all(16), children: [
      Card(color: const Color(0xFF171D2D), child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(am ? "📄 MEMBER STATEMENT (የአባል መግለጫ)" : "📄 MEMBER STATEMENT", style: const TextStyle(color: Color(0xFFD4AF37), fontWeight: FontWeight.bold, fontSize: 16)),
        const Divider(color: Colors.white24),
        Text("• Member ID: ${u.memberId}", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        Text("• Member Name: ${u.name}", style: const TextStyle(color: Colors.white)),
        Text("• Fayda (FIN): ${u.faydaId} ✅", style: const TextStyle(color: Colors.greenAccent)),
        const Divider(color: Colors.white24),
        Text("• Deposits (ቁጠባ): ${u.regSav.toStringAsFixed(2)} ብር", style: const TextStyle(color: Colors.white)),
        Text("• Savings Interest (5%): ${u.savingsInterest5.toStringAsFixed(2)} ብር", style: const TextStyle(color: Colors.greenAccent)),
        Text("• Closing Balance: ${u.totalWithInterest.toStringAsFixed(2)} ብር", style: const TextStyle(color: Color(0xFFD4AF37), fontWeight: FontWeight.bold)),
        const Divider(color: Colors.white24),
        Text("• Shares (ዕጣ): ${u.shares} (${u.shareValue.toStringAsFixed(0)} ብር)", style: const TextStyle(color: Colors.white)),
        Text("• Dividend (የትርፍ ድርሻ): ${u.dividendEarned.toStringAsFixed(2)} ብር", style: const TextStyle(color: Colors.greenAccent)),
        Text("• Loan Principal (የተወሰደ ብድር): ${u.loanTaken.toStringAsFixed(2)} ብር", style: const TextStyle(color: Colors.white)),
        Text("• Loan Paid (የተከፈለ ብድር): ${u.loanPaid.toStringAsFixed(2)} ብር", style: const TextStyle(color: Colors.white)),
        Text("• Loan Balance (ቀሪ ብድር - 12%): ${u.loanBal.toStringAsFixed(2)} ብር", style: const TextStyle(color: Colors.amberAccent, fontWeight: FontWeight.bold)),
      ]))),
    ]);
  }
}
void _noop() {}
// END_HOME
