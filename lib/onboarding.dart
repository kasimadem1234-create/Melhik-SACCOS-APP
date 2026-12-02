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
        "title": am ? "የነገ ዕረፍትዎ፤ የዛሬ ምርጫዎ ነው!" : "Your Tomorrow's Rest is Today's Choice!",
        "desc": am ? "በትንሽ ጅማሮ ትልቅ ህልምዎን ያሳኩ፤ አስተማማኝ እና አትራፊ የቁጠባ ባህል ከመልሕቅ ጋር ይጀምሩ።" : "Turn small steps into big dreams with a secure and rewarding saving culture.",
      },
      {
        "icon": Icons.trending_up_rounded,
        "title": am ? "ራዕይዎን የሚያሳካ ፈጣን ብድር" : "Fast Loans to Fuel Your Vision",
        "desc": am ? "ንግድዎን ለማስፋት ወይም ህልምዎን እውን ለማድረግ ዝቅተኛ ወለድ ያለው ፈጣን ብድር በእጅዎ ነው።" : "Access fair, low-interest financing designed to grow your business and dreams.",
      },
      {
        "icon": Icons.verified_user_rounded,
        "title": am ? "ሁሉም አገልግሎት በእጅዎ መዳፍ ላይ" : "Total Control in Your Hands",
        "desc": am ? "ቁጠባዎን፣ ዕጣዎን እና ክፍያዎን በማንኛውም ሰዓትና ቦታ በዘመናዊ ቴክኖሎጂ በቀላሉ ይከታተሉ።" : "Track your savings, shares, and payments anytime, anywhere with ease.",
      },
    ];

    return Scaffold(
      backgroundColor: const Color(0xFF0D111C),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Row(children: [
                  ClipRRect(borderRadius: BorderRadius.circular(16), child: Image.asset('assets/logo.png', width: 32, height: 32, errorBuilder: (_, __, ___) => const Icon(Icons.anchor, color: Color(0xFFD4AF37)))),
                  const SizedBox(width: 8),
                  const Text("መልሕቅ|MELHIK", style: TextStyle(color: Color(0xFFD4AF37), fontWeight: FontWeight.bold)),
                ]),
                Container(
                  decoration: BoxDecoration(color: const Color(0xFF171D2D), borderRadius: BorderRadius.circular(20), border: Border.all(color: const Color(0xFFD4AF37))),
                  child: TextButton.icon(
                    onPressed: () => setState(() => am = !am),
                    icon: const Icon(Icons.language, color: Color(0xFFD4AF37), size: 18),
                    label: Text(am ? "English" : "አማርኛ", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                  ),
                ),
              ]),
            ),
            Expanded(
              child: PageView.builder(
                controller: _ctrl,
                onPageChanged: (i) => setState(() => page = i),
                itemCount: slides.length,
                itemBuilder: (_, i) => Padding(
                  padding: const EdgeInsets.all(26),
                  child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Container(
                      padding: const EdgeInsets.all(28),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: const LinearGradient(colors: [Color(0xFF0B6E4F), Color(0xFF1B4332)]),
                        boxShadow: [BoxShadow(color: const Color(0xFF0B6E4F).withOpacity(0.5), blurRadius: 25)],
                        border: Border.all(color: const Color(0xFFD4AF37), width: 2),
                      ),
                      child: Icon(slides.elementAt(i)["icon"] as IconData, size: 75, color: const Color(0xFFD4AF37)),
                    ),
                    const SizedBox(height: 32),
                    Text(slides.elementAt(i)["title"] as String, textAlign: TextAlign.center, style: const TextStyle(fontSize: 21, fontWeight: FontWeight.bold, color: Color(0xFFD4AF37))),
                    const SizedBox(height: 12),
                    Text(slides.elementAt(i)["desc"] as String, textAlign: TextAlign.center, style: const TextStyle(fontSize: 14, color: Colors.white70, height: 1.5)),
                  ]),
                ),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(3, (i) => Container(
                margin: const EdgeInsets.symmetric(horizontal: 4),
                width: page == i ? 22 : 8, height: 8,
                decoration: BoxDecoration(color: page == i ? const Color(0xFFD4AF37) : Colors.white24, borderRadius: BorderRadius.circular(4)),
              )),
            ),
            const SizedBox(height: 22),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    if (page < 2) _ctrl.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.ease);
                    else Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => LoginPage(am: am, onLang: () {})));
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0B6E4F), foregroundColor: const Color(0xFFD4AF37), padding: const EdgeInsets.symmetric(vertical: 15), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: const BorderSide(color: Color(0xFFD4AF37)))),
                  child: Text(page == 2 ? (am ? "አሁኑኑ ይጀምሩ (Get Started)" : "Get Started") : (am ? "ቀጣይ (Next)" : "Next"), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => LoginPage(am: am, onLang: () {}))),
              child: Text(am ? "ዝለል (Skip)" : "Skip", style: const TextStyle(color: Colors.white60)),
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }
}
// END_ONBOARD
