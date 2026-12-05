import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'store.dart';

class SaccoInfoScreen extends StatelessWidget {
  const SaccoInfoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = AppStore.instance;

    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final user = store.currentUser;

        return Scaffold(
          appBar: AppBar(
            title: Text(store.tr('ስለ መልሕቅ SACCOS እና መመሪያዎች', 'About Melhik & Policies')),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 10),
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
              // በሁሉም ገጽ ላይ የሚታይ የአባሉ መሰረታዊ መረጃ ባነር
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
                        user.fullName,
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

              // ዋና ይዘት
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // 1. የአባልነት ክፍያዎች እና የቁጠባ መመሪያ
                      _sectionCard(
                        title: store.tr(
                          '1. የአባልነት ክፍያዎች እና ያለ ጣሪያ ቁጠባ',
                          '1. Membership Fees & Unlimited Savings',
                        ),
                        icon: Icons.account_balance_wallet,
                        children: [
                          _bulletRow(
                            store.tr('የመመዝገቢያ ክፍያ (አንድ ጊዜ)', 'Registration Fee (One-time)'),
                            '1,000.00 ${store.tr("ብር", "ETB")}',
                          ),
                          _bulletRow(
                            store.tr('የአገልግሎት ክፍያ', 'Service Fee'),
                            '30.00 ${store.tr("ብር", "ETB")}',
                          ),
                          _bulletRow(
                            store.tr('የአክሲዮን ዕጣ (1 ዕጣ)', 'Share Value (1 Share)'),
                            '1,000.00 ${store.tr("ብር", "ETB")}',
                          ),
                          _bulletRow(
                            store.tr('ወርሃዊ ዝቅተኛ ቁጠባ', 'Minimum Monthly Saving'),
                            '500.00 ${store.tr("ብር", "ETB")}',
                          ),
                          _bulletRow(
                            store.tr('ከፍተኛ የቁጠባ ገደብ', 'Maximum Saving Limit'),
                            store.tr('ያለ ጣሪያ (Unlimited)', 'Unlimited (No Cap)'),
                          ),
                          _bulletRow(
                            store.tr('የቁጠባ ዓመታዊ ወለድ', 'Annual Savings Interest'),
                            '5.0%',
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // 2. የብድር ወለድ ንጽጽር ሰንጠረዥ (Declining vs Flat Rate)
                      _sectionCard(
                        title: store.tr(
                          '2. የብድር ወለድ ንጽጽር (100,000 ብር ለ24 ወራት ምሳሌ)',
                          '2. Interest Comparison (100,000 ETB for 24 Months)',
                        ),
                        icon: Icons.compare_arrows,
                        children: [
                          Text(
                            store.tr(
                              'መልሕቅ SACCOS ወለድ የሚያሰላው በቀሪ ሒሳብ (Declining Balance 12%) ብቻ ስለሆነ ብድርዎን በከፈሉ ቁጥር ወለዱ እየቀነሰ ይሄዳል፦',
                              'Melhik calculates 12% interest on the declining balance only, meaning your interest drops every month as you repay:',
                            ),
                            style: const TextStyle(fontSize: 13, color: Colors.black87, height: 1.4),
                          ),
                          const SizedBox(height: 12),
                          Table(
                            border: TableBorder.all(color: Colors.grey.shade300),
                            children: [
                              TableRow(
                                decoration: const BoxDecoration(color: Color(0xFF00794C)),
                                children: [
                                  _tableCell(store.tr('መለኪያ', 'Criteria'), isHeader: true),
                                  _tableCell(store.tr('መልሕቅ (በቀሪ ሒሳብ)', 'Melhik (Declining)'), isHeader: true),
                                  _tableCell(store.tr('ሌሎች (Flat Rate)', 'Others (Flat)'), isHeader: true),
                                ],
                              ),
                              TableRow(
                                children: [
                                  _tableCell(store.tr('ዓመታዊ ወለድ', 'Annual Rate')),
                                  _tableCell('12%'),
                                  _tableCell('12%'),
                                ],
                              ),
                              TableRow(
                                children: [
                                  _tableCell(store.tr('ጠቅላላ ወለድ (2 ዓመት)', 'Total Interest')),
                                  _tableCell('12,976.34 ${store.tr("ብር", "ETB")}', highlight: true),
                                  _tableCell('24,000.00 ${store.tr("ብር", "ETB")}'),
                                ],
                              ),
                              TableRow(
                                children: [
                                  _tableCell(store.tr('የአባሉ ትርፍ / ቁጠባ', 'Your Savings')),
                                  _tableCell('11,023.66 ${store.tr("ብር", "ETB")} (45.9%)', highlight: true),
                                  _tableCell('0.00 ${store.tr("ብር", "ETB")}'),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // 3. የማኅበሩ ቴሌግራም እና መገናኛ አድራሻ
                      _sectionCard(
                        title: store.tr('3. የመልሕቅ ኦፊሴላዊ ቴሌግራም እና አድራሻ', '3. Official Telegram & Contact'),
                        icon: Icons.send_rounded,
                        children: [
                          Text(
                            store.tr(
                              'ወቅታዊ የማኅበሩን መረጃዎች፣ የስብሰባ ጥሪዎች እና መመሪያዎች በኦፊሴላዊ የቴሌግራም ገጻችን ይከታተሉ፦',
                              'Follow official announcements, meeting notices, and updates on our Telegram channel:',
                            ),
                            style: const TextStyle(fontSize: 13, height: 1.4),
                          ),
                          const SizedBox(height: 10),
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: const Color(0xFF00794C).withValues(alpha: 0.08),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
mainAxisAlignment: MainAxisAlignment.spaceBetween,
children: [
const Expanded(
child: Text(
't.me',
style: TextStyle(
fontWeight: FontWeight.bold,
color: Color(0xFF00794C),
),
),
),
IconButton(
icon: const Icon(Icons.copy, color: Color(0xFF00794C)),
onPressed: () {
Clipboard.setData(
const ClipboardData(text: 't.me'),
);
ScaffoldMessenger.of(context).showSnackBar(
SnackBar(
content: Text(
store.tr('የቴሌግራም ሊንክ ኮፒ ተደርጓል!', 'Telegram link copied!'),
),
),
);
},
),
],
),
),
const SizedBox(height: 10),
_bulletRow(
store.tr('ዋና ቢሮ አድራሻ', 'Head Office'),
store.tr('አዲስ አበባ፣ ኢትዮጵያ', 'Addis Ababa, Ethiopia'),
),
_bulletRow(
store.tr('የደንበኞች አገልግሎት ስልክ', 'Support Phone'),
'+251 920 714 309',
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
},
);
}
Widget _sectionCard({
required String title,
required IconData icon,
required List children,
}) {
return Card(
shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
child: Padding(
padding: const EdgeInsets.all(16),
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
Row(
children: [
Icon(icon, color: const Color(0xFF00794C)),
const SizedBox(width: 8),
Expanded(
child: Text(
title,
style: const TextStyle(
fontWeight: FontWeight.bold,
fontSize: 15,
color: Color(0xFF0B3B2B),
),
),
),
],
),
const Divider(height: 20),
...children,
],
),
),
);
}
Widget _bulletRow(String label, String value) {
return Padding(
padding: const EdgeInsets.symmetric(vertical: 5),
child: Row(
mainAxisAlignment: MainAxisAlignment.spaceBetween,
children: [
Expanded(child: Text(label, style: const TextStyle(fontSize: 13, color: Colors.black87))),
Text(
value,
style: const TextStyle(
fontWeight: FontWeight.bold,
fontSize: 13,
color: Color(0xFF00794C),
),
),
],
),
);
}
Widget _tableCell(String text, {bool isHeader = false, bool highlight = false}) {
return Padding(
padding: const EdgeInsets.all(8.0),
child: Text(
text,
textAlign: TextAlign.center,
style: TextStyle(
fontSize: 12,
fontWeight: (isHeader || highlight) ? FontWeight.bold : FontWeight.normal,
color: isHeader
? Colors.white
: (highlight ? const Color(0xFF00794C) : Colors.black87),
),
),
);
}
}
// === END OF sacco_info_view.dart ===
