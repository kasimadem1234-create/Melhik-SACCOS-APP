import 'package:flutter/material.dart';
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
  String err = "";

  void _login() {
    String raw = _phone.text.trim();
    if (raw.startsWith('0')) raw = raw.substring(1);
    final fullPhone = raw.startsWith('+251') ? raw : '+251$raw';
    final pin = _pin.text.trim();

    final found = AppStore.members.where((m) => (m.phone == fullPhone || m.memberId == raw) && m.pin == pin).toList();
    if (found.isNotEmpty) {
      AppStore.currentUser = found.first;
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => HomePage(am: widget.am)));
    } else {
      setState(() => err = widget.am ? "ስልክ ቁጥር/መለያ ወይም PIN ተሳስቷል" : "Invalid Phone/ID or PIN");
    }
  }

  @override
  Widget build(BuildContext context) {
    final am = widget.am;
    return Scaffold(
      backgroundColor: const Color(0xFF0B6E4F),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(children: [
            const SizedBox(height: 16),
            ClipRRect(borderRadius: BorderRadius.circular(50), child: Image.asset('assets/logo.png', width: 90, height: 90, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const CircleAvatar(radius: 42, backgroundColor: Colors.white, child: Icon(Icons.anchor, size: 42, color: Color(0xFF0B6E4F))))),
            const SizedBox(height: 10),
            const Text("መልሕቅ|MELHIK", style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
            Text(am ? "«የነገ ዕረፍትዎ፤ የዛሬ ምርጫዎ ነው»" : "«Your Tomorrow's Rest; Is Today's Choice»", style: const TextStyle(color: Colors.amberAccent, fontSize: 12)),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Text(am ? "ወደ ሂሳብዎ ይግቡ (Sign In)" : "Member Sign In", style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0B6E4F))),
                const SizedBox(height: 12),
                TextField(
                  controller: _phone,
                  keyboardType: TextInputType.phone,
                  decoration: InputDecoration(labelText: am ? "ስልክ ቁጥር (9XXXXXXXX)" : "Phone (9XXXXXXXX)", prefixText: "+251 ", prefixIcon: const Icon(Icons.phone), border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
                ),
                const SizedBox(height: 10),
                TextField(controller: _pin, obscureText: true, maxLength: 4, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: am ? "ባለ 4 አሃዝ PIN" : "4-Digit PIN", prefixIcon: const Icon(Icons.lock), counterText: "", border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)))),
                if (err.isNotEmpty) Text(err, style: const TextStyle(color: Colors.red, fontSize: 12)),
                const SizedBox(height: 14),
                ElevatedButton(onPressed: _login, style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0B6E4F), foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 14)), child: Text(am ? "ግባ (Sign In)" : "Sign In", style: const TextStyle(fontWeight: FontWeight.bold))),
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
// END_LOGIN
