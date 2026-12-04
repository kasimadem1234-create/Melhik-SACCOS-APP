import 'package:flutter/material.dart';
import 'store.dart';
import 'sacco_info_view.dart';
import 'admin_view.dart';
import 'login.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final store = AppStore.instance;

    final List<Widget> pages = [
      const DashboardTab(),      // 1. ዋና ገጽ
      const StatementTab(),      // 2. Statement
      const LoanTab(),           // 3. ብድር
      const SaccoInfoView(),     // 4. ስለ ማኅበሩ (አዲሱ ገጽ)
      const ProfileTab(),        // 5. Profile
    ];

    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        return Scaffold(
          body: pages[_currentIndex],
          bottomNavigationBar: BottomNavigationBar(
            currentIndex: _currentIndex,
            type: BottomNavigationBarType.fixed,
            selectedItemColor: Colors.teal,
            unselectedItemColor: Colors.grey,
            selectedFontSize: 11,
            unselectedFontSize: 11,
            onTap: (index) => setState(() => _currentIndex = index),
            items: [
              BottomNavigationBarItem(
                icon: const Icon(Icons.home),
                label: store.tr('ዋና ገጽ', 'Home'),
              ),
              BottomNavigationBarItem(
                icon: const Icon(Icons.receipt_long),
                label: store.tr('Statement', 'Statement'),
              ),
              BottomNavigationBarItem(
                icon: const Icon(Icons.monetization_on),
                label: store.tr('ብድር', 'Loan'),
              ),
              BottomNavigationBarItem(
                icon: const Icon(Icons.account_balance),
                label: store.tr('ስለ ማኅበሩ', 'About SACCO'),
              ),
              BottomNavigationBarItem(
                icon: const Icon(Icons.person),
                label: store.tr('Profile', 'Profile'),
              ),
            ],
          ),
        );
      },
    );
  }
}

// 1. ዋና ገጽ (Dashboard)
class DashboardTab extends StatelessWidget {
  const DashboardTab({super.key});

