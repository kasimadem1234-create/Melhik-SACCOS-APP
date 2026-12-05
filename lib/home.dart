import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'store.dart';
import 'widgets.dart';
import 'onboarding.dart';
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

  void _logout() {
    AppStore.instance.logout();
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const OnboardingScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = AppStore.instance;

    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final member = store.currentMember;
        if (member == null) {
          return const OnboardingScreen();
        }

        final isAdmin = member.isAdmin;

        final List<Widget> pages = [
          _DashboardTab(onNavigateTab: (i) => setState(() => _currentIndex = i)),
          const StatementTab(),
          const LoansTab(),
          const AboutTab(),
          ProfileTab(onLogout: _logout),
          if (isAdmin) const AdminTab(),
        ];

        if (_currentIndex >= pages.length) {
          _currentIndex = 0;
        }

        final List<BottomNavigationBarItem> navItems = [
          BottomNavigationBarItem(
            icon: const Icon(Icons.home_rounded),
            label: store.tr('ዋና ገጽ', 'Home'),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.receipt_long_rounded),
            label: store.tr('መግለጫ', 'Statement'),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.account_balance_rounded),
            label: store.tr('ብድር', 'Loans'),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.info_outline_rounded),
            label: store.tr('ስለ ማኅበሩ', 'About Us'),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.person_rounded),
            label: store.tr('ፕሮፋይል', 'Profile'),
          ),
          if (isAdmin)
            BottomNavigationBarItem(
              icon: const Icon(Icons.admin_panel_settings_rounded),
              label: store.tr('አድሚን', 'Admin'),
            ),
        ];

        return SecureScreenWrapper(
          child: Scaffold(
            backgroundColor: MelhikTheme.bgDark,
            body: Column(
              children: [
                MemberPersistentHeader(onLogout: _logout),
                Expanded(child: pages[_currentIndex]),
              ],
            ),
            bottomNavigationBar: Container(
              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: MelhikTheme.borderDark)),
              ),
              child: BottomNavigationBar(
                currentIndex: _currentIndex,
                onTap: (idx) => setState(() => _currentIndex = idx),
                type: BottomNavigationBarType.fixed,
                backgroundColor: MelhikTheme.cardDark,
                selectedItemColor: MelhikTheme.accentGold,
                unselectedItemColor: MelhikTheme.textSecondary,
                selectedFontSize: 11.5,
                unselectedFontSize: 11,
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
  final ValueChanged<int> onNavigateTab;
  const _DashboardTab({required this.onNavigateTab});

  void _openPaymentSheet(BuildContext context, String paymentType, double minAmount) {
    final store = AppStore.instance;
    final member = store.currentMember!;
    final amountCtrl = TextEditingController(text: minAmount.toStringAsFixed(0));
    final receiptCtrl = TextEditingController();
    String screenshotPath = '';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: MelhikTheme.cardDark,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                20,
                20,
                MediaQuery.of(ctx).viewInsets.bottom + 24,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const MelhikLogoWidget(size: 36),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            paymentType,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: MelhikTheme.accentGold,
                            ),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close, color: Colors.white70),
                          onPressed: () => Navigator.pop(ctx),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: MelhikTheme.primaryGreen.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: MelhikTheme.primaryGreen),
                      ),
                      child: Text(
                        store.tr(
                          '• ወርሐዊ ቁጠባ፡ ዝቅተኛው 500 ብር (ወደ ላይ ገደብ የለውም)
• 1 ሼር = 1,000 ብር  |  መመዝገቢያ = 1,000 ብር',
                          '• Monthly Savings: Min 500 ETB (No upper limit)
• 1 Share = 1,000 ETB  |  Registration = 1,000 ETB',
                        ),
                        style: const TextStyle(fontSize: 12.5, color: Colors.white),
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: amountCtrl,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: store.tr('የክፍያ መጠን (ETB)', 'Payment Amount (ETB)'),
                        prefixIcon: const Icon(Icons.payments, color: MelhikTheme.accentGold),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: receiptCtrl,
                      decoration: InputDecoration(
                        labelText: store.tr('የባንክ ደረሰኝ / FT ቁጥር', 'Bank Receipt / FT Number'),
                        prefixIcon: const Icon(Icons.receipt, color: MelhikTheme.accentGold),
                      ),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(double.infinity, 48),
                        side: BorderSide(
                          color: screenshotPath.isNotEmpty
                              ? MelhikTheme.emeraldLight
                              : MelhikTheme.accentGold,
                        ),
                      ),
                      onPressed: () async {
                        final picker = ImagePicker();
                        final picked = await picker.pickImage(source: ImageSource.gallery);
                        if (picked != null) {
                          setModalState(() => screenshotPath = picked.path);
                        }
                      },
                      icon: Icon(
                        screenshotPath.isNotEmpty ? Icons.check_circle : Icons.upload_file,
                        color: screenshotPath.isNotEmpty
                            ? MelhikTheme.emeraldLight
                            : MelhikTheme.accentGold,
                      ),
                      label: Text(
                        screenshotPath.isNotEmpty
                            ? store.tr('የክፍያ ስክሪንሾት ተያይዟል ✓', 'Payment Screenshot Attached ✓')
                            : store.tr(
                                'የክፍያ ማረጋገጫ ስክሪንሾት ይጫኑ (Screenshot)',
                                'Upload Payment Receipt Screenshot',
                              ),
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          final amt = double.tryParse(amountCtrl.text.trim()) ?? 0;
                          if (amt < minAmount) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                backgroundColor: Colors.red.shade700,
                                content: Text(
                                  store.tr(
                                    'ዝቅተኛው የክፍያ መጠን ${minAmount.toStringAsFixed(0)} ብር መሆን አለበት!',
                                    'Minimum payment amount is ${minAmount.toStringAsFixed(0)} ETB!',
                                  ),
                                ),
                              ),
                            );
                            return;
                          }
                          if (receiptCtrl.text.trim().isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  store.tr('እባክዎ የደረሰኝ ቁጥር ያስገቡ!', 'Please enter receipt number!'),
                                ),
                              ),
                            );
                            return;
                          }
                          store.submitReceipt(
                            PaymentReceipt(
                              id: 'REC-${DateTime.now().millisecondsSinceEpoch}',
                              memberId: member.memberId,
                              memberName: member.fullName,
                              type: paymentType,
                              amount: amt,
                              receiptNumber: receiptCtrl.text.trim(),
                              paymentDate: DateTime.now().toString().split(' ').first,
                              photoPath: screenshotPath,
                              status: 'Pending',
                            ),
                          );
                          Navigator.pop(ctx);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              backgroundColor: MelhikTheme.primaryGreen,
                              content: Text(
                                store.tr(
                                  'የክፍያ ማረጋገጫዎ ለአድሚን ተልኳል! ሲጸድቅ ሂሳብዎ ይጨምራል።',
                                  'Payment proof sent for admin approval!',
                                ),
                              ),
                            ),
                          );
                        },
                        child: Text(store.tr('ክፍያውን ላክ (Submit)', 'Submit Payment')),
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

  void _showGuidelinesDialog(BuildContext context) {
    final store = AppStore.instance;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: MelhikTheme.cardDark,
        title: Row(
          children: [
            const MelhikLogoWidget(size: 32),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                store.tr('የማኅበሩ ዋና ህጎች', 'Society Key Rules'),
                style: const TextStyle(color: MelhikTheme.accentGold, fontSize: 16),
              ),
            ),
          ],
        ),
        content: Text(
          store.tr(
            '• መመዝገቢያ ክፍያ: 1,000 ብር
'
            '• ዝቅተኛ ዕጣ (ሼር): 1,000 ብር (እስከ 4 ወር የሚጠናቀቅ)
'
            '• ወርሐዊ ቁጠባ: ከ500 ብር ጀምሮ ያለ ገደብ
'
            '• ወርሐዊ የሥራ ማስኬጃ: 30 ብር
'
            '• ብድር: 6 ወር የቆጠበ እስከ 3x ቁጠባ (12% ወለድ)',
            '• Registration Fee: 1,000 ETB
'
            '• Minimum Share: 1,000 ETB (payable within 4 months)
'
            '• Monthly Savings: From 500 ETB with no upper cap
'
            '• Monthly Service Fee: 30 ETB
'
            '• Loan: After 6 mos saving, up to 3x savings (12% interest)',
          ),
          style: const TextStyle(height: 1.5, fontSize: 13.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(store.tr('ዝጋ', 'Close')),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = AppStore.instance;
    final member = store.currentMember!;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Greeting Row
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      store.tr('ሰላም፣ ${member.fullName}!', 'Hello, ${member.fullName}!'),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      store.tr(
                        'የነገ ዕረፍትዎ የዛሬ ምርጫዎ ነው!',
                        "Your Tomorrow's Rest is Today's Choice!",
                      ),
                      style: const TextStyle(color: MelhikTheme.accentGold, fontSize: 12.5),
                    ),
                  ],
                ),
              ),
              const MelhikLogoWidget(size: 48),
            ],
          ),
          const SizedBox(height: 16),

          // Emerald Balance Card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF00794C), Color(0xFF004D30)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: MelhikTheme.accentGold.withOpacity(0.5)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.black26,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        children: [
                          Text(
                            member.memberId,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(width: 6),
                          const Icon(Icons.verified, color: MelhikTheme.accentGold, size: 15),
                        ],
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      icon: Icon(
                        store.hideBalances ? Icons.visibility_off : Icons.visibility,
                        color: Colors.white,
                      ),
                      onPressed: () => store.toggleHideBalances(),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  store.tr('መደበኛ የቁጠባ ሂሳብ (Regular Savings)', 'Regular Savings Balance'),
                  style: const TextStyle(color: Colors.white70, fontSize: 12.5),
                ),
                const SizedBox(height: 4),
                Text(
                  store.formatAmount(member.savings),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 28,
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
                          store.tr('ዕጣ / ሼር (Shares)', 'Shares'),
                          style: const TextStyle(color: Colors.white70, fontSize: 12),
                        ),
                        Text(
                          store.formatAmount(member.shares),
                          style: const TextStyle(
                            color: MelhikTheme.accentGold,
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          store.tr('የብድር አቅም (3x ቁጠባ)', 'Loan Capacity (3x)'),
                          style: const TextStyle(color: Colors.white70, fontSize: 12),
                        ),
                        Text(
                          store.formatAmount(member.loanCapacity),
                          style: const TextStyle(
                            color: Colors.white,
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

          const SizedBox(height: 20),
          Text(
            store.tr('ፈጣን አገልግሎቶች (Quick Services)', 'Quick Services'),
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
          ),
          const SizedBox(height: 12),

          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.55,
            children: [
              _serviceTile(
                icon: Icons.savings_rounded,
                title: store.tr('ቁጠባ ክፈል', 'Pay Savings'),
                subtitle: store.tr('ከ500 ብር ጀምሮ ያለገደብ', 'Min 500 ETB (No cap)'),
                onTap: () => _openPaymentSheet(
                  context,
                  store.tr('ወርሐዊ ቁጠባ (Savings)', 'Monthly Savings'),
                  500,
                ),
              ),
              _serviceTile(
                icon: Icons.pie_chart_rounded,
                title: store.tr('ሼር ግዛ', 'Buy Shares'),
                subtitle: store.tr('1 ሼር = 1,000 ብር', '1 Share = 1,000 ETB'),
                onTap: () => _openPaymentSheet(
                  context,
                  store.tr('የዕጣ / ሼር ግዢ (Shares)', 'Share Purchase'),
                  1000,
                ),
              ),
              _serviceTile(
                icon: Icons.app_registration_rounded,
                title: store.tr('መመዝገቢያ ክፈል', 'Pay Registration'),
                subtitle: store.tr('1,000 ብር', '1,000 ETB'),
                onTap: () => _openPaymentSheet(
                  context,
                  store.tr('የመመዝገቢያ ክፍያ (Registration)', 'Registration Fee'),
                  1000,
                ),
              ),
              _serviceTile(
                icon: Icons.payments_rounded,
                title: store.tr('ብድር መልስ', 'Repay Loan'),
                subtitle: store.tr('ወርሐዊ ብድር መክፈያ', 'Loan Repayment'),
                onTap: () => _openPaymentSheet(
                  context,
                  store.tr('የብድር ተመላሽ (Loan Repayment)', 'Loan Repayment'),
                  100,
                ),
              ),
              _serviceTile(
                icon: Icons.account_balance_wallet_rounded,
                title: store.tr('የማኅበሩ ካፒታል', 'Society Capital'),
                subtitle: store.formatAmount(store.totalSocietyCapital),
                onTap: () => onNavigateTab(3),
              ),
              _serviceTile(
                icon: Icons.menu_book_rounded,
                title: store.tr('መመሪያና ያግኙን', 'Guidelines & Contact'),
                subtitle: store.tr('ህጎች እና ስልክ/ቴሌግራም', 'Rules & Contact Info'),
                onTap: () => _showGuidelinesDialog(context),
              ),
            ],
          ),

          if (store.announcements.isNotEmpty) ...[
            const SizedBox(height: 20),
            Text(
              store.tr('የማኅበሩ ማስታወቂያዎች', 'Society Announcements'),
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
            ),
            const SizedBox(height: 10),
            ...store.announcements.take(3).map((ann) {
              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.campaign, color: MelhikTheme.accentGold, size: 20),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              ann['title'] ?? '',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: MelhikTheme.accentGold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        ann['message'] ?? '',
                        style: const TextStyle(color: Colors.white70, fontSize: 13),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ],
        ],
      ),
    );
  }

  Widget _serviceTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: MelhikTheme.cardDark,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: MelhikTheme.borderDark),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: MelhikTheme.accentGold, size: 26),
            const Spacer(),
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 13.5,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 11, color: MelhikTheme.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}
