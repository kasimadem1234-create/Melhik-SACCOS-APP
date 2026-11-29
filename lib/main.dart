import 'package:flutter/material.dart';

void main() => runApp(const MelhikSaccoApp());

class MelhikSaccoApp extends StatefulWidget {
  const MelhikSaccoApp({super.key});
  @override
  State<MelhikSaccoApp> createState() => _MelhikSaccoAppState();
}

class _MelhikSaccoAppState extends State<MelhikSaccoApp> {
  bool isAmharic = true;
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'መልሕቅ SACCO',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: const Color(0xFF0B6E4F),
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0B6E4F), secondary: const Color(0xFFD4AF37)),
        useMaterial3: true,
      ),
      home: LoginScreen(isAmharic: isAmharic, onToggleLang: () => setState(() => isAmharic = !isAmharic)),
    );
  }
}

class LoginScreen extends StatefulWidget {
  final bool isAmharic;
  final VoidCallback onToggleLang;
  const LoginScreen({super.key, required this.isAmharic, required this.onToggleLang});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _phoneCtrl = TextEditingController(text: "0920714309");
  final _pinCtrl = TextEditingController();
  String err = "";

  void _login() {
    if (_pinCtrl.text.length == 4) {
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => HomeShell(isAmharic: widget.isAmharic)));
    } else {
      setState(() => err = widget.isAmharic ? "ባለ 4 አሃዝ PIN ያስገቡ (ለሙከራ: 1234)" : "Enter 4-digit PIN (Demo: 1234)");
    }
  }

  @override
  Widget build(BuildContext context) {
    final am = widget.isAmharic;
    return Scaffold(
      backgroundColor: const Color(0xFF0B6E4F),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Align(
                alignment: Alignment.topRight,
                child: TextButton.icon(
                  onPressed: widget.onToggleLang,
                  icon: const Icon(Icons.language, color: Colors.amberAccent),
                  label: Text(am ? "English" : "አማርኛ", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              ),
              const SizedBox(height: 12),
              const CircleAvatar(radius: 42, backgroundColor: Colors.white, child: Icon(Icons.anchor, size: 48, color: Color(0xFF0B6E4F))),
              const SizedBox(height: 14),
              Text(am ? "መልሕቅ የገንዘብ ቁጠባና ብድር ማኅበር" : "Melhik Saving & Credit Cooperative",
                  textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.bold)),
              Text(am ? "«የነገ ዕረፍትዎ፤ የዛሬ ምርጫዎ ነው»" : "«Your Tomorrow's Rest; Is Today's Choice»",
                  style: const TextStyle(color: Colors.amberAccent, fontSize: 12, fontStyle: FontStyle.italic)),
              const SizedBox(height: 28),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(am ? "ወደ ሂሳብዎ ይግቡ (Member Login)" : "Member Login",
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0B6E4F))),
                    const SizedBox(height: 14),
                    TextField(controller: _phoneCtrl, keyboardType: TextInputType.phone,
                        decoration: InputDecoration(labelText: am ? "ስልክ ቁጥር" : "Phone", prefixIcon: const Icon(Icons.phone), border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)))),
                    const SizedBox(height: 12),
                    TextField(controller: _pinCtrl, obscureText: true, maxLength: 4, keyboardType: TextInputType.number,
                        decoration: InputDecoration(labelText: am ? "ባለ 4 አሃዝ PIN" : "4-Digit PIN", prefixIcon: const Icon(Icons.lock), counterText: "", border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)))),
                    if (err.isNotEmpty) Text(err, style: const TextStyle(color: Colors.red, fontSize: 12)),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _login,
                      style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0B6E4F), foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 14)),
                      child: Text(am ? "ግባ (Login)" : "Sign In", style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    ),
                    const SizedBox(height: 10),
                    OutlinedButton.icon(
                      onPressed: () { _pinCtrl.text = "1234"; _login(); },
                      icon: const Icon(Icons.fingerprint, color: Color(0xFF0B6E4F)),
                      label: Text(am ? "በጣት አሻራ ይግቡ" : "Fingerprint Login", style: const TextStyle(color: Color(0xFF0B6E4F))),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class HomeShell extends StatefulWidget {
  final bool isAmharic;
  const HomeShell({super.key, required this.isAmharic});
  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _idx = 0;
  bool am = true;
  bool hideBal = false;
  double regSavings = 18500.0;
  double volSavings = 4000.0;
  int shares = 5;

  @override
  void initState() {
    super.initState();
    am = widget.isAmharic;
  }

  @override
  Widget build(BuildContext context) {
    final pages = [_dashboardPage(), _loanCalcPage(), _loanApplyPage(), _infoPage()];
    return Scaffold(
      backgroundColor: const Color(0xFFF3F6F5),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0B6E4F),
        foregroundColor: Colors.white,
        title: Text(am ? "መልሕቅ SACCO" : "Melhik SACCO", style: const TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(icon: const Icon(Icons.language), onPressed: () => setState(() => am = !am)),
          IconButton(icon: const Icon(Icons.logout), onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => LoginScreen(isAmharic: am, onToggleLang: () {})))),
        ],
      ),
      body: pages[_idx],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _idx,
        onDestinationSelected: (i) => setState(() => _idx = i),
        destinations: [
          NavigationDestination(icon: const Icon(Icons.dashboard), label: am ? "ዋና ገጽ" : "Home"),
          NavigationDestination(icon: const Icon(Icons.calculate), label: am ? "ብድር ማስያ" : "Calculator"),
          NavigationDestination(icon: const Icon(Icons.request_quote), label: am ? "ብድር ጠይቅ" : "Apply Loan"),
          NavigationDestination(icon: const Icon(Icons.info), label: am ? "መረጃ" : "Info"),
        ],
      ),
    );
  }

  Widget _dashboardPage() {
    double total = regSavings + volSavings;
    double maxLoan = (total * 3) > 100000 ? 100000 : (total * 3);
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFF0B6E4F), Color(0xFF138D66)]),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(am ? "ሰላም፣ መላክ ተካልኝ" : "Hello, Melak Tekalign", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                    IconButton(icon: Icon(hideBal ? Icons.visibility_off : Icons.visibility, color: Colors.amberAccent), onPressed: () => setState(() => hideBal = !hideBal)),
                  ],
                ),
                Text(am ? "ጠቅላላ የቁጠባ ሂሳብ" : "Total Savings", style: const TextStyle(color: Colors.white70, fontSize: 12)),
                Text(hideBal ? "•••••• ብር" : "${total.toStringAsFixed(2)} ብር", style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold)),
                const Divider(color: Colors.white24, height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(am ? "ዕጣ/ሼር: $shares (${shares * 1000} ብር)" : "Shares: $shares", style: const TextStyle(color: Colors.amberAccent, fontWeight: FontWeight.bold, fontSize: 12)),
                    Text(am ? "የብድር አቅም: ${maxLoan.toStringAsFixed(0)} ብር" : "Loan Limit: ${maxLoan.toStringAsFixed(0)}", style: const TextStyle(color: Colors.amberAccent, fontWeight: FontWeight.bold, fontSize: 12)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: _btnCard(Icons.add_card, am ? "ቁጠባ / ክፍያ ፈጽም" : "Deposit / Pay", Colors.teal, _showPayModal)),
              const SizedBox(width: 12),
              Expanded(child: _btnCard(Icons.pie_chart, am ? "ተጨማሪ ሼር ግዛ" : "Buy Shares", Colors.orange.shade800, _showPayModal)),
            ],
          ),
          const SizedBox(height: 18),
          Text(am ? "የቅርብ ጊዜ እንቅስቃሴዎች" : "Recent Transactions", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
          const SizedBox(height: 8),
