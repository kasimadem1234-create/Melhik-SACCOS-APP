import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'store.dart';
import 'widgets.dart';

class AboutTab extends StatelessWidget {
  const AboutTab({super.key});

  Future<void> _launchUri(BuildContext context, Uri uri) async {
    final store = AppStore.instance;
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Colors.red.shade700,
            content: Text(
              store.tr(
                'ሊንኩን መክፈት አልተቻለም። እባክዎ ቁጥሩን ወይም አድራሻውን በቀጥታ ይጠቀሙ።',
                'Could not open link. Please dial or search manually.',
              ),
            ),
          ),
        );
      }
    }
  }

  void _openPdfPreviewDialog(
    BuildContext context,
    String title,
    String fileName,
    String summary,
  ) {
    final store = AppStore.instance;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF161B22),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            const Icon(Icons.picture_as_pdf, color: Color(0xFFD4AF37)),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(color: Colors.white, fontSize: 16),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFF0D1117),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.white12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.insert_drive_file,
                      color: Color(0xFF00794C), size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      fileName,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Text(
              summary,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 13,
                height: 1.5,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              store.tr('ዝጋ', 'Close'),
              style: const TextStyle(color: Color(0xFFD4AF37)),
            ),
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
        final member = store.currentMember;
        final totalCapital = store.totalSocietyCapital;
        final totalSavings = store.totalSocietySavings;
        final totalShares = store.totalSocietyShares;

        return SecureScreenWrapper(
          child: Scaffold(
            backgroundColor: const Color(0xFF0D1117),
            body: SafeArea(
              child: Column(
                children: [
                  if (member != null) MemberPersistentHeader(member: member),
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        // 1. Live Society Capital Card
                        Container(
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFF00794C), Color(0xFF004D30)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(18),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF00794C).withOpacity(0.35),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const MelhikLogoWidget(size: 40),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          store.tr(
                                            'መልሕቅ የገንዘብ ቁጠባና ብድር ኅ/ሥ/ማኅበር',
                                            'Melhik Saving & Credit Cooperative',
                                          ),
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 15,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          store.tr(
                                            'የነገ ዕረፍትዎ የዛሬ ምርጫዎ ነው!',
                                            "Your Tomorrow's Rest is Today's Choice!",
                                          ),
                                          style: const TextStyle(
                                            color: Color(0xFFFFE082),
                                            fontSize: 12,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const Divider(color: Colors.white24, height: 24),
                              Text(
                                store.tr(
                                  'የማኅበሩ ጠቅላላ ካፒታል (ቀጥታ)',
                                  'Total Society Capital (Live)',
                                ),
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 12,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${totalCapital.toStringAsFixed(2)} ${store.tr("ብር", "ETB")}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  Expanded(
                                    child: _miniStat(
                                      store.tr('ጠቅላላ ቁጠባ', 'Total Savings'),
                                      '${totalSavings.toStringAsFixed(0)} ${store.tr("ብር", "ETB")}',
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: _miniStat(
                                      store.tr('ጠቅላላ ሼር/ዕጣ', 'Total Shares'),
                                      '${totalShares.toStringAsFixed(0)} ${store.tr("ብር", "ETB")}',
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: _miniStat(
                                      store.tr('ንቁ አባላት', 'Active Members'),
                                      '${store.activeMembersCount}',
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 18),

                        // 2. Official Brochure Rules
                        _sectionTitle(
                          Icons.rule_folder_outlined,
                          store.tr(
                            'የማኅበሩ ዋና ዋና ህጎችና መመሪያዎች',
                            'Core Cooperative Rules & Standards',
                          ),
                        ),
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: const Color(0xFF161B22),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: Colors.white12),
                          ),
                          child: Column(
                            children: [
                              _ruleRow(
                                store.tr('የመመዝገቢያ ክፍያ', 'Registration Fee'),
                                store.tr('1,000 ብር (አንድ ጊዜ)', '1,000 ETB (One-time)'),
                              ),
                              _ruleRow(
                                store.tr('ዝቅተኛ ዕጣ (ሼር)', 'Minimum Share'),
                                store.tr(
                                  '1,000 ብር (1 ሼር = 1,000 ብር፤ እስከ 4 ወር የሚጠናቀቅ)',
                                  '1,000 ETB (1 Share = 1,000 ETB; up to 4 months)',
                                ),
                              ),
                              _ruleRow(
                                store.tr('ወርሐዊ መደበኛ ቁጠባ', 'Monthly Savings'),
                                store.tr(
                                  'ዝቅተኛ 500 ብር (ወደ ላይ ገደብ የለውም)',
                                  'Min 500 ETB (No upper limit)',
                                ),
                              ),
                              _ruleRow(
                                store.tr('ወርሐዊ የሥራ ማስኬጃ', 'Monthly Admin Fee'),
                                store.tr('30 ብር በየወሩ', '30 ETB / month'),
                              ),
                              _ruleRow(
                                store.tr('የብድር መብትና ወለድ', 'Loan Eligibility & Rate'),
                                store.tr(
                                  '6 ተከታታይ ወር ከቆጠቡ በኋላ እስከ 3x ቁጠባ (12% ቀሪ ሒሳብ ወለድ)',
                                  'After 6 months: up to 3x savings (12% declining rate)',
                                ),
                                isLast: true,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 18),

                        // 3. Bylaw & 3 Policies PDF Viewer
                        _sectionTitle(
                          Icons.picture_as_pdf_outlined,
                          store.tr(
                            'መተዳደሪያ ደንብ እና መመሪያዎች (PDF)',
                            'Bylaw & Official Policies (PDF)',
                          ),
                        ),
                        const SizedBox(height: 10),
                        _pdfTile(
                          context,
                          title: store.tr(
                            '1. የማኅበሩ መተዳደሪያ ደንብ (Bylaw)',
                            '1. Cooperative Bylaw Document',
                          ),
                          fileName: store.bylawPdfName.isEmpty
                              ? 'Melhik_Bylaw_2025.pdf'
                              : store.bylawPdfName,
                          summary: store.tr(
                            'የመልሕቅ የገንዘብ ቁጠባና ብድር ኅብረት ሥራ ማኅበር ሙሉ መተዳደሪያ ደንብ፣ የአባላት መብትና ግዴታ፣ እና የጠቅላላ ጉባኤ ሥልጣን።',
                            'Official Bylaw of Melhik Saving & Credit Cooperative covering member rights, duties, and general assembly governance.',
                          ),
                        ),
                        _pdfTile(
                          context,
                          title: store.tr(
                            '2. የቁጠባና ዕጣ (ሼር) አሰባሰብ መመሪያ (መመሪያ 1)',
                            '2. Savings & Share Mobilization Policy (Policy 1)',
                          ),
                          fileName: store.policy1PdfName.isEmpty
                              ? 'Melhik_Savings_Share_Policy.pdf'
                              : store.policy1PdfName,
                          summary: store.tr(
                            'ዝቅተኛ ወርሐዊ ቁጠባ 500 ብር ያለ ጣሪያ፣ 1 ሼር 1,000 ብር፣ የቁጠባ ወለድ 5% እና የዓመታዊ ትርፍ ክፍፍል ስሌት።',
                            'Minimum 500 ETB uncapped monthly savings, 1,000 ETB per share, 5% savings interest, and annual dividend calculation.',
                          ),
                        ),
                        _pdfTile(
                          context,
                          title: store.tr(
                            '3. የብድር አሰጣጥና ዋስትና መመሪያ (መመሪያ 2)',
                            '3. Credit & Collateral Policy (Policy 2)',
                          ),
                          fileName: store.policy2PdfName.isEmpty
                              ? 'Melhik_Loan_Guarantee_Policy.pdf'
                              : store.policy2PdfName,
                          summary: store.tr(
                            'የ6 ወር ተከታታይ ቁጠባ ቅድመ ሁኔታ፣ እስከ 3 እጥፍ ብድር አቅም፣ 12% ቀሪ ሒሳብ ወለድ እና የአባል ዋስትና ኃላፊነት።',
                            '6-month consecutive savings rule, up to 3x loan cap, 12% declining balance interest, and member guarantor approval rules.',
                          ),
                        ),
                        _pdfTile(
                          context,
                          title: store.tr(
                            '4. የፋይናንስ ቁጥጥርና ዲጂታል አገልግሎት መመሪያ (መመሪያ 3)',
                            '4. Financial Control & Digital Service Policy (Policy 3)',
                          ),
                          fileName: store.policy3PdfName.isEmpty
                              ? 'Melhik_Digital_Finance_Policy.pdf'
                              : store.policy3PdfName,
                          summary: store.tr(
                            'የባንክ ደረሰኝ ማረጋገጫ፣ የፋይዳ መታወቂያ (KYC) ደህንነት፣ እና የማኅበሩ ወጪና ኦዲት ቁጥጥር ሥርዓት።',
                            'Bank receipt verification, Fayda ID KYC compliance, expense controls, and cooperative audit standards.',
                          ),
                        ),
                        const SizedBox(height: 18),

                        // 4. Contact Us (Phone & Telegram)
                        _sectionTitle(
                          Icons.support_agent,
                          store.tr('ያግኙን (ስልክ እና ቴሌግራም)', 'Contact Us (Phone & Telegram)'),
                        ),
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: const Color(0xFF161B22),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: Colors.white12),
                          ),
                          child: Column(
                            children: [
                              _contactRow(
                                context,
                                icon: Icons.phone_in_talk,
                                iconColor: const Color(0xFF00794C),
                                label: store.tr('የቢሮ ስልክ 1', 'Office Phone 1'),
                                value: '0920714309',
                                onTap: () => _launchUri(
                                  context,
                                  Uri.parse('tel:+251920714309'),
                                ),
                              ),
                              const Divider(color: Colors.white10),
                              _contactRow(
                                context,
                                icon: Icons.phone_in_talk,
                                iconColor: const Color(0xFF00794C),
                                label: store.tr('የቢሮ ስልክ 2', 'Office Phone 2'),
                                value: '0912720531',
                                onTap: () => _launchUri(
                                  context,
                                  Uri.parse('tel:+251912720531'),
                                ),
                              ),
                              const Divider(color: Colors.white10),
                              _contactRow(
                                context,
                                icon: Icons.send,
                                iconColor: const Color(0xFF29B6F6),
                                label: store.tr('ቴሌግራም ድጋፍ 1', 'Telegram Support 1'),
                                value: '@Lifeismuchboring',
                                onTap: () => _launchUri(
                                  context,
                                  Uri.parse('https://t.me/Lifeismuchboring'),
                                ),
                              ),
                              const Divider(color: Colors.white10),
                              _contactRow(
                                context,
                                icon: Icons.send,
                                iconColor: const Color(0xFF29B6F6),
                                label: store.tr('ቴሌግራም ድጋፍ 2', 'Telegram Support 2'),
                                value: '@iyob31',
                                onTap: () => _launchUri(
                                  context,
                                  Uri.parse('https://t.me/iyob31'),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _miniStat(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.black26,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(color: Colors.white70, fontSize: 10),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 3),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(IconData icon, String title) {
    return Row(
      children: [
        Icon(icon, color: const Color(0xFFD4AF37), size: 20),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  Widget _ruleRow(String label, String value, {bool isLast = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        border: isLast
            ? null
            : const Border(bottom: BorderSide(color: Colors.white10)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 4,
            child: Text(
              label,
              style: const TextStyle(color: Colors.white70, fontSize: 12),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 6,
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _pdfTile(
    BuildContext context, {
    required String title,
    required String fileName,
    required String summary,
  }) {
    final store = AppStore.instance;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF161B22),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white12),
      ),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: const Color(0xFFD4AF37).withOpacity(0.15),
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(Icons.picture_as_pdf, color: Color(0xFFD4AF37)),
        ),
        title: Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Text(
          fileName,
          style: const TextStyle(color: Colors.white54, fontSize: 11),
        ),
        trailing: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF00794C),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          ),
          onPressed: () =>
              _openPdfPreviewDialog(context, title, fileName, summary),
          child: Text(
            store.tr('ክፈት', 'View'),
            style: const TextStyle(fontSize: 12),
          ),
        ),
      ),
    );
  }

  Widget _contactRow(
    BuildContext context, {
    required IconData icon,
    required Color iconColor,
    required String label,
    required String value,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Icon(icon, color: iconColor, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(color: Colors.white60, fontSize: 11),
                  ),
                  Text(
                    value,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.open_in_new, color: Color(0xFFD4AF37), size: 18),
          ],
        ),
      ),
    );
  }
}
