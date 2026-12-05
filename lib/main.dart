import 'package:flutter/material.dart';
import 'store.dart';
import 'login.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MelhikSaccosApp());
}

class MelhikSaccosApp extends StatelessWidget {
  const MelhikSaccosApp({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: AppStore.instance,
      builder: (context, _) {
        return MaterialApp(
          title: 'መልሕቅ SACCOS',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            useMaterial3: true,
            primaryColor: const Color(0xFF00794C),
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF00794C),
              primary: const Color(0xFF00794C),
              secondary: const Color(0xFFD4AF37),
            ),
            scaffoldBackgroundColor: const Color(0xFFF4F7F5),
            appBarTheme: const AppBarTheme(
              backgroundColor: Color(0xFF00794C),
              foregroundColor: Colors.white,
              elevation: 0,
            ),
            elevatedButtonTheme: ElevatedButtonThemeData(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF00794C),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),
          home: const OnboardingScreen(),
        );
      },
    );
  }
}

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  @override
  Widget build(BuildContext context) {
    final store = AppStore.instance;

    final List<Map<String, dynamic>> slides = [
      {
        'icon': Icons.anchor_rounded,
        'title': store.tr(
          'መልሕቅ ገንዘብ ቁጠባና ብድር ኃ/የተ/መ/ሥ/ማኅበር',
          'Melhik Saving & Credit Cooperative Society',
        ),
        'desc': store.tr(
          'መሠረቱ የጸና፣ የወደፊት ተስፋው ብሩህ የሆነ የፋይናንስ አጋርዎ። የዛሬ ቁጠባዎ የነገ የሀብት መሠረትዎ ነው!',
          'Your trusted financial partner with a strong foundation and a bright future. Today\'s savings build tomorrow\'s wealth!',
        ),
      },
      {
        'icon': Icons.trending_up_rounded,
        'title': store.tr(
          'ያለ ጣሪያ ቁጠባ እና 5% ዓመታዊ ወለድ',
          'Unlimited Savings & 5% Annual Interest',
        ),
        'desc': store.tr(
          'ወርሃዊ ዝቅተኛ ቁጠባ 500 ብር ሲሆን ከፍተኛው ገደብ የለውም። በቆጠቡት ገንዘብ 5% ዓመታዊ ወለድና የትርፍ ድርሻ ያገኛሉ።',
          'Minimum monthly saving is 500 ETB with no maximum limit. Earn 5% annual interest plus annual share dividends.',
        ),
      },
      {
        'icon': Icons.verified_user_rounded,
        'title': store.tr(
          'የተቀመጠውን ብቻ ሳይሆን የወደፊት አቅምዎን የሚያይ ብድር!',
          'Loans That See Your Future Potential!',
        ),
        'desc': store.tr(
          'እስከ ቁጠባዎ 3 እጥፍ (300%) ብድር በ12% ዓመታዊ ወለድ በቀሪ ሒሳብ (Declining Balance) ብቻ ያግኙ።',
          'Access loans up to 3x (300%) of your savings at 12% annual interest calculated on a declining balance.',
        ),
      },
    ];

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // የቋንቋ መቀየሪያ በላይኛው ቀኝ ጥግ
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.anchor, color: Color(0xFF00794C), size: 24),
                      const SizedBox(width: 8),
                      Text(
                        store.tr('መልሕቅ SACCOS', 'MELHIK SACCOS'),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF00794C),
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                  InkWell(
                    onTap: () => store.toggleLanguage(),
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                      decoration: BoxDecoration(
                        color: const Color(0xFF00794C).withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: const Color(0xFF00794C)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.language, size: 16, color: Color(0xFF00794C)),
                          const SizedBox(width: 6),
                          Text(
                            store.isAmharic ? 'English' : 'አማርኛ',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF00794C),
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // ዋና ስላይዶች
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: slides.length,
                onPageChanged: (index) => setState(() => _currentPage = index),
                itemBuilder: (context, index) {
                  final item = slides[index];
                  return Padding(
                    padding: const EdgeInsets.all(28.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 120,
                          height: 120,
                          decoration: BoxDecoration(
                            color: const Color(0xFF00794C).withValues(alpha: 0.1),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: const Color(0xFFD4AF37),
                              width: 3,
                            ),
                          ),
                          child: Icon(
                            item['icon'] as IconData,
                            size: 60,
                            color: const Color(0xFF00794C),
                          ),
                        ),
                        const SizedBox(height: 32),
                        Text(
                          item['title'] as String,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF0B3B2B),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          item['desc'] as String,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 15,
                            color: Colors.black54,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),

            // ነጥቦች (Indicators)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                slides.length,
                (index) => AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  height: 8,
                  width: _currentPage == index ? 24 : 8,
                  decoration: BoxDecoration(
                    color: _currentPage == index
                        ? const Color(0xFF00794C)
                        : Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // ቀጥል / ጀምር ቁልፍ
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: () {
                    if (_currentPage < slides.length - 1) {
                      _pageController.nextPage(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeInOut,
                      );
                    } else {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (_) => const LoginScreen()),
                      );
                    }
                  },
                  child: Text(
                    _currentPage < slides.length - 1
                        ? store.tr('ቀጥል', 'Next')
                        : store.tr('ወደ አፕሊኬሽኑ ግባ', 'Get Started'),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
),
);
}
}
// === END OF main.dart ===
