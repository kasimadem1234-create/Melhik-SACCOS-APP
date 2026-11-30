import 'package:flutter/material.dart';
import 'store.dart';
import 'home.dart';

class LoginPage extends StatefulWidget {
  final bool am;
  final VoidCallback onLang;
  const LoginPage({super.key, required this.am, required this.onLang});
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  bool isSignUp = false;
  final _name = TextEditingController();
  final _phone = TextEditingController(text: "0920714309");
  final _idNum = TextEditingController();
  final _pin = TextEditingController();
  String msg = "";

  void _submit() {
    final p = _phone.text.trim();
    final pin = _pin.text.trim();
    if (pin.length != 4 || p.isEmpty) {
      setState(() => msg = widget.am ? "እባክዎ ስልክ ቁጥር እና ባለ 4 አሃዝ PIN ያስገቡ" : "Enter phone and 4-digit PIN");
      return;
    }
    if (isSignUp) {
      if (_name.text.trim().isEmpty) {
        setState(() => msg = widget.am ? "ሙሉ ስምዎን ያስገቡ" : "Enter full name");
        return;
      }
      final newM = Member(_name.text.trim(), p, pin, _idNum.text.trim(), status: "Pending");
      AppStore.members.add(newM);
      AppStore.currentUser = newM;
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => HomePage(am: widget.am)));
    } else {
      final found = AppStore.members.where((m) => m.phone == p && m.pin == pin).toList();
      if (found.isNotEmpty) {
        AppStore.currentUser = found.first;
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => HomePage(am: widget.am)));
      } else {
        setState(() => msg = widget.am ? "ስልክ ቁጥር ወይም PIN ተሳስቷል (ለአድሚን: 0920714309 / 1234)" : "Invalid phone or PIN");
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final am = widget.am;
    return Scaffold(
      backgroundColor: const Color(0xFF0B6E4F),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(22),
          child: Column(
            children: [
              Align(
                alignment: Alignment.topRight,
                child: TextButton.icon(
                  onPressed: widget.onLang,
                  icon: const Icon(Icons.language, color: Colors.amberAccent),
                  label: Text(am ? "English" : "አማርኛ", style: const TextStyle(color: Colors.white)),
                ),
              ),
              ClipRRect(
                borderRadius: BorderRadius.circular(50),
                child: Image.asset('assets/logo.png', width: 95, height: 95, fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const CircleAvatar(radius: 45, backgroundColor: Colors.white, child: Icon(Icons.anchor, size: 45, color: Color(0xFF0B6E4F)))),
              ),
              const SizedBox(height: 10),
              Text(am ? "መልሕቅ|MELHIK" : "MELHIK|መልሕቅ", style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
              Text(am ? "«የነገ ዕረፍትዎ፤ የዛሬ ምርጫዎ ነው»" : "«Your Tomorrow's Rest; Is Today's Choice»", style: const TextStyle(color: Colors.amberAccent, fontSize: 12)),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(children: [
                      Expanded(child: ElevatedButton(onPressed: () => setState(() { isSignUp = false; msg = ""; }), style: ElevatedButton.styleFrom(backgroundColor: !isSignUp ? const Color(0xFF0B6E4F) : Colors.grey.shade200, foregroundColor: !isSignUp ? Colors.white : Colors.black), child: Text(am ? "ግባ (Sign In)" : "Sign In"))),
                      const SizedBox(width: 8),
                      Expanded(child: ElevatedButton(onPressed: () => setState(() { isSignUp = true; msg = ""; }), style: ElevatedButton.styleFrom(backgroundColor: isSignUp ? const Color(0xFF0B6E4F) : Colors.grey.shade200, foregroundColor: isSignUp ? Colors.white : Colors.black), child: Text(am ? "ተመዝገብ (Sign Up)" : "Sign Up"))),
                    ]),
                    const SizedBox(height: 14),
                    if (isSignUp) ...[
                      TextField(controller: _name, decoration: InputDecoration(labelText: am ? "ሙሉ ስም (ከነአያት)" : "Full Name", prefixIcon: const Icon(Icons.person), border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)))),
                      const SizedBox(height: 10),
                      TextField(controller: _idNum, decoration: InputDecoration(labelText: am ? "የመታወቂያ ቁጥር (ፋይዳ / ቀበሌ)" : "ID Number", prefixIcon: const Icon(Icons.badge), border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)))),
                      const SizedBox(height: 10),
                    ],
                    TextField(controller: _phone, keyboardType: TextInputType.phone, decoration: InputDecoration(labelText: am ? "ስልክ ቁጥር" : "Phone Number", prefixIcon: const Icon(Icons.phone), border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)))),
                    const SizedBox(height: 10),
                    TextField(controller: _pin, obscureText: true, maxLength: 4, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: am ? "ባለ 4 አሃዝ PIN ይፍጠሩ/ያስገቡ" : "4-Digit PIN", prefixIcon: const Icon(Icons.lock), counterText: "", border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)))),
                    if (msg.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 6), child: Text(msg, style: const TextStyle(color: Colors.red, fontSize: 12))),
                    const SizedBox(height: 14),
                    ElevatedButton(
                      onPressed: _submit,
                      style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0B6E4F), foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 14)),
                      child: Text(isSignUp ? (am ? "አዲስ አባል ሆኜ ልመዝገብ" : "Register Now") : (am ? "ግባ (Sign In)" : "Sign In"), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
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
