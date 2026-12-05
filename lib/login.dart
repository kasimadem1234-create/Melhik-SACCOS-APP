import 'package:flutter/material.dart';
import 'store.dart';
import 'register_flow.dart';
import 'home.dart';
import 'admin_view.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _phoneController = TextEditingController(text: '+251920714309');
  final TextEditingController _pinController = TextEditingController(text: '1234');
  bool _obscurePin = true;

  void _handleLogin() {
    final store = AppStore.instance;
    final phone = _phoneController.text.trim();
    final pin = _pinController.text.trim();

    if (store.login(phone, pin)) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red.shade700,
          content: Text(
            store.tr(
              'የተሳሳተ ስልክ ቁጥር ወይም ፒን (PIN) አስገብተዋል!',
              'Invalid phone number or PIN!',
            ),
          ),
        ),
      );
    }
  }

  void _openAdminPrompt() {
    final store = AppStore.instance;
    final adminPassController = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(store.tr('የአስተዳዳሪ (Admin) መግቢያ', 'Admin Portal Login')),
        content: TextField(
          controller: adminPassController,
          obscureText: true,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            labelText: store.tr('የአድሚን የይለፍ ቃል (0000)', 'Admin Passcode (0000)'),
            border: const OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(store.tr('ይቅር', 'Cancel')),
          ),
          ElevatedButton(
            onPressed: () {
              if (adminPassController.text.trim() == '0000' ||
                  adminPassController.text.trim() == '1234') {
                Navigator.pop(ctx);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AdminDashboardScreen()),
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(store.tr('የተሳሳተ የአድሚን ኮድ!', 'Wrong admin code!')),
                  ),
                );
              }
            },
            child: Text(store.tr('ግባ', 'Enter')),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = AppStore.instance;

    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: const Color(0xFFF4F7F5),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // የቋንቋ መቀየሪያ እና አድሚን መግቢያ
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      TextButton.icon(
                        onPressed: _openAdminPrompt,
                        icon: const Icon(Icons.admin_panel_settings, size: 20, color: Color(0xFF00794C)),
                        label: Text(
                          store.tr('አድሚን', 'Admin'),
                          style: const TextStyle(color: Color(0xFF00794C), fontWeight: FontWeight.bold),
                        ),
                      ),
                      InkWell(
                        onTap: () => store.toggleLanguage(),
                        borderRadius: BorderRadius.circular(20),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.white,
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
                  const SizedBox(height: 24),

                  // ሎጎ እና ርዕስ
                  Center(
                    child: Container(
                      width: 88,
                      height: 88,
                      decoration: BoxDecoration(
                        color: const Color(0xFF00794C),
                        shape: BoxShape.circle,
                        border: Border.all(color: const Color(0xFFD4AF37), width: 3),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.12),
                            blurRadius: 12,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: const Icon(Icons.anchor_rounded, color: Colors.white, size: 46),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    store.tr('መልሕቅ SACCOS', 'MELHIK SACCOS'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF0B3B2B),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    store.tr(
                      'መሠረቱ የጸና፣ የወደፊት ተስፋው ብሩህ!',
                      'Strong Foundation, Bright Future!',
                    ),
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 13, color: Colors.black54),
                  ),
                  const SizedBox(height: 32),

                  // የመግቢያ ካርድ
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.05),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          store.tr('ወደ አባልነት ሒሳብዎ ይግቡ', 'Sign In to Member Account'),
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF0B3B2B),
                          ),
                        ),
                        const SizedBox(height: 18),
                        TextField(
                          controller: _phoneController,
                          keyboardType: TextInputType.phone,
                          decoration: InputDecoration(
                            labelText: store.tr('ስልክ ቁጥር', 'Phone Number'),
                            prefixIcon: const Icon(Icons.phone_android, color: Color(0xFF00794C)),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          controller: _pinController,
                          obscureText: _obscurePin,
                          maxLength: 4,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            labelText: store.tr('ባለ 4-አሃዝ ፒን (PIN)', '4-Digit PIN'),
                            prefixIcon: const Icon(Icons.lock_outline, color: Color(0xFF00794C)),
                            suffixIcon: IconButton(
                              icon: Icon(_obscurePin ? Icons.visibility_off : Icons.visibility),
                              onPressed: () => setState(() => _obscurePin = !_obscurePin),
                            ),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          height: 52,
                          child: ElevatedButton(
                            onPressed: _handleLogin,
                            child: Text(
                              store.tr('ግባ (Login)', 'Login'),
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
),
),
),
],
),
),
const SizedBox(height: 24),
// አዲስ አባልነት ምዝገባ
OutlinedButton.icon(
style: OutlinedButton.styleFrom(
padding: const EdgeInsets.symmetric(vertical: 16),
side: const BorderSide(color: Color(0xFF00794C), width: 1.5),
shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
backgroundColor: Colors.white,
),
onPressed: () {
Navigator.push(
context,
MaterialPageRoute(builder: (_) => const RegisterFlowScreen()),
);
},
icon: const Icon(Icons.person_add_alt_1, color: Color(0xFF00794C)),
label: Text(
store.tr('አዲስ አባል ይመዝገቡ (በፋይዳ መታወቂያ)', 'Register as New Member (Fayda ID)'),
style: const TextStyle(
fontWeight: FontWeight.bold,
color: Color(0xFF00794C),
fontSize: 14,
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
// === END OF login.dart ===
