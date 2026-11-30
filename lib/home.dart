import 'package:flutter/material.dart';
import 'store.dart';
import 'login.dart';
import 'dash_view.dart';
import 'loan_views.dart';
import 'admin_view.dart';

class HomePage extends StatefulWidget {
  final bool am;
  const HomePage({super.key, required this.am});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int idx = 0;

  @override
  Widget build(BuildContext context) {
    final isAdm = AppStore.isAdmin();
    final infoPage = ListView(padding: const EdgeInsets.all(16), children: const [
      Card(child: ListTile(title: Text("መነሻ ክፍያ (2,530 ብር)", style: TextStyle(fontWeight: FontWeight.bold)), subtitle: Text("መመዝገቢያ 1,000 + ሼር 1,000 + ቁጠባ 500 + ሥራ ማስኬጃ 30"))),
      Card(child: ListTile(title: Text("ያግኙን (Contact)", style: TextStyle(fontWeight: FontWeight.bold)), subtitle: Text("ስልክ፦ 0920714309 / 0912720531\nቴሌግራም፦ @Lifeismuchboring / @iyob31"))),
    ]);
    final pages = [const DashView(), const LoanCalcView(), const LoanApplyView(), isAdm ? const AdminPanel() : infoPage];

    return Scaffold(
      backgroundColor: const Color(0xFFF3F6F5),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0B6E4F),
        foregroundColor: Colors.white,
        title: const Text("መልሕቅ|MELHIK", style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [IconButton(icon: const Icon(Icons.logout), onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginPage(am: true, onLang: _noop))))],
      ),
      body: pages[idx],
      bottomNavigationBar: NavigationBar(selectedIndex: idx, onDestinationSelected: (i) => setState(() => idx = i), destinations: [
        const NavigationDestination(icon: Icon(Icons.dashboard), label: "ዋና ገጽ"),
        const NavigationDestination(icon: Icon(Icons.calculate), label: "ብድር ማስያ"),
        const NavigationDestination(icon: Icon(Icons.request_quote), label: "ብድር ጠይቅ"),
        NavigationDestination(icon: Icon(isAdm ? Icons.admin_panel_settings : Icons.info), label: isAdm ? "አድሚን" : "መረጃ"),
      ]),
    );
  }
}
void _noop() {}
// END_HOME
