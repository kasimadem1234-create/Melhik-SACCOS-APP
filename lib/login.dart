import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'store.dart';
import 'home.dart';
import 'register_flow.dart';

class LoginPage extends StatefulWidget {
  final bool am;
  final VoidCallback onLang;
  const LoginPage({super.key, required this.am, required this.onLang});
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _phone = TextEditingController();
  final _pin = TextEditingController();
  bool hidePin = true;
  late bool am;
  String err = "";

  @override
  void initState() {
    super.initState();
    am = widget.am;
    AppStore.instance.toggleLanguage(am);
  }

  void _login() {
    String raw = _phone.text.trim();
    if (!RegExp(r'^[97]\d{8}$').hasMatch(raw)) {
      setState(() => err = am ? "ከ +251 ቀጥሎ በ 9 ወይም 7 የሚጀምር 9 አሃዝ ስልክ ያስገቡ!" : "Enter 9 digits starting with 9 or 7");
      return;
    }
    if (_pin.text.trim().length != 4) {
      setState(() => err = am ? "ባለ 4 አሃዝ ቁጥር PIN ያስገቡ!" : "Enter 4-digit numeric PIN");
      return;
    }
    final store = AppStore.instance;
    final cleanStoredPhone = store.memberPhone.replaceAll(' ', '');
    final inputPhone = '+251$raw';

    if (cleanStoredPhone == inputPhone && store.memberPin == _pin.text.trim()) {
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const HomeScreen()));
    } else {
      setState(() => err = am ? "ስልክ ቁጥር ወይም PIN ተሳስቷል" : "Invalid Phone or PIN");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B6E4F),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(children: [
            Align(
              alignment: Alignment.topRight,
              child: TextButton.icon(
                onPressed: () {
                  setState(() => am = !am);
                  AppStore.instance.toggleLanguage(am);
                },
                icon: const Icon(Icons.language, color: Color(0xFFD4AF37)),
                label: Text(am ? "English" : "አማርኛ", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ),
            ClipRRect(borderRadius: BorderRadius.circular(50), child: Image.asset('assets/logo.png', width: 90, height: 90, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const CircleAvatar(radius: 42, backgroundColor: Colors.white, child: Icon(Icons.anchor, size: 42, color: Color(0xFF0B6E4F))))),
            const SizedBox(height: 10),
            const Text("መልሕቅ|MELHIK", style: TextStyle(color: Color(0xFFD4AF37), fontSize: 22, fontWeight: FontWeight.bold)),
            Text(am ? "«የነገ ዕረፍትዎ፤ የዛሬ ምርጫዎ ነው»" : "«Your Tomorrow's Rest; Is Today's Choice»", style: const TextStyle(color: Colors.white, fontSize: 12)),
            const SizedBox(height: 22),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Text(am ? "ወደ ሂሳብዎ ይግቡ (Sign In)" : "Member Sign In", style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0B6E4F))),
                const SizedBox(height: 12),
                TextField(
                  controller: _phone,
                  keyboardType: TextInputType.number,
                  maxLength: 9,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: InputDecoration(labelText: am ? "ስልክ ቁጥር (9 አሃዝ ብቻ)" : "Phone (9 digits)", prefixText: "+251 ", counterText: "", prefixIcon: const Icon(Icons.phone), border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _pin,
                  obscureText: hidePin,
                  maxLength: 4,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: InputDecoration(
                    labelText: am ? "የይለፍ ቃል (4 አሃዝ ቁጥር ብቻ)" : "4-Digit Numeric PIN",
                    prefixIcon: const Icon(Icons.lock),
                    suffixIcon: IconButton(icon: Icon(hidePin ? Icons.visibility_off : Icons.visibility), onPressed: () => setState(() => hidePin = !hidePin)),
                    counterText: "",
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                if (err.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 6), child: Text(err, style: const TextStyle(color: Colors.red, fontSize: 12))),
                const SizedBox(height: 14),
                ElevatedButton(onPressed: _login, style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0B6E4F), foregroundColor: const Color(0xFFD4AF37), padding: const EdgeInsets.symmetric(vertical: 14)), child: Text(am ? "ግባ (Sign In)" : "Sign In", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16))),
                const Divider(height: 24),
                OutlinedButton.icon(
                  onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => RegisterFlowPage(am: am))),
                  icon: const Icon(Icons.person_add, color: Color(0xFF0B6E4F)),
                  label: Text(am ? "አዲስ አባል ነኝ (Sign Up)" : "New Member Registration", style: const TextStyle(color: Color(0xFF0B6E4F), fontWeight: FontWeight.bold)),
                ),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}
