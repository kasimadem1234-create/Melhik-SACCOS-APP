import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'store.dart';
import 'widgets.dart';
import 'statement_tab.dart';
import 'loans_tab.dart';
import 'about_tab.dart';
import 'profile_tab.dart';
import 'admin_tab.dart';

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

    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final member = store.currentMember;
        if (member == null) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final isAdmin = member.isAdmin;

        final List<Widget> pages = [
          const _DashboardTab(),
          const StatementTab(),
          const LoansTab(),
          const AboutTab(),
          const ProfileTab(),
          if (isAdmin) const AdminTab(),
        ];

        final safeIndex = _currentIndex < pages.length ? _currentIndex : 0;

        final List<BottomNavigationBarItem> navItems = [
          BottomNavigationBarItem(
            icon: const Icon(Icons.home_outlined),
            activeIcon: const Icon(Icons.home),
            label: store.tr('ዋና ገጽ', 'Home'),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.receipt_long_outlined),
            activeIcon: const Icon(Icons.receipt_long),
            label: store.tr('መግለጫ', 'Statement'),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.account_balance_wallet_outlined),
            activeIcon: const Icon(Icons.account_balance_wallet),
            label: store.tr('ብድር', 'Loans'),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.account_balance_outlined),
            activeIcon: const Icon(Icons.account_balance),
            label: store.tr('ስለ ማኅበሩ', 'About Us'),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.person_outline),
            activeIcon: const Icon(Icons.person),
            label: store.tr('ፕሮፋይል', 'Profile'),
          ),
          if (isAdmin)
            BottomNavigationBarItem(
              icon: const Icon(Icons.admin_panel_settings_outlined),
              activeIcon: const Icon(Icons.admin_panel_settings),
              label: store.tr('አድሚን', 'Admin'),
            ),
        ];

        return SecureScreenWrapper(
          child: Scaffold(
            backgroundColor: MelhikTheme.bgDark,
            body: SafeArea(
              child: Column(
                children: [
                  const MemberPersistentHeader(),
                  Expanded(
                    child: IndexedStack(
                      index: safeIndex,
                      children: pages,
                    ),
                  ),
                ],
              ),
            ),
            bottomNavigationBar: Container(
              decoration: const BoxDecoration(
                color: MelhikTheme.cardDark,
                border: Border(
                  top: BorderSide(color: Color(0xFF1F2937), width: 1),
                ),
              ),
              child: BottomNavigationBar(
                currentIndex: safeIndex,
                onTap: (index) => setState(() => _currentIndex = index),
                type: BottomNavigationBarType.fixed,
                backgroundColor: MelhikTheme.cardDark,
                selectedItemColor: MelhikTheme.gold,
                unselectedItemColor: Colors.white60,
                selectedFontSize: 11,
                unselectedFontSize: 10,
                items: navItems,
              ),
            ),
          ),
        );
      },
    );
  }
}

class _DashboardTab extends StatelessWidget {
  const _DashboardTab();

  String _maskAmount(AppStore store, double amount) {
    if (store.hideBalances) {
      return '**** ብር';
    }
    return '${amount.toStringAsFixed(2)} ${store.tr("ብር", "ETB")}';
  }

