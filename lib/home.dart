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
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF0B6E4F), Color(0xFF1B4332)]), borderRadius: BorderRadius.circular(12)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(u.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
                Text("${u.memberId} | ጾታ: ${u.gender} | ዕድሜ: ${u.age} ዓመት", style: const TextStyle(color: Color(0xFFD4AF37), fontSize: 12, fontWeight: FontWeight.bold)),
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
            const Text("📜 የግብይት መዝገብ (Transactions)", style: TextStyle(color: Color(0xFFD4AF37), fontWeight: FontWeight.bold)),
            ...myTxs.map((t) => Card(color: const Color(0xFF171D2D), child: ListTile(dense: true, title: Text(t.type, style: const TextStyle(color: Colors.white)), subtitle: Text("Ref: ${t.refId}", style: const TextStyle(color: Colors.white60)), trailing: Text("${t.amount.toStringAsFixed(0)} (${t.status})", style: const TextStyle(color: Color(0xFFD4AF37)))))),
          ]),
        );

        final profilePage = Container(
          color: const Color(0xFF0D111C),
          child: ListView(padding: const EdgeInsets.all(14), children: [
            Card(color: const Color(0xFF171D2D), child: Padding(padding: const EdgeInsets.all(14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Center(child: CircleAvatar(radius: 42, backgroundColor: const Color(0xFF0B6E4F), backgroundImage: u.passportPhoto.isNotEmpty ? FileImage(File(u.passportPhoto)) : null, child: u.passportPhoto.isEmpty ? const Icon(Icons.person, size: 42, color: Color(0xFFD4AF37)) : null)),
              const SizedBox(height: 10),
              const Text("👤 የአባሉ ሙሉ መረጃ (Member Details)", style: TextStyle(color: Color(0xFFD4AF37), fontWeight: FontWeight.bold, fontSize: 15)),
              const Divider(color: Colors.white24),
              _pLine("የአባሉ ሙሉ ስም", u.name),
              _pLine("የአባልነት መለያ ቁጥር", u.memberId),
              _pLine("የትውልድ ዘመን (DOB)", u.dob),
              _pLine("ዕድሜ (Age)", "${u.age} ዓመት"),
              _pLine("ጾታ (Gender)", u.gender),
              _pLine("ዜግነት (Nationality)", u.nationality),
              _pLine("የፋይዳ መለያ (FAN)", "${u.faydaId} ✅"),
              _pLine("ስልክ ቁጥር (Phone)", u.phone),
              _pLine("አድራሻ (Address)", u.address),
              _pLine("የሥራ ሁኔታ / የገቢ ምንጭ", u.jobSector),
              const Divider(color: Colors.white24),
              const Text("👥 የሕጋዊ ወራሽ ሙሉ መረጃ (Beneficiary)", style: TextStyle(color: Color(0xFFD4AF37), fontWeight: FontWeight.bold, fontSize: 14)),
              _pLine("የወራሽ ሙሉ ስም", u.kinName),
              _pLine("ዝምድና (Relationship)", u.kinRel),
              _pLine("የትውልድ ዘመን / ዕድሜ", "${u.kinDob} (${u.kinAge} ዓመት)"),
              _pLine("ጾታ (Gender)", u.kinGender),
              _pLine("የወራሽ ፋይዳ (FAN)", u.kinFaydaId),
              _pLine("ስልክ ቁጥር", u.kinPhone),
            ]))),
            const SizedBox(height: 10),
            const Text("📚 የማኅበሩ መተዳደሪያ ደንብ እና መመሪያዎች (PDF)", style: TextStyle(color: Color(0xFFD4AF37), fontWeight: FontWeight.bold)),
            _docTile("መተዳደሪያ ደንብ (Bylaw)", AppStore.bylawPdf),
            _docTile("መመሪያ 1 (Policy 1)", AppStore.policy1Pdf),
            _docTile("መመሪያ 2 (Policy 2)", AppStore.policy2Pdf),
            _docTile("መመሪያ 3 (Policy 3)", AppStore.policy3Pdf),
          ]),
        );

        final pages = [const DashView(), statementHistory, const LoanCombinedView(), isAdm ? const AdminPanel() : profilePage];

        return Scaffold(
          backgroundColor: const Color(0xFF0D111C),
          appBar: AppBar(
            backgroundColor: const Color(0xFF0B6E4F),
            foregroundColor: const Color(0xFFD4AF37),
            title: Row(children: [
              CircleAvatar(radius: 15, backgroundColor: Colors.white24, backgroundImage: u.passportPhoto.isNotEmpty ? FileImage(File(u.passportPhoto)) : null, child: u.passportPhoto.isEmpty ? const Icon(Icons.person, size: 16, color: Color(0xFFD4AF37)) : null),
              const SizedBox(width: 8),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(u.name, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white)),
                Text("${u.memberId} | ${u.gender} | ${u.age} ዓመት", style: const TextStyle(fontSize: 9, color: Color(0xFFD4AF37))),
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

  Widget _pLine(String k, String v) => Padding(padding: const EdgeInsets.symmetric(vertical: 3), child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text("$k፦", style: const TextStyle(color: Colors.white60, fontSize: 12)), Flexible(child: Text(v.isEmpty ? "-" : v, textAlign: TextAlign.right, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)))]));
  Widget _docTile(String title, String file) => Card(color: const Color(0xFF171D2D), child: ListTile(dense: true, leading: const Icon(Icons.picture_as_pdf, color: Colors.redAccent), title: Text(title, style: const TextStyle(color: Colors.white, fontSize: 13)), subtitle: Text(file.isEmpty ? "ገና አልተጫነም" : file, style: const TextStyle(color: Colors.white54, fontSize: 11))));
  Widget _row(String l, String v) => Card(color: const Color(0xFF171D2D), child: ListTile(dense: true, title: Text(l, style: const TextStyle(color: Colors.white70, fontSize: 12)), trailing: Text(v, style: const TextStyle(color: Color(0xFFD4AF37), fontWeight: FontWeight.bold, fontSize: 12))));
}
void _noop() {}
// END_HOME
