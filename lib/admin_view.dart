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
                child: ElevatedButton.icon(
onPressed: _openAddExpenseDialog,
icon: const Icon(Icons.remove_circle_outline),
label: Text(store.tr('ወጪ መዝግብ', 'Add Expense')),
),
),
const SizedBox(width: 10),
Expanded(
child: OutlinedButton.icon(
onPressed: () {
ScaffoldMessenger.of(context).showSnackBar(
SnackBar(
backgroundColor: const Color(0xFF00794C),
content: Text(
store.tr(
'የExcel እና PDF ሪፖርት ተዘጋጅቷል!',
'Excel & PDF financial report generated!',
),
),
),
);
},
icon: const Icon(Icons.file_download, color: Color(0xFF00794C)),
label: Text(
store.tr('Excel / PDF አውጣ', 'Export Excel/PDF'),
style: const TextStyle(color: Color(0xFF00794C)),
),
),
),
],
),
],
),
);
}
Widget _statRow(String label, String val, {bool isNegative = false}) {
return Card(
margin: const EdgeInsets.only(bottom: 8),
child: ListTile(
title: Text(label, style: const TextStyle(fontSize: 13)),
trailing: Text(
val,
style: TextStyle(
fontWeight: FontWeight.bold,
fontSize: 14,
color: isNegative ? Colors.red.shade700 : const Color(0xFF0B3B2B),
),
),
),
);
}
Widget _buildReceiptsTab(AppStore store) {
if (store.receipts.isEmpty) {
return Center(
child: Text(store.tr('እስካሁን የተላከ የክፍያ ደረሰኝ የለም።', 'No receipts submitted yet.')),
);
}
return ListView.builder(
padding: const EdgeInsets.all(16),
itemCount: store.receipts.length,
itemBuilder: (context, index) {
final r = store.receipts[index];
final isPending = r.status == 'Pending';
return Card(
margin: const EdgeInsets.only(bottom: 10),
child: Padding(
padding: const EdgeInsets.all(12),
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
Row(
mainAxisAlignment: MainAxisAlignment.spaceBetween,
children: [
Text(
'${r.memberName} (${r.memberId})',
style: const TextStyle(fontWeight: FontWeight.bold),
),
Chip(
label: Text(
r.status,
style: const TextStyle(color: Colors.white, fontSize: 11),
),
backgroundColor: isPending ? Colors.orange : const Color(0xFF00794C),
),
],
),
Text('${r.type} • ETB ${r.amount.toStringAsFixed(2)}'),
Text(
'${store.tr("ደረሰኝ ቁጥር", "Receipt No")}: ${r.receiptNumber} | ${store.tr("ቀን", "Date")}: ${r.paymentDate}',
style: const TextStyle(fontSize: 12, color: Colors.black54),
),
if (isPending) ...[
const SizedBox(height: 8),
Align(
alignment: Alignment.centerRight,
child: ElevatedButton.icon(
onPressed: () => store.approveReceipt(r.id),
icon: const Icon(Icons.check, size: 18),
label: Text(store.tr('አጽድቅ (Approve)', 'Approve')),
),
),
],
],
),
),
);
},
);
}
Widget _buildLoansTab(AppStore store) {
if (store.loanRequests.isEmpty) {
return Center(
child: Text(store.tr('እስካሁን የቀረበ የብድር ጥያቄ የለም።', 'No loan requests yet.')),
);
}
return ListView.builder(
padding: const EdgeInsets.all(16),
itemCount: store.loanRequests.length,
itemBuilder: (context, index) {
final l = store.loanRequests[index];
final isPending = l.status == 'Pending';
return Card(
margin: const EdgeInsets.only(bottom: 10),
child: Padding(
padding: const EdgeInsets.all(12),
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
Row(
mainAxisAlignment: MainAxisAlignment.spaceBetween,
children: [
Text(
'${l.memberName} (${l.memberId})',
style: const TextStyle(fontWeight: FontWeight.bold),
),
Chip(
label: Text(
l.status,
style: const TextStyle(color: Colors.white, fontSize: 11),
),
backgroundColor: isPending ? Colors.orange : const Color(0xFF00794C),
),
],
),
Text('ETB ${l.amount.toStringAsFixed(2)} • ${l.months} ${store.tr("ወራት", "Months")}'),
Text(
'${store.tr("ዋስ (Guarantor)", "Guarantor")}: ${l.guarantorId} | ${store.tr("ዓላማ", "Purpose")}: ${l.purpose}',
style: const TextStyle(fontSize: 12, color: Colors.black54),
),
if (isPending) ...[
const SizedBox(height: 8),
Align(
alignment: Alignment.centerRight,
child: ElevatedButton.icon(
onPressed: () => store.approveLoan(l.id),
icon: const Icon(Icons.verified, size: 18),
label: Text(store.tr('ብድሩን አጽድቅ', 'Approve Loan')),
),
),
],
],
),
),
);
},
);
}
Widget _buildMembersTab(AppStore store) {
return ListView.builder(
padding: const EdgeInsets.all(16),
itemCount: store.members.length,
itemBuilder: (context, index) {
final m = store.members[index];
return Card(
margin: const EdgeInsets.only(bottom: 10),
child: ExpansionTile(
leading: CircleAvatar(
backgroundColor: const Color(0xFF00794C),
child: Text(
m.fullName.isNotEmpty ? m.fullName.substring(0, 1) : 'M',
style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
),
),
title: Text(m.fullName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
subtitle: Text('${m.memberId} • ${m.gender} • ${store.tr("ዕድሜ", "Age")}: ${m.age}'),
childrenPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
children: [
Row(
mainAxisAlignment: MainAxisAlignment.spaceBetween,
children: [
Text('${store.tr("ፋይዳ (FAN)", "Fayda")}: ${m.faydaId}'),
Text('${store.tr("ስልክ", "Phone")}: ${m.phone}'),
],
),
const SizedBox(height: 6),
Row(
mainAxisAlignment: MainAxisAlignment.spaceBetween,
children: [
Text('${store.tr("ቁጠባ", "Savings")}: ETB ${m.savings.toStringAsFixed(0)}'),
Text('${store.tr("ዕጣ", "Shares")}: ETB ${m.shares.toStringAsFixed(0)}'),
],
),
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
// === END OF admin_view.dart ===

