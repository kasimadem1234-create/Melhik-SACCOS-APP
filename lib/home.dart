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

        // Statement & History + የአባሉ ሙሉ ስም፣ መለያ፣ ጾታና ዕድሜ
        final statementHistory = Container(
          color: const Color(0xFF0D111C),
          child: ListView(padding: const EdgeInsets.all(14), children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF0B6E4F), Color(0xFF1B4332)]), borderRadius: BorderRadius.circular(12)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text("${u.name} (${u.memberId})", style: const TextStyle(color: Color(0xFFD4AF37), fontWeight: FontWeight.bold, fontSize: 14)),
                Text("ጾታ: ${u.gender} | ዕድሜ: ${u.age} ዓመት", style: const TextStyle(color: Colors.white, fontSize: 12)),
              ]),
            ),
            const SizedBox(height: 10),
            _row("1. አጠቃላይ ቁጠባ (Savings)", "${u.regSav.toStringAsFixed(2)} ብር"),
            _row("2. የ5% የቁጠባ ወለድ (Interest)", "${u.savingsInterest5.toStringAsFixed(2)} ብር"),
            _row("3. አጠቃላይ ሼር / ዕጣ (Shares)", "${u.shares} ዕጣ (${u.shareValue.toStringAsFixed(0)} ብር)"),
            _row("4. የብድር አቅም (Capacity 3x)", "${u.loanCapacity.toStringAsFixed(0)} ብር"),
            _row("5. የተወሰደ ብድር (Loan Taken)", "${u.loanTaken.toStringAsFixed(2)} ብር"),
            _row("6. የተከፈለ ብድር (Loan Paid)", "${u.loanPaid.toStringAsFixed(2)} ብር"),
            _row("7. ቀሪ ብድር (Remaining 12%)", "${u.loanBal.toStringAsFixed(2)} ብር"),
            _row("8. የትርፍ ድርሻና ክፍፍል (Dividend)", "${u.dividendEarned.toStringAsFixed(2)} ብር"),
            const SizedBox(height: 10),
            const Text("📜 የግብይት ዝርዝር (Transactions)", style: TextStyle(color: Color(0xFFD4AF37), fontWeight: FontWeight.bold)),
            ...myTxs.map((t) => Card(color: const Color(0xFF171D2D), child: ListTile(dense: true, title: Text(t.type, style: const TextStyle(color: Colors.white)), subtitle: Text("Ref: ${t.refId}", style: const TextStyle(color: Colors.white60)), trailing: Text("${t.amount.toStringAsFixed(0)} (${t.status})", style: const TextStyle(color: Color(0xFFD4AF37)))))),
          ]),
        );

        // Profile (ጉርድ ፎቶ + ወደታች የተዘረዘረ ሙሉ መረጃ + የወራሽ ዝርዝር + 4 PDFs)
        final profilePage = Container(
          color: const Color(0xFF0D111C),
          child: ListView(padding: const EdgeInsets.all(14), children: [
            Card(color: const Color(0xFF171D2D), child: Padding(padding: const EdgeInsets.all(14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Center(child: CircleAvatar(radius: 40, backgroundColor: const Color(0xFF0B6E4F), backgroundImage: u.portraitPath.isNotEmpty ? FileImage(File(u.portraitPath)) : null, child: u.portraitPath.isEmpty ? const Icon(Icons.person, size: 40, color: Color(0xFFD4AF37)) : null)),
              const SizedBox(height: 10),
              const Text("📋 የአባሉ ሙሉ መረጃ (Member Profile)", style: TextStyle(color: Color(0xFFD4AF37), fontWeight: FontWeight.bold, fontSize: 15)),
              const Divider(color: Colors.white24),
              _pLine("የአባል መለያ ቁጥር", u.memberId),
              _pLine("የአባሉ ሙሉ ስም", u.name),
              _pLine("የትውልድ ዘመን", u.dob),
              _pLine("ዕድሜ", "${u.age} ዓመት"),
              _pLine("ጾታ", u.gender),
              _pLine("የጋብቻ ሁኔታ", u.maritalStatus),
              _pLine("የፋይዳ ቁጥር (FAN)", "${u.faydaId} ✅"),
              _pLine("ዜግነት", u.nationality),
              _pLine("ስልክ ቁጥር", u.phone),
              _pLine("አድራሻ", u.address),
              _pLine("የሥራ ሁኔታ / የገቢ ምንጭ", u.incomeSource),
              const Divider(color: Colors.white24),
              const Text("👨‍👩‍👧 የሕጋዊ ወራሽ ሙሉ መረጃ (Beneficiary)", style: TextStyle(color: Color(0xFFD4AF37), fontWeight: FontWeight.bold, fontSize: 14)),
              _pLine("የወራሽ ሙሉ ስም", u.kinName),
              _pLine("ዝምድና", u.kinRel),
              _pLine("የወራሽ የትውልድ ዘመንና ጾታ", "${u.kinDob} | ${u.kinGender}"),
              _pLine("የወራሽ FAN ቁጥር", u.kinFaydaId),
              _pLine("የወራሽ ስልክና አድራሻ", "${u.kinPhone} | ${u.kinAddress}"),
            ]))),
            const SizedBox(height: 10),
            const Text("📚 የማኅበሩ መተዳደሪያ ደንብና መመሪያዎች (PDF)", style: TextStyle(color: Color(0xFFD4AF37), fontWeight: FontWeight.bold)),
            ...AppStore.policySlots.map((slot) => Card(color: const Color(0xFF171D2D), child: ListTile(
              leading: const Icon(Icons.picture_as_pdf, color: Colors.redAccent),
              title: Text(slot["label"]!, style: const TextStyle(color: Colors.white, fontSize: 13)),
              subtitle: Text(slot["file"]!.isEmpty ? "ገና አልተጫነም" : "✅ ተጭኗል: ${slot["file"]}", style: const TextStyle(color: Colors.white60, fontSize: 11)),
            ))),
          ]),
        );

        final pages = [const DashView(), statementHistory, const LoanCombinedView(), isAdm ? const AdminPanel() : profilePage];

        return Scaffold(
          backgroundColor: const Color(0xFF0D111C),
          appBar: AppBar(
            backgroundColor: const Color(0xFF0B6E4F),
            foregroundColor: const Color(0xFFD4AF37),
            title: Row(children: [
              CircleAvatar(radius: 15, backgroundColor: Colors.white24, backgroundImage: u.portraitPath.isNotEmpty ? FileImage(File(u.portraitPath)) : null, child: u.portraitPath.isEmpty ? const Icon(Icons.person, size: 16, color: Color(0xFFD4AF37)) : null),
              const SizedBox(width: 8),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(u.name, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white)),
                Text("${u.memberId} | ${u.gender} | ${u.age} ዓመት", style: const TextStyle(fontSize: 10, color: Color(0xFFD4AF37))),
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
              const NavigationDestination(icon: Icon(Icons.receipt_long, color: Color(0xFFD4AF37)), label: "Statement"),
              NavigationDestination(icon: const Icon(Icons.credit_score, color: Color(0xFFD4AF37)), label: am ? "ብድር" : "Credit"),
              NavigationDestination(icon: Icon(isAdm ? Icons.admin_panel_settings : Icons.person, color: const Color(0xFFD4AF37)), label: isAdm ? "Admin" : "Profile"),
            ],
          ),
        );
      },
    );
  }

  Widget _pLine(String k, String v) => Padding(padding: const EdgeInsets.symmetric(vertical: 3), child: Text("• $k፦ $v", style: const TextStyle(color: Colors.white, fontSize: 12)));
  Widget _row(String l, String v) => Card(color: const Color(0xFF171D2D), child: ListTile(dense: true, title: Text(l, style: const TextStyle(color: Colors.white70, fontSize: 12)), trailing: Text(v, style: const TextStyle(color: Color(0xFFD4AF37), fontWeight: FontWeight.bold, fontSize: 12))));
}
void _noop() {}
// END_HOME
