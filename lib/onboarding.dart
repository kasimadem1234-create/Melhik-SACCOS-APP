import 'package:flutter/material.dart';
import 'login.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});
  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final _ctrl = PageController();
  int page = 0;
  bool am = true;

  @override
  Widget build(BuildContext context) {
    final slides = [
      {
        "icon": Icons.savings_rounded,
        "title": am ? "ዘመናዊ የቁጠባ ባህል ይገንቡ" : "Build a Smart Saving Habit",
        "desc": am ? "በየወሩ ከ500 እስከ 10,000 ብር በመቆጠብ የነገ ዕረፍትዎን ዛሬ ያረጋግጡ።" : "Save 500 to 10,000 ETB monthly and secure your future.",
      },
      {
        "icon": Icons.account_balance_rounded,
        "title": am ? "ዝቅተኛ ወለድ ያለው ፈጣን ብድር" : "Fast Loans at 12% Reducing Rate",
        "desc": am ? "ለ6 ወር የቆጠቡትን 3 እጥፍ እስከ 100,000 ብር በ12% ቀሪ ሒሳብ ወለድ ብቻ ይበደሩ።" : "Borrow up to 3x your savings (up to 100,000 ETB).",
      },
      {
        "icon": Icons.qr_code_scanner_rounded,
        "title": am ? "ክፍያዎችን በሰከንዶች ይፈጽሙ" : "Pay & Track Within Seconds",
        "desc": am ? "በቴሌብር እና በንግድ ባንክ (CBE) ቁጠባዎን እና ብድርዎን በቀላሉ ይከታተሉ።" : "Manage savings, shares, and loans anytime anywhere.",
      },
    ];

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.topRight,
              child: TextButton.icon(
                onPressed: () => setState(() => am = !am),
                icon: const Icon(Icons.language, color: Color(0xFF0B6E4F)),
                label: Text(am ? "English" : "አማርኛ", style: const TextStyle(color: Color(0xFF0B6E4F), fontWeight: FontWeight.bold)),
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _ctrl,
                onPageChanged: (i) => setState(() => page = i),
                itemCount: slides.length,
                itemBuilder: (_, i) => Padding(
                  padding: const EdgeInsets.all(28),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircleAvatar(radius: 65, backgroundColor: const Color(0xFFE8F5E9), child: Icon(slides[i]["icon"] as IconData, size: 70, color: const Color(0xFF0B6E4F))),
                      const SizedBox(height: 32),
                      Text(slides[i]["title"] as String, textAlign: TextAlign.center, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF1B263B))),
                      const SizedBox(height: 12),
                      Text(slides[i]["desc"] as String, textAlign: TextAlign.center, style: TextStyle(fontSize: 14, color: Colors.grey.shade600, height: 1.5)),
                    ],
                  ),
                ),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(3, (i) => Container(
                margin: const EdgeInsets.symmetric(horizontal: 4),
                width: page == i ? 20 : 8, height: 8,
                decoration: BoxDecoration(color: page == i ? const Color(0xFFD4AF37) : Colors.grey.shade300, borderRadius: BorderRadius.circular(4)),
              )),
            ),
            const SizedBox(height: 24),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    if (page < 2) _ctrl.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.ease);
                    else Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => LoginPage(am: am, onLang: () {})));
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0B6E4F), foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 15), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                  child: Text(page == 2 ? (am ? "ይጀምሩ (Get Started)" : "Get Started") : (am ? "ቀጣይ (Next)" : "Next"), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => LoginPage(am: am, onLang: () {}))),
              child: Text(am ? "ዝለል (Skip)" : "Skip", style: const TextStyle(color: Color(0xFFD4AF37), fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}
// END_ONBOARD