  void _openPaymentSheet(BuildContext context, String paymentType) {
    final store = AppStore.instance;
    final member = store.currentMember!;
    final amountController = TextEditingController();
    final receiptNoController = TextEditingController();
    String? screenshotPath;

    double minAmount = 500;
    String titleAm = 'ወርሐዊ ቁጠባ ክፍያ';
    String titleEn = 'Monthly Savings Payment';
    String ruleNoteAm = 'ዝቅተኛው ወርሐዊ ቁጠባ 500 ብር ሲሆን ወደ ላይ ገደብ (ጣሪያ) የለውም። (30 ብር የሥራ ማስኬጃ አብሮ ይታሰባል)';
    String ruleNoteEn = 'Minimum monthly saving is 500 ETB with no upper limit. (+30 ETB service fee applies)';

    if (paymentType == 'Shares') {
      minAmount = 1000;
      amountController.text = '1000';
      titleAm = 'ዕጣ (ሼር) መግዣ';
      titleEn = 'Buy Society Shares';
      ruleNoteAm = '1 ሼር = 1,000 ብር። ዝቅተኛው የሼር ግዢ 1,000 ብር ሲሆን ወደ ላይ ገደብ የለውም።';
      ruleNoteEn = '1 Share = 1,000 ETB. Minimum purchase is 1,000 ETB with no upper limit.';
    } else if (paymentType == 'Registration') {
      minAmount = 1000;
      amountController.text = '1000';
      titleAm = 'የአባልነት መመዝገቢያ ክፍያ';
      titleEn = 'Membership Registration Fee';
      ruleNoteAm = 'የአባልነት መመዝገቢያ ክፍያ አንድ ጊዜ 1,000 ብር ነው።';
      ruleNoteEn = 'One-time membership registration fee is 1,000 ETB.';
    } else if (paymentType == 'LoanRepayment') {
      minAmount = 100;
      amountController.text = member.monthlyInstallment > 0
          ? member.monthlyInstallment.toStringAsFixed(0)
          : '';
      titleAm = 'የብድር ክፍያ መመለሻ';
      titleEn = 'Loan Repayment';
      ruleNoteAm = 'ቀሪ ብድርዎ፦ ${member.loanRemaining.toStringAsFixed(2)} ብር';
      ruleNoteEn = 'Remaining Loan Balance: ${member.loanRemaining.toStringAsFixed(2)} ETB';
    } else {
      amountController.text = '500';
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: MelhikTheme.cardDark,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 18,
                right: 18,
                top: 18,
                bottom: MediaQuery.of(context).viewInsets.bottom + 20,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          store.tr(titleAm, titleEn),
                          style: const TextStyle(
                            color: MelhikTheme.gold,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.pop(ctx),
                          icon: const Icon(Icons.close, color: Colors.white70),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: MelhikTheme.primaryGreen.withOpacity(0.18),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: MelhikTheme.primaryGreen),
                      ),
                      child: Text(
                        store.tr(ruleNoteAm, ruleNoteEn),
                        style: const TextStyle(color: Colors.white, fontSize: 12.5),
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: amountController,
                      keyboardType: TextInputType.number,
                      style: const TextStyle(color: Colors.white, fontSize: 16),
                      decoration: InputDecoration(
                        labelText: store.tr('የገንዘብ መጠን (ብር) *', 'Amount (ETB) *'),
                        labelStyle: const TextStyle(color: Colors.white70),
                        filled: true,
                        fillColor: MelhikTheme.bgDark,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: receiptNoController,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        labelText: store.tr('የባንክ / ቴሌብር ደረሰኝ ቁጥር *', 'Bank / Telebirr Reference No. *'),
                        labelStyle: const TextStyle(color: Colors.white70),
                        filled: true,
                        fillColor: MelhikTheme.bgDark,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    InkWell(
                      onTap: () async {
                        final picker = ImagePicker();
                        final picked = await picker.pickImage(source: ImageSource.gallery);
                        if (picked != null) {
                          setModalState(() {
                            screenshotPath = picked.path;
                          });
                        }
                      },
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: MelhikTheme.bgDark,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: screenshotPath != null
                                ? MelhikTheme.primaryGreen
                                : MelhikTheme.gold.withOpacity(0.6),
                          ),
                        ),
                        child: Column(
                          children: [
                            Icon(
                              screenshotPath != null
                                  ? Icons.check_circle
                                  : Icons.upload_file,
                              color: screenshotPath != null
                                  ? MelhikTheme.primaryGreen
                                  : MelhikTheme.gold,
                              size: 30,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              screenshotPath != null
                                  ? store.tr('የክፍያ ስክሪንሾት ተያይዟል ✓', 'Payment Screenshot Attached ✓')
                                  : store.tr('የክፍያ ማረጋገጫ ስክሪንሾት ይጫኑ *', 'Upload Payment Screenshot *'),
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            if (screenshotPath != null) ...[
                              const SizedBox(height: 8),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.file(
                                  File(screenshotPath!),
                                  height: 90,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: MelhikTheme.primaryGreen,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: () {
                          final amt = double.tryParse(amountController.text.trim()) ?? 0;
                          if (amt < minAmount) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                backgroundColor: Colors.red.shade700,
                                content: Text(
                                  store.tr(
                                    'ዝቅተኛው የክፍያ መጠን ${minAmount.toStringAsFixed(0)} ብር መሆን አለበት!',
                                    'Minimum payment amount must be ${minAmount.toStringAsFixed(0)} ETB!',
                                  ),
                                ),
                              ),
                            );
                            return;
                          }
                          if (receiptNoController.text.trim().isEmpty || screenshotPath == null) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                backgroundColor: Colors.red.shade700,
                                content: Text(
                                  store.tr(
                                    'እባክዎ የደረሰኝ ቁጥር እና የክፍያ ስክሪንሾት ያስገቡ!',
                                    'Please enter receipt number and upload screenshot!',
                                  ),
                                ),
                              ),
                            );
                            return;
                          }

                          store.submitPaymentReceipt(
                            memberId: member.memberId,
                            memberName: member.fullName,
                            type: paymentType,
                            amount: amt,
                            receiptNumber: receiptNoController.text.trim(),
                            screenshotPath: screenshotPath!,
                          );

                          Navigator.pop(ctx);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              backgroundColor: MelhikTheme.primaryGreen,
                              content: Text(
                                store.tr(
                                  'የክፍያ ማረጋገጫዎ ለአድሚን ተልኳል፤ ሲረጋገጥ ሂሳብዎ ይጨምራል!',
                                  'Payment proof sent to Admin for approval!',
                                ),
                              ),
                            ),
                          );
                        },
                        child: Text(
                          store.tr('የክፍያ ማረጋገጫ ላክ', 'Submit Payment Proof'),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = AppStore.instance;
    final member = store.currentMember!;
    final loanCapacity = member.savings * 3;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      store.tr('ሰላም፣ ${member.fullName}!', 'Welcome, ${member.fullName}!'),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${member.memberId} | ${member.gender} | ${member.age} ${store.tr("ዓመት", "Yrs")}',
                      style: const TextStyle(color: MelhikTheme.gold, fontSize: 12),
                    ),
                  ],
                ),
              ),
              const MelhikLogoWidget(size: 46),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            width: double.infinity,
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
                    Row(
                      children: [
                        Text(
                          member.memberId,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Text(
                            'Fayda ✓',
                            style: TextStyle(color: Colors.white, fontSize: 11),
                          ),
                        ),
                      ],
                    ),
                    IconButton(
                      onPressed: () => store.toggleHideBalances(),
                      icon: Icon(
                        store.hideBalances ? Icons.visibility_off : Icons.visibility,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
                Text(
                  store.tr('መደበኛ የቁጠባ ሂሳብ (Regular Savings)', 'Regular Savings Balance'),
                  style: const TextStyle(color: Colors.white70, fontSize: 12.5),
                ),
                const SizedBox(height: 4),
                Text(
                  _maskAmount(store, member.savings),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Divider(color: Colors.white24, height: 22),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          store.tr('ዕጣ / ሼር (Shares)', 'Society Shares'),
                          style: const TextStyle(color: Colors.white70, fontSize: 11.5),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _maskAmount(store, member.shares),
                          style: const TextStyle(
                            color: MelhikTheme.gold,
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          store.tr('የብድር አቅም (ቁጠባ × 3)', 'Loan Capacity (3x)'),
                          style: const TextStyle(color: Colors.white70, fontSize: 11.5),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _maskAmount(store, loanCapacity),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Text(
            store.tr('ፈጣን አገልግሎቶች (Quick Services)', 'Quick Services'),
            style: const TextStyle(
              color: MelhikTheme.gold,
              fontSize: 15.5,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.45,
            children: [
              _QuickActionCard(
                icon: Icons.savings,
                color: const Color(0xFF00794C),
                title: store.tr('ቁጠባ ክፈል', 'Pay Savings'),
                subtitle: store.tr('ከ500 ብር ጀምሮ ያለገደብ', 'From 500 ETB (No Cap)'),
                onTap: () => _openPaymentSheet(context, 'Savings'),
              ),
              _QuickActionCard(
                icon: Icons.pie_chart,
                color: const Color(0xFFD4AF37),
                title: store.tr('ሼር ግዛ', 'Buy Shares'),
                subtitle: store.tr('1 ሼር = 1,000 ብር', '1 Share = 1,000 ETB'),
                onTap: () => _openPaymentSheet(context, 'Shares'),
              ),
              _QuickActionCard(
                icon: Icons.how_to_reg,
                color: const Color(0xFF2563EB),
                title: store.tr('መመዝገቢያ ክፈል', 'Pay Registration'),
                subtitle: store.tr('አንድ ጊዜ 1,000 ብር', 'One-time 1,000 ETB'),
                onTap: () => _openPaymentSheet(context, 'Registration'),
              ),
              _QuickActionCard(
                icon: Icons.payments,
                color: const Color(0xFFDC2626),
                title: store.tr('ብድር መልስ', 'Repay Loan'),
                subtitle: store.tr('ወርሐዊ ብድር ክፍያ', 'Monthly Loan Return'),
                onTap: () => _openPaymentSheet(context, 'LoanRepayment'),
              ),
              _QuickActionCard(
                icon: Icons.account_balance,
                color: const Color(0xFF0D9488),
                title: store.tr('የማኅበሩ ካፒታል', 'Society Capital'),
                subtitle: _maskAmount(store, store.netTotalCapital),
                onTap: () {
                  showDialog(
                    context: context,
                    builder: (_) => AlertDialog(
                      backgroundColor: MelhikTheme.cardDark,
                      title: Text(
                        store.tr('የማኅበሩ ጠቅላላ ካፒታል', 'Total Society Capital'),
                        style: const TextStyle(color: MelhikTheme.gold),
                      ),
                      content: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${store.tr("ንቁ አባላት", "Active Members")}: ${store.activeMembersCount}',
                            style: const TextStyle(color: Colors.white),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '${store.tr("ጠቅላላ ቁጠባ", "Total Savings")}: ${store.totalSavingsAll.toStringAsFixed(2)} ብር',
                            style: const TextStyle(color: Colors.white),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '${store.tr("ጠቅላላ ሼር", "Total Shares")}: ${store.totalSharesAll.toStringAsFixed(2)} ብር',
                            style: const TextStyle(color: Colors.white),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '${store.tr("የተጣራ ካፒታል", "Net Capital")}: ${store.netTotalCapital.toStringAsFixed(2)} ብር',
                            style: const TextStyle(
                              color: MelhikTheme.gold,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: Text(store.tr('ዝጋ', 'Close')),
                        ),
                      ],
                    ),
                  );
                },
              ),
              _QuickActionCard(
                icon: Icons.support_agent,
                color: const Color(0xFF7C3AED),
                title: store.tr('መመሪያና ያግኙን', 'Rules & Contact'),
                subtitle: '0920714309 / 0912720531',
                onTap: () {
                  showDialog(
                    context: context,
                    builder: (_) => AlertDialog(
                      backgroundColor: MelhikTheme.cardDark,
                      title: Text(
                        store.tr('የማኅበሩ መመሪያና አድራሻ', 'Society Rules & Contact'),
                        style: const TextStyle(color: MelhikTheme.gold),
                      ),
                      content: Text(
                        store.tr(
                          '• መመዝገቢያ: 1,000 ብር
• ዝቅተኛ ሼር: 1,000 ብር
• ወርሐዊ ቁጠባ: ከ500 ብር ጀምሮ ያለ ገደብ
• ወርሐዊ የሥራ ማስኬጃ: 30 ብር
• ብድር: 6 ወር የቆጠበ እስከ 3x ቁጠባ (12% ወለድ)

ስልክ: 0920714309 / 0912720531
ቴሌግራም: @Lifeismuchboring / @iyob31',
                          '• Registration: 1,000 ETB
• Min Share: 1,000 ETB
• Monthly Saving: From 500 ETB (No upper limit)
• Service Fee: 30 ETB/month
• Loan: After 6 months saving, up to 3x (12% interest)

Phone: 0920714309 / 0912720531
Telegram: @Lifeismuchboring / @iyob31',
                        ),
                        style: const TextStyle(color: Colors.white, height: 1.45),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: Text(store.tr('እሺ', 'OK')),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 18),
          if (store.announcements.isNotEmpty) ...[
            Text(
              store.tr('የማኅበሩ ማስታወቂያዎች', 'Society Announcements'),
              style: const TextStyle(
                color: MelhikTheme.gold,
                fontSize: 15,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            ...store.announcements.take(2).map(
                  (ann) => Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: MelhikTheme.cardDark,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: MelhikTheme.gold.withOpacity(0.4)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          ann.title,
                          style: const TextStyle(
                            color: MelhikTheme.gold,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          ann.message,
                          style: const TextStyle(color: Colors.white70, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                ),
          ],
        ],
      ),
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _QuickActionCard({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: MelhikTheme.cardDark,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFF1F2937)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: color.withOpacity(0.18),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const Spacer(),
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 13.5,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Colors.white60, fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }
}
