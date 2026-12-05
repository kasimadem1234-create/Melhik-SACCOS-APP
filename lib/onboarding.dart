import 'package:flutter/material.dart';
import 'store.dart';
import 'widgets.dart';
import 'register_flow.dart';
import 'home.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<Map<String, dynamic>> _slides = [
    {
      'icon': Icons.savings_rounded,
      'title': "Your Tomorrow's Rest is Today's Choice!",
      'subtitle':
          'Turn small steps into big dreams with a secure and rewarding saving culture.',
    },
    {
      'icon': Icons.trending_up_rounded,
      'title': 'Fast Loans to Fuel Your Vision',
      'subtitle':
          'Access fair, low-interest financing designed to grow your business and dreams.',
    },
    {
      'icon': Icons.verified_user_rounded,
      'title': 'Total Control in Your Hands',
      'subtitle':
          'Track your savings, shares, and payments anytime, anywhere with ease.',
    },
  ];

  void _goToLogin() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = AppStore.instance;
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: MelhikTheme.bgDark,
          body: SafeArea(
            child: Column(
              children: [
                // Top Header with Logo & Language Switcher
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                  child: Row(
                    children: [
                      const MelhikLogoWidget(size: 40),
                      const SizedBox(width: 10),
                      const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'መልሕቅ | MELHIK',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                          ),
                          Text(
                            'SACCOS',
                            style: TextStyle(
                              color: MelhikTheme.gold,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),
                      InkWell(
                        onTap: () => store.toggleLanguage(),
                        borderRadius: BorderRadius.circular(20),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: MelhikTheme.cardDark,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: MelhikTheme.gold.withOpacity(0.5)),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.language, color: MelhikTheme.gold, size: 16),
                              const SizedBox(width: 6),
                              Text(
                                store.isAmharic ? 'English' : 'አማርኛ',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Onboarding Slides
                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    itemCount: _slides.length,
                    onPageChanged: (idx) => setState(() => _currentPage = idx),
                    itemBuilder: (context, index) {
                      final slide = _slides[index];
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 28),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 130,
                              height: 130,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: LinearGradient(
                                  colors: [
                                    MelhikTheme.primaryGreen.withOpacity(0.25),
                                    MelhikTheme.gold.withOpacity(0.15),
                                  ],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                border: Border.all(
                                  color: MelhikTheme.gold.withOpacity(0.5),
                                  width: 2,
                                ),
                              ),
                              child: Icon(
                                slide['icon'] as IconData,
                                size: 64,
                                color: MelhikTheme.gold,
                              ),
                            ),
                            const SizedBox(height: 36),
                            Text(
                              slide['title'] as String,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                height: 1.3,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              slide['subtitle'] as String,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: MelhikTheme.textMuted,
                                fontSize: 15,
                                height: 1.5,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),

                // Dots Indicator
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    _slides.length,
                    (idx) => AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      width: _currentPage == idx ? 26 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: _currentPage == idx
                            ? MelhikTheme.primaryGreen
                            : Colors.white24,
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 28),

                // Bottom Action Buttons
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                  child: Row(
                    children: [
                      TextButton(
                        onPressed: _goToLogin,
                        child: Text(
                          store.tr('ዝለል (Skip)', 'Skip'),
                          style: const TextStyle(
                            color: MelhikTheme.textMuted,
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const Spacer(),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: MelhikTheme.primaryGreen,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        onPressed: () {
                          if (_currentPage < _slides.length - 1) {
                            _pageController.nextPage(
                              duration: const Duration(milliseconds: 300),
                              curve: Curves.easeInOut,
                            );
                          } else {
                            _goToLogin();
                          }
                        },
                        child: Text(
                          _currentPage == _slides.length - 1
                              ? store.tr('ጀምር (Get Started)', 'Get Started')
                              : store.tr('ቀጣይ (Next)', 'Next'),
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _idOrPhoneController = TextEditingController();
  final _pinController = TextEditingController();
  bool _obscurePin = true;

  void _handleLogin() {
    final store = AppStore.instance;
    final input = _idOrPhoneController.text.trim();
    final pin = _pinController.text.trim();

    if (input.isEmpty || pin.length != 4) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red.shade700,
          content: Text(
            store.tr(
              'እባክዎ መለያ ቁጥር/ስልክ እና ባለ 4-አሃዝ ፒን (PIN) ያስገቡ!',
              'Please enter Member ID/Phone and 4-digit PIN!',
            ),
          ),
        ),
      );
      return;
    }

    final ok = store.login(input, pin);
    if (ok) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const HomeScreen()),
        (route) => false,
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red.shade700,
          content: Text(
            store.tr(
              'የተሳሳተ መለያ ቁጥር/ስልክ ወይም ፒን (PIN) አስገብተዋል!',
              'Invalid Member ID/Phone or PIN!',
            ),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = AppStore.instance;
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: MelhikTheme.bgDark,
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      InkWell(
                        onTap: () => store.toggleLanguage(),
                        borderRadius: BorderRadius.circular(20),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: MelhikTheme.cardDark,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: MelhikTheme.gold.withOpacity(0.5)),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.language, color: MelhikTheme.gold, size: 16),
                              const SizedBox(width: 6),
                              Text(
                                store.isAmharic ? 'English' : 'አማርኛ',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  const Center(child: MelhikLogoWidget(size: 86)),
                  const SizedBox(height: 16),
                  Text(
                    store.tr('መልሕቅ ገንዘብ ቁጠባና ብድር', 'MELHIK SACCOS'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    store.tr(
                      'የነገ ዕረፍትዎ የዛሬ ምርጫዎ ነው!',
                      "Your Tomorrow's Rest is Today's Choice!",
                    ),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: MelhikTheme.gold,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 32),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: MelhikTheme.cardDark,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: Colors.white12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          store.tr('ወደ አካውንት ይግቡ', 'Member & Admin Login'),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 18),
                        TextField(
                          controller: _idOrPhoneController,
                          style: const TextStyle(color: Colors.white),
                          decoration: InputDecoration(
                            labelText: store.tr(
                              'የአባልነት መለያ ቁጥር ወይም ስልክ',
                              'Member ID (MLK/SAV/...) or Phone',
                            ),
                            labelStyle: const TextStyle(color: MelhikTheme.textMuted),
                            prefixIcon: const Icon(Icons.person_outline, color: MelhikTheme.gold),
                            filled: true,
                            fillColor: MelhikTheme.bgDark,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          controller: _pinController,
                          obscureText: _obscurePin,
                          maxLength: 4,
                          keyboardType: TextInputType.number,
                          style: const TextStyle(color: Colors.white, letterSpacing: 6),
                          decoration: InputDecoration(
                            labelText: store.tr('ባለ 4-አሃዝ ፒን (PIN)', '4-Digit PIN'),
                            labelStyle: const TextStyle(
                              color: MelhikTheme.textMuted,
                              letterSpacing: 0,
                            ),
                            counterText: '',
                            prefixIcon: const Icon(Icons.lock_outline, color: MelhikTheme.gold),
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscurePin ? Icons.visibility_off : Icons.visibility,
                                color: MelhikTheme.textMuted,
                              ),
                              onPressed: () => setState(() => _obscurePin = !_obscurePin),
                            ),
                            filled: true,
                            fillColor: MelhikTheme.bgDark,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                        const SizedBox(height: 22),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: MelhikTheme.primaryGreen,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 15),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: _handleLogin,
                          child: Text(
                            store.tr('ግባ (Login)', 'Login'),
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: MelhikTheme.gold,
                      side: const BorderSide(color: MelhikTheme.gold, width: 1.5),
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const RegisterFlowScreen()),
                      );
                    },
                    icon: const Icon(Icons.person_add_alt_1),
                    label: Text(
                      store.tr('አዲስ አባል ነኝ — ይመዝገቡ', 'New Member Registration'),
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
