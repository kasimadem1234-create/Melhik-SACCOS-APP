import 'package:flutter/material.dart';
import 'widgets.dart';

class AboutTab extends StatelessWidget {
  const AboutTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.navyDark,
      body: SafeArea(
        child: Column(
          children: [
            const PersistentMemberHeader(),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF102542), Color(0xFF1E3A8A)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                          color: AppColors.gold.withValues(alpha: 0.3)),
                    ),
                    child: Column(
                      children: [
                        const MelhikLogo(size: 64),
                        const SizedBox(height: 12),
                        const Text(
                          'መልሕቅ የገንዘብ ቁጠባና ብድር ኃ/የተ/መ/ህ/ስራ ማህበር',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'የአባላትን የቁጠባ ባህል በማዳበር እና ተመጣጣኝ ብድር በማቅረብ ዘላቂ ኢኮኖሚያዊ ተጠቃሚነትን እናረጋግጣለን።',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.white.withValues(alpha: 0.8),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  _infoCard(
                    icon: Icons.visibility_outlined,
                    title: 'ራዕይ (Vision)',
                    body:
                        'በአገራችን ሞዴል፣ ታማኝ እና በዲጂታል ቴክኖሎጂ የታገዘ ዘመናዊ የቁጠባና ብድር ህብረት ስራ ማህበር ሆኖ መገኘት።',
                  ),
                  const SizedBox(height: 12),
                  _infoCard(
                    icon: Icons.flag_outlined,
                    title: 'ተልዕኮ (Mission)',
                    body:
                        'አባላት በየወሩ በቋሚነት እንዲቆጥቡ ማበረታታት፣ ፍትሃዊ እና ፈጣን የብድር አገልግሎት መስጠት፣ እንዲሁም ግልጽ የፋይናንስ አስተዳደር መዘርጋት።',
                  ),
                  const SizedBox(height: 12),
                  _infoCard(
                    icon: Icons.menu_book_outlined,
                    title: 'ዋና ዋና የቁጠባና ብድር መመሪያዎች',
                    body: '• መደበኛ ቁጠባ፡- በየወሩ ያለማቋረጥ መቆጠብ ግዴታ ነው።\n'
                        '• የአክሲዮን ድርሻ፡- የማህበሩ ባለቤትነትና የትርፍ ክፍፍል መሰረት ነው።\n'
                        '• የብድር ገደብ፡- አባላት ከጠቅላላ ቁጠባቸውና አክሲዮናቸው እስከ 3 እጥፍ ድረስ ብድር መጠየቅ ይችላሉ።\n'
                        '• የብድር ቅድመ ሁኔታ፡- ቢያንስ ለ6 ተከታታይ ወራት መደበኛ ቁጠባ የቆጠበ አባል ለብድር ብቁ ይሆናል።',
                  ),
                  const SizedBox(height: 12),
                  _infoCard(
                    icon: Icons.support_agent_outlined,
                    title: 'አድራሻ እና የደንበኞች አገልግሎት',
                    body: '• አድራሻ፡- አዲስ አበባ፣ ኢትዮጵያ\n'
                        '• ስልክ፡- +251 911 00 00 00 / +251 11 000 0000\n'
                        '• የስራ ሰዓት፡- ከሰኞ እስከ ቅዳሜ (2:30 - 11:30)',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoCard({
    required IconData icon,
    required String title,
    required String body,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.navyCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: AppColors.gold, size: 22),
              const SizedBox(width: 10),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: AppColors.gold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            body,
            style: const TextStyle(
              fontSize: 13.5,
              height: 1.5,
              color: Colors.white70,
            ),
          ),
        ],
      ),
    );
  }
}
