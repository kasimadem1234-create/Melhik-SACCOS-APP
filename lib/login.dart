import 'package:flutter/material.dart';
import 'home.dart';

class LoginPage extends StatefulWidget {
  final bool am;
  final VoidCallback onLang;
  const LoginPage({super.key, required this.am, required this.onLang});
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _phone = TextEditingController(text: "0920714309");
  final _pin = TextEditingController();
  String err = "";

  void _go() {
    if (_pin.text.length == 4) {
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => HomePage(am: widget.am)));
    } else {
      setState(() => err = widget.am ? "ባለ 4 አሃዝ PIN ያስገቡ (1234)" : "Enter 4-digit PIN (1234)");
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
              const SizedBox(height: 10),
              const CircleAvatar(radius: 40, backgroundColor: Colors.white, child: Icon(Icons.anchor, size: 45, color: Color(0xFF0B6E4F))),
              const SizedBox(height: 12),
              Text(am ? "መልሕቅ የገንዘብ ቁጠባና ብድር ማኅበር" : "Melhik SACCO", textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.bold)),
              Text(am ? "«የነገ ዕረፍትዎ፤ የዛሬ ምርጫዎ ነው»" : "«Your Tomorrow's Rest; Is Today's Choice»", style: const TextStyle(color: Colors.amberAccent, fontSize: 12)),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(am ? "ወደ ሂሳብዎ ይግቡ (Member Login)" : "Member Login", style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0B6E4F))),
                    const SizedBox(height: 14),
                    TextField(controller: _phone, keyboardType: TextInputType.phone, decoration: InputDecoration(labelText: am ? "ስልክ ቁጥር" : "Phone", prefixIcon: const Icon(Icons.phone), border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)))),
                    const SizedBox(height: 12),
                    TextField(controller: _pin, obscureText: true, maxLength: 4, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: am ? "ባለ 4 አሃዝ PIN" : "4-Digit PIN", prefixIcon: const Icon(Icons.lock), counterText: "", border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)))),
                    if (err.isNotEmpty) Text(err, style: const TextStyle(color: Colors.red, fontSize: 12)),
                    const SizedBox(height: 16),
                    ElevatedButton(onPressed: _go, style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0B6E4F), foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 14)), child: Text(am ? "ግባ (Login)" : "Sign In", style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold))),
                    const SizedBox(height: 10),
                    OutlinedButton.icon(onPressed: () { _pin.text = "1234"; _go(); }, icon: const Icon(Icons.fingerprint, color: Color(0xFF0B6E4F)), label: Text(am ? "በጣት አሻራ ይግቡ" : "Fingerprint Login", style: const TextStyle(color: Color(0xFF0B6E4F)))),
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
