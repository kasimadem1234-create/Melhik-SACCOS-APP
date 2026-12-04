
```dart
import 'package:flutter/material.dart';
import 'store.dart';

void main() {
  runApp(const MelhikSaccoApp());
}

class MelhikSaccoApp extends StatelessWidget {
  const MelhikSaccoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: AppStore.isAmharic,
      builder: (context, isAm, _) {
        const baseTextStyle = TextStyle(
          fontSize: 12,
          height: 1.5,
          letterSpacing: 0.2,
          color: Color(0xFF1E293B),
        );
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: AppStore.t('መልህቅ ቁጠባና ብድር', 'Melhik SACCO'),
          theme: ThemeData(
            useMaterial3: true,
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF0F766E),
              primary: const Color(0xFF0F766E),
              secondary: const Color(0xFFD97706),
            ),
            scaffoldBackgroundColor: const Color(0xFFF8FAFC),
            textTheme: const TextTheme(
              bodyLarge: baseTextStyle,
              bodyMedium: baseTextStyle,
              bodySmall: TextStyle(fontSize: 12, height: 1.5, color: Color(0xFF475569)),
              titleMedium: TextStyle(fontSize: 13, height: 1.5, fontWeight: FontWeight.bold),
              titleLarge: TextStyle(fontSize: 15, height: 1.5, fontWeight: FontWeight.bold),
            ),
            cardTheme: CardThemeData(
              elevation: 1,
              margin: const EdgeInsets.only(bottom: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
          home: const LoginScreen(),
        );
      },
    );
  }
}

Widget langSwitchBtn() {
  return ValueListenableBuilder<bool>(
    valueListenable: AppStore.isAmharic,
    builder: (context, isAm, _) {
      return TextButton.icon(
        onPressed: () => AppStore.isAmharic.value = !isAm,
        icon: const Icon(Icons.language, size: 16, color: Colors.white),
        label: Text(
          isAm ? 'EN' : 'አማ',
          style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
        ),
      );
    },
  );
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _idCtrl = TextEditingController(text: 'MLK/SAV/00001');
  final _pinCtrl = TextEditingController(text: '1234');
  String _err = '';

  void _login() {
    final raw = _idCtrl.text.trim().toUpperCase().replaceAll('MMF/SAV/', 'MLK/SAV/');
    final normPhone = AppStore.normalizePhone(_idCtrl.text);
    final pin = _pinCtrl.text.trim();

    final idx = AppStore.members.indexWhere(
      (m) => m.memberId.toUpperCase() == raw || (m.phone.isNotEmpty && m.phone == normPhone),
    );

    if (idx < 0) {
      setState(() => _err = AppStore.t('አባሉ አልተገኘም! ትክክለኛ መለያ ወይም ስልክ ያስገቡ።', 'Member not found! Enter valid ID or Phone.'));
      return;
    }
    final member = AppStore.members[idx];
    if (member.pin != pin) {
      setState(() => _err = AppStore.t('የተሳሳተ የይለፍ ቃል (PIN)!', 'Incorrect PIN!'));
      return;
    }
    AppStore.currentUser = member;
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const MainShell()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F766E),
        title: Text(
          AppStore.t('መልህቅ ቁጠባና ብድር (MLK)', 'Melhik SACCO (MLK)'),
          style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold),
        ),
        actions: [langSwitchBtn()],
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Icon(Icons.account_balance, size: 48, color: Color(0xFF0F766E)),
                  const SizedBox(height: 12),
                  Text(
                    AppStore.t('ወደ አባላት ፖርታል ይግቡ', 'Sign In to Member Portal'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 15, height: 1.5, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _idCtrl,
                    style: const TextStyle(fontSize: 12, height: 1.5),
                    decoration: InputDecoration(
                      labelText: AppStore.t('የአባል መለያ (MLK/SAV/...) ወይም ስልክ', 'Member ID (MLK/SAV/...) or Phone'),
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _pinCtrl,
                    obscureText: true,
                    style: const TextStyle(fontSize: 12, height: 1.5),
                    decoration: InputDecoration(
                      labelText: AppStore.t('የይለፍ ቃል (PIN)', 'Security PIN'),
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  if (_err.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Text(_err, style: const TextStyle(color: Colors.red, fontSize: 12, height: 1.5)),
                  ],
                  const SizedBox(height: 16),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0F766E),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    onPressed: _login,
                    child: Text(AppStore.t('ግባ', 'Login'), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});
  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeTab(onRefresh: () => setState(() {})),
      const StatementTab(),
      LoanTab(onRefresh: () => setState(() {})),
      const AboutSaccoTab(),
      ProfileTab(onRefresh: () => setState(() {})),
    ];

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F766E),
        title: Text(
          AppStore.t('መልህቅ ቁጠባና ብድር', 'Melhik SACCO'),
          style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold),
        ),
        actions: [
          if (AppStore.isAdmin())
            TextButton.icon(
              onPressed: () async {
                await Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminPanelPage()));
                setState(() {});
              },
              icon: const Icon(Icons.admin_panel_settings, color: Colors.amber, size: 18),
              label: Text(
                AppStore.t('አድሚን', 'Admin'),
                style: const TextStyle(color: Colors.amber, fontSize: 12, fontWeight: FontWeight.bold),
              ),
            ),
          langSwitchBtn(),
        ],
      ),
      body: pages[_tab],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: [
          NavigationDestination(icon: const Icon(Icons.home_outlined), selectedIcon: const Icon(Icons.home), label: AppStore.t('ዋና ገጽ', 'Home')),
          NavigationDestination(icon: const Icon(Icons.receipt_long_outlined), selectedIcon: const Icon(Icons.receipt_long), label: AppStore.t('ስቴትመንት', 'Statement')),
          NavigationDestination(icon: const Icon(Icons.request_quote_outlined), selectedIcon: const Icon(Icons.request_quote), label: AppStore.t('ብድር', 'Loan')),
          NavigationDestination(icon: const Icon(Icons.info_outline), selectedIcon: const Icon(Icons.info), label: AppStore.t('ስለ ማኅበሩ', 'About')),
          NavigationDestination(icon: const Icon(Icons.person_outline), selectedIcon: const Icon(Icons.person), label: AppStore.t('ፕሮፋይል', 'Profile')),
        ],
      ),
    );
  }
}

class HomeTab extends StatelessWidget {
  final VoidCallback onRefresh;
  const HomeTab({super.key, required this.onRefresh});

  String _fmt(double v, bool hide) => hide ? '****' : '${v.toStringAsFixed(2)} ${AppStore.t("ብር", "ETB")}';

  void _openDepositDialog(BuildContext context) {
    final m = AppStore.currentUser!;
    final savCtrl = TextEditingController(text: '500');
    final refCtrl = TextEditingController();
    String cat = 'መደበኛ ቁጠባ / Regular Saving';

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(AppStore.t('ገቢ / ቁጠባ ማስገቢያ', 'Submit Deposit'), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<String>(
              value: cat,
              isExpanded: true,
              style: const TextStyle(fontSize: 12, color: Colors.black),
              items: [
                'መደበኛ ቁጠባ / Regular Saving',
                'የዕጣ ግዢ / Share Purchase',
                'የብድር ክፍያ / Loan Repayment',style: const TextStyle(fontSize: 12),
decoration: InputDecoration(labelText: AppStore.t('የአሁኑ PIN', 'Current PIN'), border: const OutlineInputBorder()),
),
const SizedBox(height: 12),
TextField(
controller: _newPinCtrl,
obscureText: true,
style: const TextStyle(fontSize: 12),
decoration: InputDecoration(labelText: AppStore.t('አዲስ PIN (4 አኃዝ)', 'New PIN (4 digits)'), border: const OutlineInputBorder()),
),
const SizedBox(height: 12),
ElevatedButton(
onPressed: () {
if (_oldPinCtrl.text.trim() != m.pin || _newPinCtrl.text.trim().length < 4) {
ScaffoldMessenger.of(context).showSnackBar(
SnackBar(content: Text(AppStore.t('የአሁኑ PIN ትክክል አይደለም ወይም አዲሱ አጭር ነው።', 'Invalid current PIN or new PIN too short.'))),
);
return;
}
m.pin = _newPinCtrl.text.trim();
oldPinCtrl.clear();
newPinCtrl.clear();
ScaffoldMessenger.of(context).showSnackBar(
SnackBar(content: Text(AppStore.t('የይለፍ ቃል በተሳካ ሁኔታ ተቀይሯል።', 'PIN updated successfully.'))),
);
},
child: Text(AppStore.t('PIN ቀይር', 'Update PIN'), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
),
],
),
),
),
const SizedBox(height: 8),
ElevatedButton.icon(
style: ElevatedButton.styleFrom(
backgroundColor: Colors.red.shade700,
foregroundColor: Colors.white,
padding: const EdgeInsets.symmetric(vertical: 14),
),
onPressed: () {
AppStore.currentUser = null;
Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: () => const LoginScreen()), () => false);
},
icon: const Icon(Icons.logout),
label: Text(AppStore.t('ውጣ (Log Out)', 'Log Out'), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
),
],
);
}
Widget _pRow(String k, String v) {
return Padding(
padding: const EdgeInsets.symmetric(vertical: 4),
child: Row(
mainAxisAlignment: MainAxisAlignment.spaceBetween,
children: [
Text(k, style: const TextStyle(fontSize: 12, height: 1.5, color: Color(0xFF475569))),
Flexible(child: Text(v, textAlign: TextAlign.end, style: const TextStyle(fontSize: 12, height: 1.5, fontWeight: FontWeight.bold))),
],
),
);
}
}
// ============================================================================

onPressed: () => _editMemberDialog(m),
),
),
),
],
),
),
],
),
),
],
),
);
}
Widget _capRow(String label, double val, {bool bold = false}) {
return Padding(
padding: const EdgeInsets.symmetric(vertical: 4),
child: Row(
mainAxisAlignment: MainAxisAlignment.spaceBetween,
children: [
Text(label, style: TextStyle(fontSize: 12, height: 1.5, fontWeight: bold ? FontWeight.bold : FontWeight.normal)),
Text('${val.toStringAsFixed(2)} ETB', style: TextStyle(fontSize: 12, height: 1.5, fontWeight: FontWeight.bold, color: bold ? const Color(0xFF0F766E) : null)),
],
),
);
}
}


        

        
