```dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'store.dart';

class SaccoInfoView extends StatelessWidget {
  const SaccoInfoView({super.key});

  @override
  Widget build(BuildContext context) {
    final store = AppStore.instance;

    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(
            title: Text(store.tr('የማኅበሩ መረጃ ማዕከል', 'SACCO Information Center')),
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // 1. የማኅበሩ አጠቃላይ ካፒታል እና ዕጣ (Shares)
              _buildSectionCard(
                icon: Icons.pie_chart,
                title: store.tr('የማኅበሩ አጠቃላይ ካፒታል እና ዕጣ', 'Total Capital & Shares'),
                body: store.tr(
                  '• የማኅበሩ አጠቃላይ ካፒታል፦ ${store.totalCapital.toStringAsFixed(2)} ብር\n'
                  '• የአንድ ዕጣ (Share) ዋጋ፦ 1,000 ብር\n'
                  '• ዝቅተኛ የአባልነት ዕጣ፦ 5 ዕጣዎች (5,000 ብር)\n'
                  '• ዓመታዊ የትርፍ ክፍፍል (Dividend) በአባላት የዕጣ መጠን ይሰላል።',
                  '• Total SACCO Capital: ${store.totalCapital.toStringAsFixed(2)} ETB\n'
                  '• Single Share Value: 1,000 ETB\n'
                  '• Minimum Membership Share: 5 Shares (5,000 ETB)\n'
                  '• Annual dividends are distributed based on member shares.',
                ),
              ),

              // 2. የብድር መመሪያዎች (Loan Guidelines)
              _buildSectionCard(
                icon: Icons.gavel,
                title: store.tr('የብድር መመሪያዎች', 'Loan Guidelines'),
                body: store.tr(
                  '• ብድር ለመውሰድ ቢያንስ የ6 ወር ተከታታይ ወርሃዊ ቁጠባ ያስፈልጋል።\n'
                  '• አንድ አባል ካለው አጠቃላይ ቁጠባ እስከ 3 እጥፍ መበደር ይችላል።\n'
                  '• የብድር ወለድ መጠን በዓመት 12% ብቻ ነው።\n'
                  '• የመክፈያ ጊዜ እንደ ብድሩ መጠን ከ1 እስከ 5 ዓመት ይደርሳል።',
                  '• Minimum 6 months of continuous monthly savings required.\n'
                  '• Members can borrow up to 3x of their total savings.\n'
                  '• Annual loan interest rate is 12%.\n'
                  '• Repayment period ranges from 1 to 5 years.',
                ),
              ),

              // 3. ስለ እኛ (About Us)
              _buildSectionCard(
                icon: Icons.info_outline,
                title: store.tr('ስለ መልህቅ SACCO (About Us)', 'About Melhik SACCO'),
                body: store.tr(
                  'መልህቅ የገንዘብ ቁጠባና ብድር ኃ/የተ/መሠረታዊ ኅብረት ሥራ ማኅበር አባላቱ የቁጠባ ባህላቸውን እንዲያዳብሩና በተመጣጣኝ ወለድ ብድር አግኝተው ሕይወታቸውን እንዲያሻሽሉ የተቋቋመ ሕጋዊ ማኅበር ነው።',
                  'Melhik Savings and Credit Cooperative is a legally registered cooperative dedicated to fostering a strong saving culture and providing affordable credit to its members.',
                ),
              ),

              // 4. መተዳደሪያ ደንብ እና የተለያዩ መመሪያዎች
              _buildSectionCard(
                icon: Icons.menu_book,
                title: store.tr('መተዳደሪያ ደንብ እና ሌሎች መመሪያዎች', 'Bylaws & Policies'),
                body: store.tr(
                  '• ማንኛውም አባል ወርሃዊ ቁጠባውን በየወሩ እስከ 10ኛው ቀን ድረስ መክፈል አለበት።\n'
                  '• የአባልነት መመዝገቢያ ክፍያ አንድ ጊዜ ብቻ 500 ብር ነው።\n'
                  '• ሙሉ መተዳደሪያ ደንቡን በማኅበሩ ቢሮ ወይም በቴሌግራም ቦታችን ማግኘት ይችላሉ።',
                  '• Every member must deposit monthly savings before the 10th of each month.\n'
                  '• One-time registration fee is 500 ETB.\n'
                  '• Full bylaws are available at our office or via our Telegram bot.',
                ),
              ),

              // 5. አድራሻ እና ኦፊሴላዊ የቴሌግራም ቦት (@MelhikSaccoBot)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.contact_support, color: Colors.teal),
                          const SizedBox(width: 8),
                          Text(
                            store.tr('አድራሻ እና ቴሌግራም ቦት', 'Contact & Telegram Bot'),
                            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      const Divider(),
                      Text(
                        store.tr(
                          '📍 አድራሻ፦ አዲስ አበባ፣ ኢትዮጵያ\n📞 ስልክ፦ +251 911 00 00 00',
                          '📍 Address: Addis Ababa, Ethiopia\n📞 Phone: +251 911 00 00 00',
                        ),
                      ),
                      const SizedBox(height: 10),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.telegram, color: Colors.blue, size: 32),
                        title: Text(store.tr('ኦፊሴላዊ የቴሌግራም ቦት', 'Official Telegram Bot')),
                        subtitle: const Text('@MelhikSaccoBot (t.me/MelhikSaccoBot)'),
                        trailing: IconButton(
                          icon: const Icon(Icons.copy),
                          tooltip: store.tr('ሊንክ ኮፒ አድርግ', 'Copy Link'),
                          onPressed: () {
                            Clipboard.setData(const ClipboardData(text: 'https://t.me'));
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(store.tr('የቴሌግራም ቦት ሊንክ ኮፒ ተደርጓል!', 'Telegram bot link copied!')),
                              ),
                            );
                          },
                        ),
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

  Widget _buildSectionCard({
    required IconData icon,
    required String title,
    required String body,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: Colors.teal),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            const Divider(),
            Text(
              body,
              style: const TextStyle(fontSize: 12, height: 1.5),
            ),
          ],
        ),
      ),
    );
  }
}
