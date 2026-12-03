import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'store.dart';

class DashView extends StatefulWidget {
  const DashView({super.key});
  @override
  State<DashView> createState() => _DashViewState();
}

class _DashViewState extends State<DashView> {
  bool hide = false;
  String activeInline = "";
  String category = "መደበኛ ቁጠባ";
  final _amtCtrl = TextEditingController();
  final _refCtrl = TextEditingController();
  String pickedImgPath = "";
  String payErr = "";

  Future<void> _pickReceipt() async {
    final img = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (img != null) setState(() => pickedImgPath = img.path);
  }

  @override
  Widget build(BuildContext context) {
    final u = AppStore.currentUser!;
    double total = u.regSav;
    double maxLoan = u.loanCapacity;

    return Container(
      color: const Color(0xFF0D111C),
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text("ሰላም፣ ${u.name}!", style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
              Text("${u.memberId} | ጾታ: ${u.gender} | ዕድሜ: ${u.age} ዓመት", style: const TextStyle(color: Color(0xFFD4AF37), fontSize: 11, fontWeight: FontWeight.bold)),
            ])),
            ClipRRect(borderRadius: BorderRadius.circular(20), child: Image.asset('assets/logo.png', width: 38, height: 38, errorBuilder: (_, __, ___) => const Icon(Icons.anchor, color: Color(0xFFD4AF37)))),
          ]),
          const SizedBox(height: 14),

          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFF0B6E4F), Color(0xFF1B4332)]),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Row(children: [_badge(u.memberId), const SizedBox(width: 6), if (u.faydaVerified) _badge("Fayda ✓")]),
                IconButton(icon: Icon(hide ? Icons.visibility_off : Icons.visibility, color: const Color(0xFFD4AF37), size: 20), onPressed: () => setState(() => hide = !hide)),
              ]),
              const Text("መደበኛ የቁጠባ ሂሳብ (Regular Savings)", style: TextStyle(color: Colors.white70, fontSize: 12)),
              Text(hide ? "ETB ••••••" : "ETB ${total.toStringAsFixed(2)}", style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold)),
              const Divider(color: Colors.white24, height: 18),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text("ዕጣ/ሼር: ${u.shares} (${u.shares * 1000} ብር)", style: const TextStyle(color: Color(0xFFD4AF37), fontSize: 12, fontWeight: FontWeight.bold)),
                Text("የብድር አቅም: ${maxLoan.toStringAsFixed(0)} ብር", style: const TextStyle(color: Color(0xFFD4AF37), fontSize: 12, fontWeight: FontWeight.bold)),
              ]),
            ]),
          ),

          const SizedBox(height: 18),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            const Text("ፈጣን አገልግሎቶች", style: TextStyle(color: Color(0xFFD4AF37), fontSize: 15, fontWeight: FontWeight.bold)),
            if (activeInline.isNotEmpty) GestureDetector(onTap: () => setState(() => activeInline = ""), child: const Text("ዝጋ ✕", style: TextStyle(color: Colors.amberAccent, fontSize: 12))),
          ]),
          const SizedBox(height: 10),

          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 3,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 1.05,
            children: [
              _qTile(Icons.savings, "ቁጠባ ክፈል", () => _openPay("መደበኛ ቁጠባ")),
              _qTile(Icons.pie_chart, "ሼር ግዛ", () => _openPay("የዕጣ/ሼር ግዢ")),
              _qTile(Icons.person_add, "መመዝገቢያ ክፈል", () => _openPay("የመመዝገቢያ ክፍያ")),
              _qTile(Icons.payments, "ብድር መልስ", () => _openPay("የብድር መመለሻ")),
              _qTile(Icons.account_balance, "የማኅበሩ ካፒታል", () => setState(() => activeInline = activeInline == "org" ? "" : "org")),
              _qTile(Icons.info_outline, "መመሪያና ያግኙን", () => setState(() => activeInline = activeInline == "info" ? "" : "info")),
            ],
          ),

          if (activeInline == "pay") _inlinePayCard(u),
          if (activeInline == "org") _inlineOrgCard(),
          if (activeInline == "info") _inlineInfoCard(),
        ],
      ),
    );
  }

  void _openPay(String cat) {
    setState(() {
      activeInline = "pay";
      category = cat;
      _amtCtrl.clear();
      pickedImgPath = "";
      payErr = "";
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
          Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: const Color(0xFF0B6E4F).withOpacity(0.3), borderRadius: BorderRadius.circular(10)), child: Icon(icon, color: const Color(0xFFD4AF37), size: 22)),
          const SizedBox(height: 6),
          Text(label, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600)),
        ]),
      ),
    );
  }

  Widget _inlinePayCard(Member u) {
    bool isSavings = category == "መደበኛ ቁጠባ";
    double entered = double.tryParse(_amtCtrl.text) ?? 0;

    return Container(
      margin: const EdgeInsets.only(top: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: const Color(0xFF171D2D), borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFFD4AF37))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text("💸 $category", style: const TextStyle(color: Color(0xFFD4AF37), fontWeight: FontWeight.bold, fontSize: 15)),
        const Text("CBE: 1000XXXXXXXXX | Telebirr: +251920714309", style: TextStyle(color: Colors.white60, fontSize: 11)),
        const SizedBox(height: 10),
        TextField(
          controller: _amtCtrl,
          style: const TextStyle(color: Colors.white),
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          onChanged: (_) => setState(() => payErr = ""),
          decoration: InputDecoration(
            labelText: isSavings ? "የመደበኛ ቁጠባ መጠን (500 - 10,000 ብር)" : "የክፍያ መጠን (ብር)",
            labelStyle: const TextStyle(color: Colors.white70),
            enabledBorder: const OutlineInputBorder(borderSide: BorderSide(color: Colors.white24)),
          ),
        ),
        if (isSavings && entered > 0)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text("ℹ️ የቁጠባ ሂሳብ: ${entered.toStringAsFixed(0)} ብር + 30 ብር የሥራ ማስኬጃ = ጠቅላላ የሚከፈል ${(entered + 30).toStringAsFixed(0)} ብር (30 ብሩ ቁጠባ ላይ አይታሰብም)", style: const TextStyle(color: Colors.amberAccent, fontSize: 11)),
          ),
        const SizedBox(height: 8),
        TextField(controller: _refCtrl, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: "የደረሰኝ ቁጥር (FT... / TXN...)", labelStyle: TextStyle(color: Colors.white70), enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.white24)))),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: _pickReceipt,
          icon: const Icon(Icons.image, color: Color(0xFFD4AF37)),
          label: Text(pickedImgPath.isEmpty ? "የክፍያ ደረሰኝ ስክሪንሾት አያይዝ" : "✅ ስክሪንሾት ተያይዟል", style: const TextStyle(color: Color(0xFFD4AF37), fontSize: 12)),
        ),
        if (pickedImgPath.isNotEmpty)
          Padding(padding: const EdgeInsets.only(top: 6), child: ClipRRect(borderRadius: BorderRadius.circular(8), child: Image.file(File(pickedImgPath), height: 100, fit: BoxFit.cover))),
        if (payErr.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 6), child: Text(payErr, style: const TextStyle(color: Colors.redAccent, fontSize: 12))),
        const SizedBox(height: 10),
        ElevatedButton(
          onPressed: () {
            if (isSavings && (entered < 500 || entered > 10000)) {
              setState(() => payErr = "መደበኛ ቁጠባ ከ500 እስከ 10,000 ብር መሆን አለበት!");
              return;
            }
            if (entered > 0 && _refCtrl.text.isNotEmpty) {
              setState(() {
                AppStore.txs.add(TxItem(
                  memberName: u.name, phone: u.phone, category: category,
                  savingAmount: entered, serviceFee: isSavings ? 30 : 0,
                  refId: _refCtrl.text.trim(), screenshotPath: pickedImgPath,
                ));
                _refCtrl.clear(); pickedImgPath = ""; activeInline = "";
              });
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("✅ ደረሰኝዎ እና ስክሪንሾቱ ለአድሚን ተልኳል!")));
            }
          },
