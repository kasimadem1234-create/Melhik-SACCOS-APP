import 'package:flutter/material.dart';
import 'store.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  int _tabIndex = 0;

  void _openAddExpenseDialog() {
    final store = AppStore.instance;
    final reasonCtrl = TextEditingController();
    final amountCtrl = TextEditingController();
    final authCtrl = TextEditingController(text: 'ሥራ አመራር ቦርድ (Board)');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(store.tr('አዲስ የማኅበር ወጪ መዝግብ', 'Record SACCOS Expense')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: reasonCtrl,
              decoration: InputDecoration(
                labelText: store.tr('የወጪው ምክንያት', 'Expense Reason'),
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: amountCtrl,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: store.tr('የብር መጠን (ETB)', 'Amount (ETB)'),
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: authCtrl,
              decoration: InputDecoration(
                labelText: store.tr('ያጸደቀው አካል', 'Authorized By'),
                border: const OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(store.tr('ይቅር', 'Cancel')),
          ),
          ElevatedButton(
            onPressed: () {
              final amt = double.tryParse(amountCtrl.text.trim()) ?? 0;
              if (reasonCtrl.text.trim().isNotEmpty && amt > 0) {
                store.addExpense(reasonCtrl.text.trim(), amt, authCtrl.text.trim());
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    backgroundColor: const Color(0xFF00794C),
                    content: Text(store.tr('ወጪው በትክክል ተመዝግቧል!', 'Expense recorded!')),
                  ),
                );
              }
            },
            child: Text(store.tr('መዝግብ', 'Save')),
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
        final user = store.currentUser;

        final List<Widget> tabs = [
          _buildOverviewTab(store),
          _buildReceiptsTab(store),
          _buildLoansTab(store),
          _buildMembersTab(store),
        ];

        return Scaffold(
          appBar: AppBar(
            title: Text(store.tr('የአስተዳዳሪ (Admin) ዳሽቦርድ', 'Admin Dashboard')),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 10),
                child: InkWell(
                  onTap: () => store.toggleLanguage(),
                  borderRadius: BorderRadius.circular(18),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.18),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: Colors.white70),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.language, size: 15, color: Colors.white),
                        const SizedBox(width: 4),
                        Text(
                          store.isAmharic ? 'EN' : 'አማ',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          body: Column(
            children: [
              if (user != null)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: const BoxDecoration(
                    color: Color(0xFF0B3B2B),
                    border: Border(
                      bottom: BorderSide(color: Color(0xFFD4AF37), width: 2),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${store.tr("ተጠቃሚ", "Operator")}: ${user.fullName}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Wrap(
                        spacing: 10,
                        children: [
                          Text(
                            'ID: ${user.memberId}',
                            style: const TextStyle(color: Color(0xFFD4AF37), fontSize: 12),
                          ),
                          Text(
                            '${store.tr("ጾታ", "Sex")}: ${user.gender}',
                            style: const TextStyle(color: Colors.white70, fontSize: 12),
                          ),
                          Text(
                            '${store.tr("ዕድሜ", "Age")}: ${user.age}',
                            style: const TextStyle(color: Colors.white70, fontSize: 12),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              Expanded(child: tabs[_tabIndex]),
            ],
          ),
          bottomNavigationBar: BottomNavigationBar(
            currentIndex: _tabIndex,
            selectedItemColor: const Color(0xFF00794C),
            unselectedItemColor: Colors.grey,
            type: BottomNavigationBarType.fixed,
            onTap: (i) => setState(() => _tabIndex = i),
            items: [
              BottomNavigationBarItem(
                icon: const Icon(Icons.analytics_outlined),
                label: store.tr('ካፒታል', 'Capital'),
              ),
              BottomNavigationBarItem(
                icon: const Icon(Icons.receipt_outlined),
                label: store.tr('ደረሰኞች', 'Receipts'),
              ),
              BottomNavigationBarItem(
                icon: const Icon(Icons.request_quote_outlined),
                label: store.tr('ብድሮች', 'Loans'),
              ),
              BottomNavigationBarItem(
                icon: const Icon(Icons.groups_outlined),
                label: store.tr('አባላት', 'Members'),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildOverviewTab(AppStore store) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFF00794C),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  store.tr('የማኅበሩ የተጣራ ጠቅላላ ካፒታል', 'Net SACCOS Capital'),
                  style: const TextStyle(color: Colors.white70, fontSize: 13),
                ),
                const SizedBox(height: 6),
                Text(
                  'ETB ${store.netTotalCapital.toStringAsFixed(2)}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '${store.tr("ንቁ አባላት ብዛት", "Active Members")}: ${store.activeMembersCount}',
                  style: const TextStyle(color: Color(0xFFD4AF37), fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _statRow(
            store.tr('ጠቅላላ የአባላት ቁጠባ (ያለ ጣሪያ)', 'Total Member Savings'),
            'ETB ${store.totalMemberSavings.toStringAsFixed(2)}',
          ),
          _statRow(
            store.tr('ጠቅላላ የአክሲዮን ዕጣ (1 ዕጣ = 1,000)', 'Total Member Shares'),
            'ETB ${store.totalMemberShares.toStringAsFixed(2)}',
          ),
          _statRow(
            store.tr('የመመዝገቢያ ገቢ (1,000 × አባላት)', 'Registration Fees (1,000 × Members)'),
            'ETB ${store.totalRegistrationFees.toStringAsFixed(2)}',
          ),
          _statRow(
            store.tr('የአገልግሎት ክፍያ ገቢ (30 × አባላት)', 'Service Fees (30 × Members)'),
            'ETB ${store.totalServiceFees.toStringAsFixed(2)}',
          ),
          _statRow(
            store.tr('ጠቅላላ ወጪዎች', 'Total Expenses'),
            '- ETB ${store.totalExpenses.toStringAsFixed(2)}',
            isNegative: true,
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
const Divider(),
Align(
alignment: Alignment.centerLeft,
child: Text(
'${store.tr("ሕጋዊ ወራሽ", "Beneficiary")}: ${m.kinName} (${m.kinRel}) | ${store.tr("ጾታ", "Sex")}: ${m.kinGender} | ${store.tr("ዕድሜ", "Age")}: ${m.kinAge} | ${m.kinPhone}',
style: const TextStyle(fontSize: 12, color: Colors.black87),
),
),
],
),
);
},
);
}
}
