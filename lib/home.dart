import 'dart:io';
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

        final statementHistory = Container(
          color: const Color(0xFF0D111C),
          child: ListView(padding: const EdgeInsets.all(14), children: [
            Text(am ? "📄 የአባል መግለጫ እና ታሪክ (Statement & History)" : "📄 Statement & History", style: const TextStyle(color: Color(0xFFD4AF37), fontWeight: FontWeight.bold, fontSize: 15)),
            const SizedBox(height: 8),
            _row(am ? "1. አጠቃላይ ቁጠባ" : "1. Total Savings", "${u.regSav.toStringAsFixed(2)} ብር"),
            _row(am ? "2. የ5% የቁጠባ ወለድ" : "2. 5% Savings Interest", "${u.savingsInterest5.toStringAsFixed(2)} ብር"),
            _row(am ? "3. አጠቃላይ ሼር / ዕጣ" : "3. Total Shares", "${u.shares} ዕጣ (${u.shareValue.toStringAsFixed(0)} ብር)"),
            _row(am ? "4. የብድር አቅም (3x)" : "4. Loan Capacity", "${u.loanCapacity.toStringAsFixed(0)} ብር"),
            _row(am ? "5. የተወሰደ ብድር" : "5. Loan Taken", "${u.loanTaken.toStringAsFixed(2)} ብር"),
            _row(am ? "6. የተከፈለ ብድር" : "6. Loan Paid", "${u.loanPaid.toStringAsFixed(2)} ብር"),
            _row(am ? "7. ቀሪ ብድር (12%)" : "7. Remaining Loan", "${u.loanBal.toStringAsFixed(2)} ብር"),
            _row(am ? "8. የትርፍ ድርሻና ክፍፍል" : "8. Dividend Share", "${u.dividendEarned.toStringAsFixed(2)} ብር"),
            const SizedBox(height: 10),
            Text(am ? "📜 የግብይት ዝርዝር (Transactions)" : "📜 Transactions", style: const TextStyle(color: Color(0xFFD4AF37), fontWeight: FontWeight.bold)),
            ...myTxs.map((t) => Card(color: const Color(0xFF171D2D), child: ListTile(dense: true, title: Text(t.type, style: const TextStyle(color: Colors.white)), subtitle: Text("Ref: ${t.refId}", style: const TextStyle(color: Colors.white60)), trailing: Text("${t.amount.toStringAsFixed(0)} (${t.status})", style: const TextStyle(color: Color(0xFFD4AF37)))))),
          ]),
        );

        final profilePage = Container(
          color: const Color(0xFF0D111C),
          child: ListView(padding: const EdgeInsets.all(14), children: [
            Card(color: const Color(0xFF171D2D), child: Padding(padding: const EdgeInsets.all(12), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                CircleAvatar(radius: 28, backgroundColor: const Color(0xFF0B6E4F), backgroundImage: u.photoPath.isNotEmpty ? FileImage(File(u.photoPath)) : null, child: u.photoPath.isEmpty ? const Icon(Icons.person, color: Color(0xFFD4AF37)) : null),
                const SizedBox(width: 10),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(u.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  Text("${u.memberId} | ${u.gender}", style: const TextStyle(color: Color(0xFFD4AF37), fontSize: 12)),
                ])),
              ]),
              const Divider(color: Colors.white24),
              Text("• FAN: ${u.faydaId} ✅", style: const TextStyle(color: Colors.greenAccent)),
              Text("• የትውልድ ቀን: ${u.dob} | ዜግነት: ${u.nationality}", style: const TextStyle(color: Colors.white70, fontSize: 12)),
              Text("• ስልክ: ${u.phone} | አድራሻ: ${u.address}", style: const TextStyle(color: Colors.white70, fontSize: 12)),
              Text("• ሕጋዊ ወራሽ: ${u.kinName} (${u.kinRel}) | FAN: ${u.kinFaydaId}", style: const TextStyle(color: Colors.amberAccent, fontSize: 12)),
            ]))),
            const SizedBox(height: 10),
            Text(am ? "📚 የማኅበሩ መተዳደሪያ ደንብና መመሪያዎች (PDF)" : "📚 Bylaws & Policies", style: const TextStyle(color: Color(0xFFD4AF37), fontWeight: FontWeight.bold)),
            ...AppStore.policies.map((doc) => Card(color: const Color(0xFF171D2D), child: ListTile(leading: const Icon(Icons.picture_as_pdf, color: Colors.redAccent), title: Text(doc.title, style: const TextStyle(color: Colors.white)), subtitle: Text(doc.filePath, style: const TextStyle(color: Colors.white54, fontSize: 10))))),
          ]),
        );

        final creditPage = DefaultTabController(length: 2, child: Column(children: [
          Container(color: const Color(0xFF0B6E4F), child: TabBar(labelColor: const Color(0xFFD4AF37), unselectedLabelColor: Colors.white70, tabs: [Tab(text: am ? "🧮 ብድር ማስያ" : "🧮 Calc"), Tab(text: am ? "💳 ብድር ማመልከቻ" : "💳 Apply")])),
          const Expanded(child: TabBarView(children: [LoanCalcView(), LoanApplyView()])),
        ]));

        final pages = [const DashView(), statementHistory, creditPage, isAdm ? const AdminPanel() : profilePage];

        return Scaffold(
          backgroundColor: const Color(0xFF0D111C),
          appBar: AppBar(
            backgroundColor: const Color(0xFF0B6E4F),
            foregroundColor: const Color(0xFFD4AF37),
            title: Row(children: [
              CircleAvatar(radius: 14, backgroundColor: Colors.white24, backgroundImage: u.photoPath.isNotEmpty ? FileImage(File(u.photoPath)) : null, child: u.photoPath.isEmpty ? const Icon(Icons.person, size: 15, color: Color(0xFFD4AF37)) : null),
              const SizedBox(width: 8),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(u.name, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white)),
                Text(u.memberId, style: const TextStyle(fontSize: 10, color: Color(0xFFD4AF37))),
              ])),
            ]),
            actions: [
              TextButton(onPressed: () => AppStore.isAmharic.value = !am, child: Text(am ? "EN" : "አማ", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
              IconButton(icon: const Icon(Icons.logout, size: 18), onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => LoginPage(am: am, onLang: _noop)))),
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
              NavigationDestination(icon: const Icon(Icons.receipt_long, color: Color(0xFFD4AF37)), label: "Statement"),
              NavigationDestination(icon: const Icon(Icons.credit_score, color: Color(0xFFD4AF37)), label: am ? "ብድር" : "Credit"),
              NavigationDestination(icon: Icon(isAdm ? Icons.admin_panel_settings : Icons.person, color: const Color(0xFFD4AF37)), label: isAdm ? "Admin" : "Profile"),
            ],
          ),
        );
      },
    );
  }

  Widget _row(String l, String v) => Card(color: const Color(0xFF171D2D), child: ListTile(dense: true, title: Text(l, style: const TextStyle(color: Colors.white70, fontSize: 12)), trailing: Text(v, style: const TextStyle(color: Color(0xFFD4AF37), fontWeight: FontWeight.bold, fontSize: 12))));
}
void _noop() {}
// END_HOME