  @override
  Widget build(BuildContext context) {
    final store = AppStore.instance;
    return Scaffold(
      appBar: AppBar(
        title: Text(store.tr('መልህቅ SACCO', 'Melhik SACCO')),
        actions: [
          IconButton(
            icon: const Icon(Icons.admin_panel_settings),
            tooltip: store.tr('አድሚን ገጽ', 'Admin Panel'),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AdminView()),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: Colors.teal.shade700,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    store.tr('አጠቃላይ ቁጠባ', 'Total Savings'),
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    store.formatMoney(store.memberSavings),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${store.tr("ዕጣ (Share)", "Shares")}: ${store.formatMoney(store.memberShares)}',
                        style: const TextStyle(color: Colors.white, fontSize: 12),
                      ),
                      Text(
                        '${store.tr("ብድር", "Loan")}: ${store.formatMoney(store.memberLoan)}',
                        style: const TextStyle(color: Colors.white, fontSize: 12),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// 2. Statement ገጽ
class StatementTab extends StatelessWidget {
  const StatementTab({super.key});

  @override
  Widget build(BuildContext context) {
    final store = AppStore.instance;
    return Scaffold(
      appBar: AppBar(title: Text(store.tr('የሒሳብ እንቅስቃሴ (Statement)', 'Account Statement'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              leading: const Icon(Icons.arrow_downward, color: Colors.green),
              title: Text(store.tr('ወርሃዊ ቁጠባ', 'Monthly Savings')),
              subtitle: const Text('2026-12-01'),
              trailing: Text(store.formatMoney(2500.0)),
            ),
          ),
        ],
      ),
    );
  }
}

// 3. ብድር ገጽ
class LoanTab extends StatelessWidget {
  const LoanTab({super.key});

  @override
  Widget build(BuildContext context) {
    final store = AppStore.instance;
    return Scaffold(
      appBar: AppBar(title: Text(store.tr('የብድር አገልግሎት', 'Loan Services'))),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  store.tr('ያለብዎት ቀሪ ብድር', 'Current Loan Balance'),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(store.formatMoney(store.memberLoan), style: const TextStyle(fontSize: 18)),
                const SizedBox(height: 12),
                Text(
                  store.tr(
                    'ማሳሰቢያ፦ እስከ ቁጠባዎ 3 እጥፍ ድረስ ብድር መጠየቅ ይችላሉ።',
                    'Note: You can request a loan up to 3x of your savings.',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// 5. የተሟላ Profile ገጽ (Settings, Privacy, PIN Change, Log Out)
class ProfileTab extends StatelessWidget {
  const ProfileTab({super.key});

  void _showChangePinDialog(BuildContext context) {
    final store = AppStore.instance;
    final oldPinController = TextEditingController();
    final newPinController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(store.tr('የይለፍ ቃል (PIN) መቀየሪያ', 'Change PIN')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: oldPinController,
              obscureText: true,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: store.tr('የቀድሞ PIN ያስገቡ', 'Enter Old PIN'),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: newPinController,
              obscureText: true,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: store.tr('አዲስ PIN ያስገቡ', 'Enter New PIN'),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(store.tr('ሰርዝ', 'Cancel')),
          ),
          ElevatedButton(
            onPressed: () {
              final success = store.changePin(oldPinController.text, newPinController.text);
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    success
                        ? store.tr('PIN በተሳካ ሁኔታ ተቀይሯል!', 'PIN changed successfully!')
                        : store.tr('የቀድሞ PIN ትክክል አይደለም!', 'Incorrect old PIN!'),
                  ),
                ),
              );
            },
            child: Text(store.tr('አስቀምጥ', 'Save')),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = AppStore.instance;
    return Scaffold(
      appBar: AppBar(title: Text(store.tr('የአባል መገለጫ (Profile)', 'Member Profile'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ከላይ የአባሉ ሙሉ መረጃ
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const CircleAvatar(
                    radius: 30,
                    backgroundColor: Colors.teal,
                    child: Icon(Icons.person, size: 32, color: Colors.white),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(store.memberName, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 4),
                        Text('${store.tr("መለያ ቁጥር", "Member ID")}: ${store.memberId}'),
                        Text('${store.tr("ስልክ", "Phone")}: ${store.memberPhone}'),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Settings & Privacy
          Card(
            child: Column(
              children: [
SwitchListTile(
secondary: const Icon(Icons.visibility_off, color: Colors.teal),
title: Text(store.tr('ቀሪ ሒሳብ ደብቅ (Privacy)', 'Hide Balance (Privacy)')),
subtitle: Text(store.tr('ገንዘብዎን በኮከብ (****) ይሸፍኑ', 'Mask amounts with ****')),
value: store.hideBalance,
onChanged: (val) => store.toggleHideBalance(val),
),
const Divider(height: 1),
SwitchListTile(
secondary: const Icon(Icons.language, color: Colors.teal),
title: Text(store.tr('ቋንቋ (አማርኛ / English)', 'Language (Amharic / English)')),
subtitle: Text(store.isAmharic ? 'አማርኛ' : 'English'),
value: store.isAmharic,
onChanged: (val) => store.toggleLanguage(val),
),
const Divider(height: 1),
ListTile(
leading: const Icon(Icons.lock_reset, color: Colors.teal),
title: Text(store.tr('የይለፍ ቃል (PIN) ቀይር', 'Change Password / PIN')),
trailing: const Icon(Icons.chevron_right),
onTap: () => showChangePinDialog(context),
),
],
),
),
const SizedBox(height: 16),
// Log Out
Card(
child: ListTile(
leading: const Icon(Icons.logout, color: Colors.red),
title: Text(
store.tr('ውጣ (Log Out)', 'Log Out'),
style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
),
onTap: () {
Navigator.pushAndRemoveUntil(
context,
MaterialPageRoute(builder: () => LoginPage(am: store.isAmharic, onLang: () {})),
(route) => false,
);
},
),
),
],
),
);
}
}