style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0B6E4F), foregroundColor: const Color(0xFFD4AF37)),
child: const Text("ደረሰኝ ላክ (Submit)", style: TextStyle(fontWeight: FontWeight.bold)),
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
const Text("🏛 የመልሕቅ SACCO አጠቃላይ ካፒታል (Auto-Linked)", style: TextStyle(color: Color(0xFFD4AF37), fontWeight: FontWeight.bold)),
const Divider(color: Colors.white12),
Text("• ንቁ አባላት ብዛት፦ ${AppStore.activeMembersCount} አባላት", style: const TextStyle(color: Colors.white, fontSize: 12)),
Text("• ጠቅላላ ካፒታል፦ ${AppStore.linkedTotalCapital.toStringAsFixed(2)} ብር", style: const TextStyle(color: Colors.white, fontSize: 12)),
Text("• ጠቅላላ ቁጠባ፦ ${AppStore.linkedTotalSavings.toStringAsFixed(2)} ብር", style: const TextStyle(color: Colors.white, fontSize: 12)),
Text("• የተሰራጨ ቀሪ ብድር፦ ${AppStore.linkedTotalLoans.toStringAsFixed(2)} ብር", style: const TextStyle(color: Colors.white, fontSize: 12)),
]),
);
}
Widget _inlineInfoCard() {
return Container(
margin: const EdgeInsets.only(top: 14),
padding: const EdgeInsets.all(14),
decoration: BoxDecoration(color: const Color(0xFF171D2D), borderRadius: BorderRadius.circular(14)),
child: const Text("📞 ያግኙን፦ +251920714309 / +251912720531\n• የብድር ወለድ፦ 12% Reducing Balance | የቁጠባ ወለድ፦ 5%", style: TextStyle(color: Colors.white70, fontSize: 12)),
);
}
}
// END_DASH
