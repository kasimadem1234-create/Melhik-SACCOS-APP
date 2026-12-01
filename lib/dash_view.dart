import 'package:flutter/material.dart';
import 'store.dart';

class DashView extends StatefulWidget {
  const DashView({super.key});
  @override
  State<DashView> createState() => _DashViewState();
}

class _DashViewState extends State<DashView> {
  bool hide = false;
  String activeInline = ""; // Inline መክፈቻ (pay, org, alerts)
  String payType = "ወርሐዊ ቁጠባ (530 ብር)";
  final _amtCtrl = TextEditingController(text: "530");
  final _refCtrl = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final u = AppStore.currentUser!;
    double total = u.regSav + u.volSav;
    double maxLoan = (total * 3) > 100000 ? 100000 : (total * 3);

    return Container(
      color: const Color(0xFF0D111C), // Dark Navy Fintech Background
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text("ሰላም፣ ${u.name}!", style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
              Text(u.status == 'Pending' ? "⏳ ምዝገባዎ ማረጋገጫ ይጠብቃል" : "✅ የመልሕቅ SACCO ንቁ አባል", style: TextStyle(color: u.status == 'Pending' ? Colors.amber : Colors.greenAccent, fontSize: 11)),
            ]),
            ClipRRect(borderRadius: BorderRadius.circular(20), child: Image.asset('assets/logo.png', width: 38, height: 38, errorBuilder: (_, __, ___) => const Icon(Icons.anchor, color: Colors.amberAccent))),
          ]),
          const SizedBox(height: 16),

          // ዋና Gradient Card (Fintech Style)
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFF0B6E4F), Color(0xFF1B4332), Color(0xFF2D6A4F)], begin: Alignment.topLeft, end: Alignment.bottomRight),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [BoxShadow(color: const Color(0xFF0B6E4F).withOpacity(0.4), blurRadius: 15, offset: const Offset(0, 6))],
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Row(children: [
                  _badge(u.memberId),
                  const SizedBox(width: 6),
                  if (u.faydaVerified) _badge("Fayda Verified ✓"),
                ]),
                IconButton(icon: Icon(hide ? Icons.visibility_off : Icons.visibility, color: Colors.amberAccent, size: 20), onPressed: () => setState(() => hide = !hide)),
              ]),
              const SizedBox(height: 8),
              const Text("ጠቅላላ የቁጠባ ሂሳብ", style: TextStyle(color: Colors.white70, fontSize: 12)),
              Text(hide ? "ETB ••••••" : "ETB ${total.toStringAsFixed(2)}", style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text("ዕጣ/ሼር: ${u.shares} (${u.shares * 1000} ብር)", style: const TextStyle(color: Colors.amberAccent, fontSize: 12, fontWeight: FontWeight.bold)),
                Text("የብድር አቅም: ${maxLoan.toStringAsFixed(0)} ብር", style: const TextStyle(color: Colors.amberAccent, fontSize: 12, fontWeight: FontWeight.bold)),
              ]),
            ]),
          ),

          const SizedBox(height: 20),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            const Text("ፈጣን አገልግሎቶች (Quick Actions)", style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold)),
            if (activeInline.isNotEmpty)
              GestureDetector(onTap: () => setState(() => activeInline = ""), child: const Text("ዝጋ ✕", style: TextStyle(color: Colors.amberAccent, fontSize: 12, fontWeight: FontWeight.bold))),
          ]),
          const SizedBox(height: 12),

          // 6 Inline Quick Action Tiles
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 3,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 1.05,
            children: [
              _qTile(Icons.savings, "ቁጠባ ክፈል", () => _openPay("ወርሐዊ ቁጠባ (530 ብር)", "530")),
              _qTile(Icons.pie_chart, "ሼር ግዛ", () => _openPay("የዕጣ/ሼር ግዢ (1,000 ብር)", "1000")),
              _qTile(Icons.person_add, "መመዝገቢያ", () => _openPay("መነሻ ክፍያ (2,530 ብር)", "2530")),
              _qTile(Icons.payments, "ብድር መልስ", () => _openPay("የብድር መመለሻ", "1000")),
              _qTile(Icons.account_balance, "የማኅበሩ ካፒታል", () => setState(() => activeInline = activeInline == "org" ? "" : "org")),
              _qTile(Icons.notifications_active, "ማሳወቂያዎች", () => setState(() => activeInline = activeInline == "alerts" ? "" : "alerts")),
            ],
          ),

          // Inline የሚከፈት ፓነል (ገጹ ሳይቀየር እዚያው የሚሰራ)
          if (activeInline == "pay") _inlinePayCard(u),
          if (activeInline == "org") _inlineOrgCard(),
          if (activeInline == "alerts") _inlineAlertsCard(),
        ],
      ),
    );
  }

  void _openPay(String type, String defaultAmt) {
    setState(() {
      activeInline = "pay";
      payType = type;
      _amtCtrl.text = defaultAmt;
    });
  }

  Widget _badge(String txt) => Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4), decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(12)), child: Text(txt, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)));

  Widget _qTile(IconData icon, String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        decoration: BoxDecoration(color: const Color(0xFF171D2D), borderRadius: BorderRadius.circular(14), border: Border.all(color: Colors.white10)),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: const Color(0xFF0B6E4F).withOpacity(0.25), borderRadius: BorderRadius.circular(10)), child: Icon(icon, color: Colors.amberAccent, size: 22)),
          const SizedBox(height: 6),
          Text(label, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.w600)),
        ]),
      ),
    );
  }

  Widget _inlinePayCard(Member u) {
    return Container(
      margin: const EdgeInsets.only(top: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: const Color(0xFF171D2D), borderRadius: BorderRadius.circular(14), border: Border.all(color: Colors.amberAccent.withOpacity(0.5))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text("💸 $payType", style: const TextStyle(color: Colors.amberAccent, fontWeight: FontWeight.bold)),
        const Text("CBE: 1000XXXXXXXXX | Telebirr: +251920714309", style: const TextStyle(color: Colors.white60, fontSize: 11)),
        const SizedBox(height: 8),
        TextField(controller: _amtCtrl, style: const TextStyle(color: Colors.white), keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: "መጠን (ብር)", labelStyle: TextStyle(color: Colors.white70), enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.white24)))),
        const SizedBox(height: 8),
        TextField(controller: _refCtrl, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: "የደረሰኝ ቁጥር (FT... / TXN...)", labelStyle: TextStyle(color: Colors.white70), enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.white24)))),
        const SizedBox(height: 10),
        ElevatedButton(
          onPressed: () {
            final a = double.tryParse(_amtCtrl.text) ?? 0;
            if (a > 0 && _refCtrl.text.isNotEmpty) {
              setState(() { AppStore.txs.add(TxItem(u.name, u.phone, payType, a, "Telebirr/CBE", _refCtrl.text.trim())); _refCtrl.clear(); activeInline = ""; });
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("✅ ደረሰኝዎ ለአድሚን ተልኳል!")));
            }
          },
          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0B6E4F), foregroundColor: Colors.white),
          child: const Text("ደረሰኝ ላክ (Submit)"),
        ),
      ]),
    );
  }

  Widget _inlineOrgCard() {
    return Container(
      margin: const EdgeInsets.only(top: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: const Color(0xFF171D2D), borderRadius: BorderRadius.circular(14), border: Border.all(color: Colors.greenAccent.withOpacity(0.4))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text("🏛 የመልሕቅ SACCO አጠቃላይ ካፒታል", style: TextStyle(color: Colors.amberAccent, fontWeight: FontWeight.bold)),
        const Divider(color: Colors.white12),
        Text("• ጠቅላላ አባላት፦ ${AppStore.totalOrgMembers}+ አባላት", style: const TextStyle(color: Colors.white, fontSize: 12)),
        Text("• ጠቅላላ ካፒታል፦ ${AppStore.totalOrgCapital.toStringAsFixed(0)} ብር", style: const TextStyle(color: Colors.white, fontSize: 12)),
        Text("• ጠቅላላ ቁጠባ፦ ${AppStore.totalOrgSavings.toStringAsFixed(0)} ብር", style: const TextStyle(color: Colors.white, fontSize: 12)),
        Text("• የተሰራጨ ብድር፦ ${AppStore.totalOrgLoans.toStringAsFixed(0)} ብር", style: const TextStyle(color: Colors.white, fontSize: 12)),
      ]),
    );
  }

  Widget _inlineAlertsCard() {
    return Container(
      margin: const EdgeInsets.only(top: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: const Color(0xFF171D2D), borderRadius: BorderRadius.circular(14)),
child: const Text("🔔 ማሳወቂያ፦ ወርሐዊ ቁጠባዎን በየወሩ እስከ 10ኛው ቀን ድረስ በመፈጸም የብድር ብቁነትዎን ያረጋግጡ።", style: TextStyle(color: Colors.white70, fontSize: 12)),
);
}
}
// END_DASH
