import 'package:flutter/material.dart';
import 'store.dart';
import 'login.dart';
import 'sacco_info_view.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  // የብድር ማስያ ተለዋዋጮች
  double _calcPrincipal = 50000;
  int _calcMonths = 24;

  void _openSubmitReceiptDialog() {
    final store = AppStore.instance;
    final user = store.currentUser;
    if (user == null) return;

    String paymentType = 'Monthly Savings';
    final amountCtrl = TextEditingController(text: user.monthlyPlan.toStringAsFixed(0));
    final receiptNoCtrl = TextEditingController();
    final dateCtrl = TextEditingController(text: DateTime.now().toString().split(' ')[0]);
    bool photoAttached = false;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(store.tr('የባንክ ክፍያ ደረሰኝ ላክ', 'Submit Payment Receipt')),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: paymentType,
                  decoration: InputDecoration(
                    labelText: store.tr('የክፍያ ዓይነት', 'Payment Type'),
                    border: const OutlineInputBorder(),
                  ),
                  items: [
                    DropdownMenuItem(
                      value: 'Monthly Savings',
                      child: Text(store.tr('ወርሃዊ/ተጨማሪ ቁጠባ (ያለ ጣሪያ)', 'Monthly/Extra Savings (No Cap)')),
                    ),
                    DropdownMenuItem(
                      value: 'Share Purchase',
                      child: Text(store.tr('ተጨማሪ ዕጣ (1 ዕጣ = 1,000 ብር)', 'Additional Share (1 = 1,000 ETB)')),
                    ),
                    DropdownMenuItem(
                      value: 'Loan Repayment',
                      child: Text(store.tr('የብድር ክፍያ', 'Loan Repayment')),
                    ),
                  ],
                  onChanged: (v) => setDialogState(() => paymentType = v ?? 'Monthly Savings'),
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
                  controller: receiptNoCtrl,
                  decoration: InputDecoration(
                    labelText: store.tr('የደረሰኝ ቁጥር (Receipt No.)', 'Receipt / Ref Number'),
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: dateCtrl,
                  decoration: InputDecoration(
                    labelText: store.tr('የተከፈለበት ቀን', 'Payment Date'),
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () => setDialogState(() => photoAttached = true),
                  icon: Icon(
                    photoAttached ? Icons.check_circle : Icons.camera_alt,
                    color: const Color(0xFF00794C),
                  ),
                  label: Text(
                    photoAttached
                        ? store.tr('የደረሰኝ ፎቶ ተያይዟል ✓', 'Receipt Photo Attached ✓')
                        : store.tr('ቀኑና ቁጥሩ የሚታይበት ደረሰኝ ፎቶ ጫን', 'Upload Receipt Photo'),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(store.tr('ይቅር', 'Cancel')),
            ),
            ElevatedButton(
              onPressed: () {
                final amt = double.tryParse(amountCtrl.text.trim()) ?? 0;
                if (amt <= 0 || receiptNoCtrl.text.trim().isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        store.tr('እባክዎ ትክክለኛ የብር መጠንና የደረሰኝ ቁጥር ያስገቡ!', 'Enter valid amount & receipt number!'),
                      ),
                    ),
                  );
                  return;
                }
                store.submitReceipt(
                  PaymentReceipt(
                    id: 'REC-${DateTime.now().millisecondsSinceEpoch}',
                    memberId: user.memberId,
                    memberName: user.fullName,
                    type: paymentType,
                    amount: amt,
                    receiptNumber: receiptNoCtrl.text.trim(),
                    paymentDate: dateCtrl.text.trim(),
                    photoPath: photoAttached ? 'receipt.jpg' : 'no_photo',
                  ),
                );
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    backgroundColor: const Color(0xFF00794C),
                    content: Text(
                      store.tr('ደረሰኝዎ ለአስተዳዳሪ ማረጋገጫ ተልኳል!', 'Receipt submitted for Admin approval!'),
                    ),
                  ),
                );
              },
              child: Text(store.tr('ላክ', 'Submit')),
            ),
          ],
        ),
      ),
    );
  }

  void _openLoanRequestDialog() {
    final store = AppStore.instance;
    final user = store.currentUser;
    if (user == null) return;

    final amountCtrl = TextEditingController(text: '30000');
    final purposeCtrl = TextEditingController();
    final guarantorCtrl = TextEditingController(text: 'MLK/SAV/00102');
    int months = 24;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(store.tr('አዲስ የብድር ጥያቄ', 'New Loan Application')),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  store.tr(
                    'ከፍተኛ የብድር አቅምዎ (3x): ${user.loanCapacity.toStringAsFixed(2)} ብር',
                    'Your Max Loan Capacity (3x): ${user.loanCapacity.toStringAsFixed(2)} ETB',
                  ),
                  style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF00794C)),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: amountCtrl,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: store.tr('የሚፈለገው የብድር መጠን (ETB)', 'Requested Loan Amount'),
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<int>(
                  initialValue: months,
                  decoration: InputDecoration(
                    labelText: store.tr('የመክፈያ ጊዜ (በወራት)', 'Repayment Period (Months)'),
                    border: const OutlineInputBorder(),
                  ),
                  items: [12, 24, 36, 48, 60]
                      .map((m) => DropdownMenuItem(
                            value: m,
                            child: Text('$m ${store.tr("ወራት", "Months")}'),
                          ))
                      .toList(),
                  onChanged: (v) => setDialogState(() => months = v ?? 24),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: guarantorCtrl,
                  decoration: InputDecoration(
                    labelText: store.tr('የዋስ መለያ ቁጥር (Guarantor ID)', 'Guarantor Member ID'),
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: purposeCtrl,
                  decoration: InputDecoration(
                    labelText: store.tr('የብድሩ ዓላማ', 'Purpose of Loan'),
                    border: const OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(store.tr('ይቅር', 'Cancel')),
            ),
            ElevatedButton(
              onPressed: () {
                final amt = double.tryParse(amountCtrl.text.trim()) ?? 0;
                if (amt <= 0 || amt > user.loanCapacity) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      backgroundColor: Colors.red.shade700,
                      content: Text(
                        store.tr('የብድር መጠኑ ከአቅምዎ (3x) መብለጥ የለበትም!', 'Loan cannot exceed 3x savings capacity!'),
                      ),
                    ),
                  );
                  return;
                }
                store.submitLoanRequest(
                  LoanRequestItem(
                    id: 'LN-${DateTime.now().millisecondsSinceEpoch}',
                    memberId: user.memberId,
                    memberName: user.fullName,
                    amount: amt,
                    months: months,
                    loanType: 'Business / Personal (12% Declining)',
purpose: purposeCtrl.text.trim().isEmpty ? 'General' : purposeCtrl.text.trim(),
guarantorId: guarantorCtrl.text.trim(),
),
);
Navigator.pop(ctx);
ScaffoldMessenger.of(context).showSnackBar(
SnackBar(
backgroundColor: const Color(0xFF00794C),
content: Text(store.tr('የብድር ጥያቄዎ በተሳካ ሁኔታ ተልኳል!', 'Loan application submitted!')),
),
);
},
child: Text(store.tr('ጥያቄውን ላክ', 'Apply')),
),
],
),
),
);
}
// በሁሉም ገጾች ላይ የሚታይ የአባሉ መሰረታዊ መረጃ ባነር (ስም፣ ጾታ፣ መለያ ቁጥር፣ ዕድሜ)
Widget _buildMemberHeaderBanner(AppStore store, MemberModel user) {
return Container(
width: double.infinity,
padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
decoration: const BoxDecoration(
color: Color(0xFF0B3B2B),
border: Border(
bottom: BorderSide(color: Color(0xFFD4AF37), width: 2),
),
),
child: Row(
children: [
CircleAvatar(
radius: 22,
backgroundColor: const Color(0xFFD4AF37),
child: Text(
user.fullName.isNotEmpty ? user.fullName[0] : 'M',
style: const TextStyle(
color: Color(0xFF0B3B2B),
fontWeight: FontWeight.bold,
fontSize: 18,
),
),
),
const SizedBox(width: 12),
Expanded(
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
Text(
user.fullName,
style: const TextStyle(
color: Colors.white,
fontWeight: FontWeight.bold,
fontSize: 15,
),
overflow: TextOverflow.ellipsis,
),
const SizedBox(height: 4),
Wrap(
spacing: 8,
runSpacing: 4,
children: [
_infoChip('ID: ${user.memberId}'),
_infoChip('${store.tr("ጾታ", "Sex")}: ${user.gender}'),
_infoChip('${store.tr("ዕድሜ", "Age")}: ${user.age}'),
],
),
],
),
),
],
),
);
}
Widget _infoChip(String text) {
return Container(
padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
decoration: BoxDecoration(
color: Colors.white.withValues(alpha: 0.14),
borderRadius: BorderRadius.circular(8),
),
child: Text(
text,
style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w500),
),
);
}
@override
Widget build(BuildContext context) {
final store = AppStore.instance;
return AnimatedBuilder(
animation: store,
builder: (context, _) {
final user = store.currentUser ?? store.members.first;
final List pages = [
_buildDashboardTab(store, user),
_buildStatementTab(store, user),
_buildLoanTab(store, user),
_buildProfileTab(store, user),
];
return Scaffold(
appBar: AppBar(
title: Row(
children: [
const Icon(Icons.anchor_rounded, color: Color(0xFFD4AF37)),
const SizedBox(width: 8),
Text(
store.tr('መልሕቅ SACCOS', 'MELHIK SACCOS'),
style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
),
],
),
actions: [
// የዓይን መደበቂያ (Hide/Show Balance)
IconButton(
tooltip: store.tr('ሒሳብ ደብቅ/አሳይ', 'Hide/Show Balance'),
icon: Icon(store.hideBalance ? Icons.visibility_off : Icons.visibility),
onPressed: () => store.toggleHideBalance(),
),
// በሁሉም ገጽ የሚሰራ የቋንቋ መቀየሪያ
Padding(
padding: const EdgeInsets.only(right: 8),
child: InkWell(
onTap: () => store.toggleLanguage(),
borderRadius: BorderRadius.circular(18),
child: Container(
padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
decoration: BoxDecoration(
color: Colors.white.withValues(alpha: 0.18),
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
// በሁሉም ገጽ ላይ የሚታይ የአባሉ መሰረታዊ መረጃ
_buildMemberHeaderBanner(store, user),
Expanded(child: pages[_selectedIndex]),
],
),
bottomNavigationBar: BottomNavigationBar(
currentIndex: _selectedIndex,
selectedItemColor: const Color(0xFF00794C),
unselectedItemColor: Colors.grey,
type: BottomNavigationBarType.fixed,
onTap: (idx) => setState(() => _selectedIndex = idx),
items: [
BottomNavigationBarItem(
icon: const Icon(Icons.dashboard_rounded),
label: store.tr('ዋና ገጽ', 'Home'),
),
BottomNavigationBarItem(
icon: const Icon(Icons.receipt_long_rounded),
label: store.tr('እንቅስቃሴ', 'Statement'),
),
BottomNavigationBarItem(
icon: const Icon(Icons.calculate_rounded),
label: store.tr('ብድርና ማስያ', 'Loans'),
),
BottomNavigationBarItem(
icon: const Icon(Icons.person_rounded),
label: store.tr('ፕሮፋይል', 'Profile'),
),
],
),
);
},
);
}
// 1. ዋና ገጽ (Dashboard Tab)
Widget _buildDashboardTab(AppStore store, MemberModel user) {
return SingleChildScrollView(
padding: const EdgeInsets.all(16),
child: Column(
crossAxisAlignment: CrossAxisAlignment.stretch,
children: [
// የቁጠባ እና ዕጣ ዋና ካርድ
Container(
padding: const EdgeInsets.all(20),
decoration: BoxDecoration(
gradient: const LinearGradient(
colors: [Color(0xFF00794C), Color(0xFF0B3B2B)],
begin: Alignment.topLeft,
end: Alignment.bottomRight,
),
borderRadius: BorderRadius.circular(20),
boxShadow: [
BoxShadow(
color: const Color(0xFF00794C).withValues(alpha: 0.3),
blurRadius: 12,
offset: const Offset(0, 6),
),
],
),
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
Row(
mainAxisAlignment: MainAxisAlignment.spaceBetween,
children: [
Text(
store.tr('ጠቅላላ የቁጠባ ሒሳብ (ያለ ጣሪያ)', 'Total Savings (No Max Cap)'),
style: const TextStyle(color: Colors.white70, fontSize: 13),
),
Container(
padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
decoration: BoxDecoration(
color: const Color(0xFFD4AF37),
borderRadius: BorderRadius.circular(10),
),
child: Text(
store.tr('5% ዓመታዊ ወለድ', '5% Annual Interest'),
style: const TextStyle(
color: Color(0xFF0B3B2B),
fontWeight: FontWeight.bold,
fontSize: 11,
),
),
),
],
),
const SizedBox(height: 8),
Text(
store.formatMoney(user.savings),
style: const TextStyle(
color: Colors.white,
fontSize: 28,
fontWeight: FontWeight.bold,
),
),
const Divider(color: Colors.white24, height: 24),
Row(
mainAxisAlignment: MainAxisAlignment.spaceBetween,
children: [
Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
Text(
store.tr('የአክሲዮን ዕጣ (${(user.shares / 1000).toStringAsFixed(0)} ዕጣ)', 'Total Shares'),
style: const TextStyle(color: Colors.white70, fontSize: 12),
),
const SizedBox(height: 2),
Text(
store.formatMoney(user.shares),
style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
),
],
),
Column(
crossAxisAlignment: CrossAxisAlignment.end,
children: [
Text(
store.tr('የብድር አቅም (3x)', 'Loan Capacity (3x)'),
style: const TextStyle(color: Colors.white70, fontSize: 12),
),
const SizedBox(height: 2),
Text(
store.formatMoney(user.loanCapacity),
style: const TextStyle(
color: Color(0xFFD4AF37),
fontWeight: FontWeight.bold,
fontSize: 15,
),
),
],
),
],
),
],
),
),
const SizedBox(height: 16),
// ፈጣን ተግባራት (Quick Actions)
Row(
children: [
Expanded(
child: ElevatedButton.icon(
style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14)),
onPressed: openSubmitReceiptDialog,
icon: const Icon(Icons.upload_file),
label: Text(store.tr('የክፍያ ደረሰኝ ላክ', 'Upload Receipt')),
),
),
const SizedBox(width: 10),
Expanded(
child: OutlinedButton.icon(
style: OutlinedButton.styleFrom(
padding: const EdgeInsets.symmetric(vertical: 14),
side: const BorderSide(color: Color(0xFF00794C)),
backgroundColor: Colors.white,
),
onPressed: () {
Navigator.push(
context,
MaterialPageRoute(builder: () => const SaccoInfoScreen()),
);
},
icon: const Icon(Icons.info_outline, color: Color(0xFF00794C)),
label: Text(
store.tr('ስለ መልሕቅ & መመሪያ', 'About Melhik'),
style: const TextStyle(color: Color(0xFF00794C), fontWeight: FontWeight.bold),
),
),
),
],
),
const SizedBox(height: 20),
// የፋይናንስ ማጠቃለያ ካርዶች
Text(
store.tr('የአባልነት ሒሳብ ማጠቃለያ', 'Account Summary'),
style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0B3B2B)),
),
const SizedBox(height: 10),
_summaryTile(
Icons.savings_outlined,
store.tr('ዓመታዊ የሚጠበቅ የቁጠባ ወለድ (5%)', 'Estimated Annual Interest (5%)'),
store.formatBirr(user.savingsInterest),
),
_summaryTile(
Icons.calendar_month_outlined,
store.tr('ወርሃዊ የቁጠባ ዕቅድ (ዝቅተኛ 500 ብር)', 'Monthly Saving Plan (Min 500)'),
store.formatBirr(user.monthlyPlan),
),
_summaryTile(
Icons.account_balance_wallet_outlined,
store.tr('ቀሪ የብድር ዕዳ', 'Remaining Loan Balance'),
store.formatBirr(user.remainingLoan),
),
],
),
);
}
Widget _summaryTile(IconData icon, String title, String value) {
return Card(
margin: const EdgeInsets.only(bottom: 10),
shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
child: ListTile(
leading: CircleAvatar(
backgroundColor: const Color(0xFF00794C).withValues(alpha: 0.1),
child: Icon(icon, color: const Color(0xFF00794C)),
),
title: Text(title, style: const TextStyle(fontSize: 13, color: Colors.black87)),
trailing: Text(
value,
style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF0B3B2B)),
),
),
);
}
// 2. እንቅስቃሴ (Statement Tab)
Widget _buildStatementTab(AppStore store, MemberModel user) {
final userReceipts = store.receipts.where((r) => r.memberId == user.memberId).toList();
return Padding(
padding: const EdgeInsets.all(16),
child: Column(
crossAxisAlignment: CrossAxisAlignment.stretch,
children: [
Row(
mainAxisAlignment: MainAxisAlignment.spaceBetween,
children: [
Text(
store.tr('የክፍያ እና ደረሰኝ ታሪክ', 'Payment & Receipt History'),
style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
),
ElevatedButton.icon(
onPressed: _openSubmitReceiptDialog,
icon: const Icon(Icons.add, size: 18),
label: Text(store.tr('አዲስ ደረሰኝ', 'New Receipt')),
),
],
),
const SizedBox(height: 12),
Expanded(
child: userReceipts.isEmpty
? Center(
child: Text(
store.tr(
'እስካሁን የተላከ የክፍያ ደረሰኝ የለም። «አዲስ ደረሰኝ» የሚለውን ተጭነው ይላኩ።',
'No payment receipts yet. Tap "New Receipt" to submit.',
),
textAlign: TextAlign.center,
style: const TextStyle(color: Colors.black54),
),
)
: ListView.builder(
itemCount: userReceipts.length,
itemBuilder: (context, index) {
final item = userReceipts[index];
final isApproved = item.status == 'Approved';
return Card(
shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
child: ListTile(
leading: Icon(
isApproved ? Icons.check_circle : Icons.hourglass_top,
color: isApproved ? const Color(0xFF00794C) : Colors.orange,
),
title: Text(
'${item.type} - ${store.formatBirr(item.amount)}',
style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
),
subtitle: Text(
'${store.tr("ደረሰኝ ቁጥር", "Ref")}: ${item.receiptNumber} | ${store.tr("ቀን", "Date")}: ${item.paymentDate}',
style: const TextStyle(fontSize: 12),
),
trailing: Chip(
label: Text(
item.status,
style: const TextStyle(fontSize: 11, color: Colors.white),
),
backgroundColor: isApproved ? const Color(0xFF00794C) : Colors.orange,
),
),
);
},
),
),
],
),
);
}
// 3. ብድር እና የወለድ ንጽጽር ማስያ (Loans & Interest Comparison Calculator)
Widget _buildLoanTab(AppStore store, MemberModel user) {
final calc = store.calculateLoanComparison(_calcPrincipal, _calcMonths);
return SingleChildScrollView(
padding: const EdgeInsets.all(16),
child: Column(
crossAxisAlignment: CrossAxisAlignment.stretch,
children: [
ElevatedButton.icon(
style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14)),
onPressed: _openLoanRequestDialog,
icon: const Icon(Icons.request_quote),
label: Text(store.tr('አዲስ ብድር ይጠይቁ (እስከ 3x)', 'Apply for a Loan (Up to 3x)')),
),
const SizedBox(height: 18),
// የወለድ ንጽጽር ማስያ ካርድ
Container(
padding: const EdgeInsets.all(16),
decoration: BoxDecoration(
color: Colors.white,
borderRadius: BorderRadius.circular(18),
border: Border.all(color: const Color(0xFF00794C).withValues(alpha: 0.3)),
),
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
Text(
store.tr(
'የብድር እና የወለድ ንጽጽር ማስያ (12% በቀሪ ሒሳብ vs Flat Rate)',
'Loan & Interest Comparison (12% Declining vs Flat)',
),
style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF0B3B2B)),
),
const SizedBox(height: 12),
Text(
'${store.tr("የብድር መጠን", "Loan Amount")}: ${_calcPrincipal.toStringAsFixed(0)} ${store.tr("ብር", "ETB")}',
style: const TextStyle(fontWeight: FontWeight.w600),
),
Slider(
value: _calcPrincipal,
min: 5000,
max: 500000,
divisions: 99,
activeColor: const Color(0xFF00794C),
onChanged: (v) => setState(() => _calcPrincipal = v),
),
Text(
'${store.tr("የመክፈያ ጊዜ", "Duration")}: $_calcMonths ${store.tr("ወራት", "Months")}',
style: const TextStyle(fontWeight: FontWeight.w600),
),
Slider(
value: _calcMonths.toDouble(),
min: 6,
max: 60,
divisions: 9,
activeColor: const Color(0xFF00794C),
onChanged: (v) => setState(() => _calcMonths = v.round()),
),
const Divider(),
_calcRow(
store.tr('ወርሃዊ ክፍያ (መልሕቅ 12% በቀሪ ሒሳብ)', 'Monthly Payment (Declining)'),
'${calc['monthly']!.toStringAsFixed(2)} ${store.tr("ብር", "ETB")}',
highlight: true,
),
_calcRow(
store.tr('ጠቅላላ ወለድ (በቀሪ ሒሳብ 12%)', 'Total Interest (Declining 12%)'),
'${calc['decliningInterest']!.toStringAsFixed(2)} ${store.tr("ብር", "ETB")}',
),
_calcRow(
store.tr('ጠቅላላ ወለድ (በዋናው ገንዘብ / Flat Rate 12%)', 'Total Interest (Flat Rate 12%)'),
'${calc['flatInterest']!.toStringAsFixed(2)} ${store.tr("ብር", "ETB")}',
),
const SizedBox(height: 10),
Container(
padding: const EdgeInsets.all(12),
decoration: BoxDecoration(
color: const Color(0xFF00794C).withValues(alpha: 0.1),
borderRadius: BorderRadius.circular(12),
),
child: Row(
children: [
const Icon(Icons.savings, color: Color(0xFF00794C)),
const SizedBox(width: 10),
Expanded(
child: Text(
store.tr(
'በመልሕቅ በቀሪ ሒሳብ በመክፈልዎ ${calc['savedBirr']!.toStringAsFixed(2)} ብር (${calc['savedPercent']!.toStringAsFixed(1)}%) ወለድ ይቆጥባሉ!',
'You save ${calc['savedBirr']!.toStringAsFixed(2)} ETB (${calc['savedPercent']!.toStringAsFixed(1)}%) in interest!',
),
style: const TextStyle(
fontWeight: FontWeight.bold,
color: Color(0xFF00794C),
fontSize: 13,
),
),
),
],
),
),
],
),
),
],
),
);
}
Widget _calcRow(String label, String val, {bool highlight = false}) {
return Padding(
padding: const EdgeInsets.symmetric(vertical: 4),
child: Row(
mainAxisAlignment: MainAxisAlignment.spaceBetween,
children: [
Expanded(child: Text(label, style: const TextStyle(fontSize: 13))),
Text(
val,
style: TextStyle(
fontWeight: FontWeight.bold,
fontSize: 14,
color: highlight ? const Color(0xFF00794C) : Colors.black87,
),
),
],
),
);
}
// 4. ፕሮፋይል (Profile Tab - የአባል እና የወራሽ ሙሉ መረጃ)
Widget _buildProfileTab(AppStore store, MemberModel user) {
return SingleChildScrollView(
padding: const EdgeInsets.all(16),
child: Column(
crossAxisAlignment: CrossAxisAlignment.stretch,
children: [
Card(
shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
child: Padding(
padding: const EdgeInsets.all(16),
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
Text(
store.tr('የአባሉ ሙሉ መረጃ (Fayda Verified)', 'Member Full Profile (Fayda Verified)'),
style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF00794C)),
),
const Divider(),
_profileRow(store.tr('ሙሉ ስም', 'Full Name'), user.fullName),
_profileRow(store.tr('የአባል መለያ ቁጥር', 'Member ID'), user.memberId),
_profileRow(store.tr('የፋይዳ መታወቂያ (FAN)', 'Fayda FAN'), user.faydaId),
_profileRow(store.tr('ጾታ', 'Gender'), user.gender),
_profileRow(store.tr('የልደት ቀን እና ዕድሜ', 'DOB & Age'), '${user.dob} (${user.age})'),
_profileRow(store.tr('ስልክ ቁጥር', 'Phone'), user.phone),
_profileRow(store.tr('አድራሻ', 'Address'), user.address),
_profileRow(store.tr('የሥራ መስክ', 'Job Sector'), user.jobSector),
],
),
),
),
const SizedBox(height: 12),
Card(
shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
child: Padding(
padding: const EdgeInsets.all(16),
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
Text(
store.tr('የሕጋዊ ወራሽ ሙሉ መረጃ (Beneficiary)', 'Legal Beneficiary Details'),
style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF00794C)),
),
const Divider(),
_profileRow(store.tr('የወራሽ ሙሉ ስም', 'Beneficiary Name'), user.kinName),
_profileRow(store.tr('ዝምድና', 'Relationship'), user.kinRel),
_profileRow(store.tr('የወራሽ ፋይዳ (FAN)', 'Beneficiary Fayda'), user.kinFaydaId),
_profileRow(store.tr('የወራሽ ጾታ እና ዕድሜ', 'Sex & Age'), '${user.kinGender} (${user.kinAge})'),
profileRow(store.tr('የወራሽ ስልክ ቁጥር', 'Beneficiary Phone'), user.kinPhone),
],
),
),
),
const SizedBox(height: 16),
ElevatedButton.icon(
style: ElevatedButton.styleFrom(
backgroundColor: Colors.red.shade700,
padding: const EdgeInsets.symmetric(vertical: 14),
),
onPressed: () {
Navigator.pushAndRemoveUntil(
context,
MaterialPageRoute(builder: () => const LoginScreen()),
(route) => false,
);
},
icon: const Icon(Icons.logout),
label: Text(store.tr('ውጣ (Logout)', 'Logout')),
),
],
),
);
}
Widget _profileRow(String label, String value) {
return Padding(
padding: const EdgeInsets.symmetric(vertical: 6),
child: Row(
mainAxisAlignment: MainAxisAlignment.spaceBetween,
children: [
Text(label, style: const TextStyle(color: Colors.black54, fontSize: 13)),
Flexible(
child: Text(
value,
textAlign: TextAlign.end,
style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
),
),
],
),
);
}
}
// === END OF home.dart ===

