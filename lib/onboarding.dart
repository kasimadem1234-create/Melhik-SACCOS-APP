import 'package:flutter/material.dart';
import 'store.dart';
import 'widgets.dart';

class OnboardingScreen extends StatefulWidget {
  final VoidCallback onComplete;
  const OnboardingScreen({super.key, required this.onComplete});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  int _page = 0;

  final List<Map<String, dynamic>> _slides = [
    {
      'icon': Icons.savings_rounded,
      'title': 'ዘመናዊ ቁጠባ እና ብድር',
      'desc': 'የቁጠባ ሂሳብዎን በየቀኑ ይከታተሉ፤ የወርሃዊ ቁጠባ ክፍያዎን በቀላሉ በስልክዎ ያሳውቁ።',
      'color': const Color(0xFF10B981),
    },
    {
      'icon': Icons.qr_code_scanner_rounded,
      'title': 'በፋይዳ መታወቂያ ፈጣን ምዝገባ',
      'desc': 'የብሔራዊ መታወቂያዎን (Fayda ID) ፊትና ጀርባ በካሜራ በመቃኘት (Scan) በደቂቃዎች ውስጥ ይመዝገቡ።',
      'color': const Color(0xFFD4AF37),
    },
    {
      'icon': Icons.verified_user_rounded,
      'title': 'ግልጽ እና አስተማማኝ አገልግሎት',
      'desc': 'የብድር ጥያቄዎችን በኦንላይን ያቅርቡ፤ የአክሲዮን ድርሻዎን እና ዝርዝር መግለጫዎን በማንኛውም ሰዓት ያግኙ።',
      'color': const Color(0xFF38BDF8),
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.navyDark,
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.topRight,
              child: TextButton(
                onPressed: widget.onComplete,
                child: const Text('ዝለል (Skip)', style: TextStyle(color: Colors.white70)),
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _controller,
                onPageChanged: (idx) => setState(() => _page = idx),
                itemCount: _slides.length,
                itemBuilder: (context, idx) {
                  final s = _slides[idx];
                  return Padding(
                    padding: const EdgeInsets.all(28.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(28),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: (s['color'] as Color).withValues(alpha: 0.15),
                            border: Border.all(color: s['color'] as Color, width: 2),
                          ),
                          child: Icon(s['icon'] as IconData, size: 72, color: s['color'] as Color),
                        ),
                        const SizedBox(height: 36),
                        Text(
                          s['title'] as String,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          s['desc'] as String,
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 15, color: Colors.white70, height: 1.5),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                _slides.length,
                (i) => AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: _page == i ? 24 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: _page == i ? AppTheme.goldAccent : Colors.white24,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.goldAccent,
                    foregroundColor: AppTheme.navyDark,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  onPressed: () {
                    if (_page < _slides.length - 1) {
                      _controller.nextPage(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeInOut,
                      );
                    } else {
                      widget.onComplete();
                    }
                  },
                  child: Text(
                    _page == _slides.length - 1 ? 'ይጀምሩ (Get Started)' : 'ቀጣይ (Next)',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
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

class AuthLandingScreen extends StatefulWidget {
  final VoidCallback onLoginSuccess;
  final VoidCallback onOpenRegister;

  const AuthLandingScreen({
    super.key,
    required this.onLoginSuccess,
    required this.onOpenRegister,
  });

  @override
  State<AuthLandingScreen> createState() => _AuthLandingScreenState();
}

class _AuthLandingScreenState extends State<AuthLandingScreen> {
  final _idCtrl = TextEditingController();
  final _pinCtrl = TextEditingController();
  String? _error;

  void _attemptLogin() {
    final store = SaccoStore.instance;
    final id = _idCtrl.text.trim();
    final pin = _pinCtrl.text.trim();
    if (id.isEmpty || pin.isEmpty) {
      setState(() => _error = 'እባክዎ መለያ ቁጥር (ወይም ስልክ) እና ሚስጥር ቁጥር ያስገቡ');
      return;
    }
    final ok = store.login(id, pin);
    if (ok) {
      setState(() => _error = null);
      widget.onLoginSuccess();
    } else {
      setState(() => _error = 'ያስገቡት መለያ ወይም ሚስጥር ቁጥር ትክክል አይደለም');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.navyDark,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 20),
              const Center(child: SaccoLogoHeader(size: 72)),
              const SizedBox(height: 16),
              const Text(
                'የዓላማችን ፍሬ የገንዘብ ቁጠባና ብድር ኃ/የተ/መሠ/ኅ/ሥራ ማኅበር',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'ወደ አባላት ፖርታል ይግቡ ወይም አዲስ አባል ይሁኑ',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: Colors.white60),
              ),
              const SizedBox(height: 28),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppTheme.navyCard,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: Colors.white12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'መግቢያ (Member / Admin Login)',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.goldAccent,
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _idCtrl,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        labelText: 'የአባል መለያ (ID) ወይም ስልክ ቁጥር',
                        hintText: 'ለምሳሌ፡ AF-1001 ወይም 0911...',
                        prefixIcon: const Icon(Icons.person_outline, color: AppTheme.goldAccent),
                        filled: true,
                        fillColor: AppTheme.navyDark,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: _pinCtrl,
                      obscureText: true,
                      keyboardType: TextInputType.number,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        labelText: 'ሚስጥር ቁጥር (PIN)',
                        hintText: '****',
                        prefixIcon: const Icon(Icons.lock_outline, color: AppTheme.goldAccent),
                        filled: true,
                        fillColor: AppTheme.navyDark,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        _error!,
                        style: const TextStyle(color: Colors.redAccent, fontSize: 13),
                      ),
                    ],
                    const SizedBox(height: 18),
                    SizedBox(
                      height: 50,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.goldAccent,
                          foregroundColor: AppTheme.navyDark,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: _attemptLogin,
                        child: const Text(
                          'ይግቡ (Login)',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  side: const BorderSide(color: AppTheme.emeraldAccent, width: 1.5),
                  foregroundColor: AppTheme.emeraldAccent,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                onPressed: widget.onOpenRegister,
                icon: const Icon(Icons.person_add_alt_1_rounded),
                label: const Text(
                  'አዲስ አባል ነኝ — ይመዝገቡ (Register)',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  'የሙከራ መግቢያ (Demo):
• አባል: AF-1001 | PIN: 1234
• አስተዳዳሪ (Admin): ADMIN | PIN: 9999',
                  style: TextStyle(fontSize: 12, color: Colors.white60, height: 1.4),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
