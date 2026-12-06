import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'store.dart';
import 'widgets.dart';
import 'statement_tab.dart';
import 'loans_tab.dart';
import 'about_tab.dart';
import 'profile_tab.dart';
import 'admin_tab.dart';

class MainDashboard extends StatefulWidget {
  final AppStore store;
  final VoidCallback onLogout;
  const MainDashboard({super.key, required this.store, required this.onLogout});

  @override
  State<MainDashboard> createState() => _MainDashboardState();
}

class _MainDashboardState extends State<MainDashboard> {
  int _tabIndex = 0;

  @override
  Widget build(BuildContext context) {
    final user = widget.store.currentUser!;
    final isAdmin = user.isAdmin;

    final pages = <Widget>[
      HomeTab(store: widget.store, onSwitchTab: (i) => setState(() => _tabIndex = i)),
      StatementTab(store: widget.store),
      LoansTab(store: widget.store),
      AboutTab(store: widget.store),
      ProfileTab(store: widget.store, onLogout: widget.onLogout),
      if (isAdmin) AdminTab(store: widget.store),
    ];

    final navItems = <BottomNavigationBarItem>[
      const BottomNavigationBarItem(icon: Icon(Icons.home_rounded), label: 'ዋና ገጽ'),
      const BottomNavigationBarItem(icon: Icon(Icons.receipt_long_rounded), label: 'ሂሳብ'),
      const BottomNavigationBarItem(icon: Icon(Icons.account_balance_rounded), label: 'ብድር'),
      const BottomNavigationBarItem(icon: Icon(Icons.info_outline_rounded), label: 'ስለ ማህበሩ'),
      const BottomNavigationBarItem(icon: Icon(Icons.person_rounded), label: 'መገለጫ'),
      if (isAdmin) const BottomNavigationBarItem(icon: Icon(Icons.admin_panel_settings_rounded), label: 'አስተዳዳሪ'),
    ];

    if (_tabIndex >= pages.length) {
      _tabIndex = 0;
    }

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            PersistentMemberHeader(
              member: user,
              isAdmin: isAdmin,
              onLogout: widget.onLogout,
            ),
            Expanded(
              child: IndexedStack(
                index: _tabIndex,
                children: pages,
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _tabIndex,
        onTap: (idx) => setState(() => _tabIndex = idx),
        items: navItems,
      ),
    );
  }
}

class HomeTab extends StatefulWidget {
  final AppStore store;
  final Function(int) onSwitchTab;
  const HomeTab({super.key, required this.store, required this.onSwitchTab});

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  final _picker = ImagePicker();
  final _fmt = NumberFormat('#,##0.00', 'en_US');

  void _openDepositSheet() {
    final user = widget.store.currentUser!;
    final amountCtrl = TextEditingController();
    final refCtrl = TextEditingController();
    String selectedBank = 'CBE (1000245896321)';
    String selectedType = 'ወርሃዊ ቁጠባ (Monthly Savings)';
    String? receiptBase64;
    String? receiptName;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.navyCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'የክፍያ ደረሰኝ / ስክሪንሾት መላኪያ',
                      style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, color: AppTheme.textMuted),
                      onPressed: () => Navigator.pop(ctx),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: selectedType,
                  dropdownColor: AppTheme.navySurface,
                  decoration: const InputDecoration(labelText: 'የክፍያ አይነት'),
                  items: const [
                    DropdownMenuItem(value: 'ወርሃዊ ቁጠባ (Monthly Savings)', child: Text('ወርሃዊ ቁጠባ (Monthly Savings)')),
                    DropdownMenuItem(value: 'የአክሲዮን ክፍያ (Share Capital)', child: Text('የአክሲዮን ክፍያ (Share Capital)')),
                    DropdownMenuItem(value: 'የብድር መመለሻ (Loan Repayment)', child: Text('የብድር መመለሻ (Loan Repayment)')),
                    DropdownMenuItem(value: 'የመመዝገቢያ ክፍያ (Registration Fee)', child: Text('የመመዝገቢያ ክፍያ (Registration Fee)')),
                  ],
                  onChanged: (v) => setModalState(() => selectedType = v!),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: selectedBank,
                  dropdownColor: AppTheme.navySurface,
                  decoration: const InputDecoration(labelText: 'የተላከበት ባንክ'),
                  items: const [
                    DropdownMenuItem(value: 'CBE (1000245896321)', child: Text('CBE (1000245896321)')),
                    DropdownMenuItem(value: 'Awash Bank (01320458796500)', child: Text('Awash Bank (01320458796500)')),
                    DropdownMenuItem(value: 'Abyssinia Bank (88541236)', child: Text('Abyssinia Bank (88541236)')),
                    DropdownMenuItem(value: 'Telebirr (0911002233)', child: Text('Telebirr (0911002233)')),
                  ],
                  onChanged: (v) => setModalState(() => selectedBank = v!),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: amountCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: 'የተከፈለው የገንዘብ መጠን (ብር)',
                    prefixIcon: Icon(Icons.payments_outlined, color: AppTheme.gold),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: refCtrl,
                  decoration: const InputDecoration(
                    labelText: 'የባንክ Transaction ID / Reference ቁጥር',
                    prefixIcon: Icon(Icons.tag, color: AppTheme.gold),
                  ),
                ),
                const SizedBox(height: 14),
                OutlinedButton.icon(
                  onPressed: () async {
                    final XFile? file = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 75);
                    if (file != null) {
                      final bytes = await file.readAsBytes();
                      setModalState(() {
                        receiptBase64 = base64Encode(bytes);
                        receiptName = file.name;
                      });
                    }
                  },
                  icon: Icon(
                    receiptBase64 != null ? Icons.check_circle : Icons.upload_file,
                    color: receiptBase64 != null ? AppTheme.emerald : AppTheme.gold,
                  ),
                  label: Text(
                    receiptName ?? 'የደረሰኝ ስክሪንሾት ይምረጡ (ከጋለሪ)',
                    style: TextStyle(color: receiptBase64 != null ? AppTheme.emerald : AppTheme.gold),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: receiptBase64 != null ? AppTheme.emerald : AppTheme.gold),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
                const SizedBox(height: 18),
                ElevatedButton(
                  onPressed: () async {
                    final amt = double.tryParse(amountCtrl.text.trim()) ?? 0;
                    if (amt <= 0 || refCtrl.text.trim().isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('እባክዎ የገንዘብ መጠን እና Reference ቁጥር በትክክል ያስገቡ')),
                      );
                      return;
                    }
                    await widget.store.submitDeposit(
                      memberId: user.memberId,
                      memberName: user.fullName,
                      amount: amt,
                      bankName: selectedBank,
                      referenceNumber: refCtrl.text.trim(),
                      paymentType: selectedType,
                      receiptBase64: receiptBase64,
                    );
                    if (ctx.mounted) Navigator.pop(ctx);
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('ደረሰኝዎ በተሳካ ሁኔታ ተልኳል! አስተዳዳሪው ሲያረጋግጠው ሂሳብዎ ላይ ይታያል።'),
                          backgroundColor: AppTheme.emerald,
                        ),
                      );
                    }
                  },
                  child: const Text('ደረሰኝ ላክ'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showRulesModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.navyCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.75,
        maxChildSize: 0.92,
        minChildSize: 0.5,
        expand: false,
        builder: (_, ctrl) => ListView(
          controller: ctrl,
          padding: const EdgeInsets.all(20),
          children: [
            const Text(
              'የአንድነት ህብረት ስራ ማህበር መመሪያዎችና ደንቦች',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.gold),
            ),
            const SizedBox(height: 14),
            _ruleItem('1. አዲስ አባልነት መስፈርቶች', '• የመመዝገቢያ ክፍያ፡ 1,000 ብር (የማይመለስ)
• ዝቅተኛ አክሲዮን፡ 3,000 ብር (3 አክሲዮኖች)
• የታደሰ የፋይዳ (Fayda) መታወቂያ እና የወራሽ መረጃ የግድ ነው።'),
            _ruleItem('2. ወርሃዊ ቁጠባ', '• ዝቅተኛ ወርሃዊ ቁጠባ፡ 1,500 ብር
• ቁጠባ እስከ እያንዳንዱ ወር 15 ቀን ድረስ መከፈል አለበት።
• ዘግይቶ ለሚከፈል ቁጠባ በየወሩ 5% ቅጣት ይታሰባል።'),
            _ruleItem('3. የብድር መመሪያዎች', '• አባሉ ቢያንስ 6 ተከታታይ ወራት በመደበኛነት መቆጠብ አለበት።
• የብድር መጠን፡ ከጠቅላላ ቁጠባና አክሲዮን እስከ 3 እጥፍ (300%)።
• የብድር ወለድ፡ 9.5% በዓመት (በቀሪ ሂሳብ ላይ የሚታሰብ)።
• የመመለሻ ጊዜ፡ እስከ 36 ወራት (3 ዓመት)።'),
            _ruleItem('4. የትርፍ ክፍፍል (Dividend)', '• በዓመቱ መጨረሻ ከተጣራ ትርፍ ላይ 70% ለአባላት እንደ አክሲዮናቸውና ቁጠባቸው መጠን ይከፋፈላል።'),
          ],
        ),
      ),
    );
  }

  Widget _ruleItem(String title, String body) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.navySurface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.emerald, fontSize: 15)),
          const SizedBox(height: 6),
          Text(body, style: const TextStyle(color: Colors.white70, height: 1.5, fontSize: 13)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = widget.store.currentUser!;
    final totalWealth = user.savingsBalance + user.shareBalance;
    final maxLoan = widget.store.maxLoanEligible(user);
    final pendingDeposits = widget.store.deposits
        .where((d) => d.memberId == user.memberId && d.status == 'Pending')
        .length;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Wealth Summary Hero Card
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF0F294A), Color(0xFF0A1628)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppTheme.gold.withOpacity(0.5)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('ጠቅላላ የተጠራቀመ ሀብት (ቁጠባ + አክሲዮን)', style: TextStyle(color: AppTheme.textMuted, fontSize: 12)),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppTheme.emerald.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '${user.consecutiveMonths} ወራት ቆጥበዋል',
                      style: const TextStyle(color: AppTheme.emerald, fontSize: 11, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                '${_fmt.format(totalWealth)} ብር',
                style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: AppTheme.gold),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _miniStat('መደበኛ ቁጠባ', '${_fmt.format(user.savingsBalance)} ብር', AppTheme.emerald),
                  ),
                  Container(width: 1, height: 34, color: AppTheme.border),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(left: 14),
                      child: _miniStat('የአክሲዮን ድርሻ (${user.shareCount})', '${_fmt.format(user.shareBalance)} ብር', Colors.lightBlueAccent),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Loan Eligibility Banner
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: AppTheme.navyCard,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppTheme.border),
          ),
          child: Row(
            children: [
              const Icon(Icons.verified_rounded, color: AppTheme.gold, size: 26),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('የብድር አቅምዎ (እስከ 300%)', style: TextStyle(color: AppTheme.textMuted, fontSize: 12)),
                    Text(
                      '${_fmt.format(maxLoan)} ብር',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.white),
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: () => widget.onSwitchTab(2),
                child: const Text('ብድር ይጠይቁ ->', style: TextStyle(color: AppTheme.gold, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),

        // 6 Quick Services Grid
        const Text('ፈጣን አገልግሎቶች', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        GridView.count(
          crossAxisCount: 3,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 1.05,
          children: [
            _quickTile(Icons.upload_rounded, 'ደረሰኝ ላክ', AppTheme.emerald, _openDepositSheet, badge: pendingDeposits > 0 ? '$pendingDeposits' : null),
            _quickTile(Icons.request_quote_rounded, 'ብድር ጠይቅ', AppTheme.gold, () => widget.onSwitchTab(2)),
            _quickTile(Icons.receipt_long_rounded, 'የሂሳብ መግለጫ', Colors.lightBlueAccent, () => widget.onSwitchTab(1)),
            _quickTile(Icons.calculate_rounded, 'የብድር ማስያ', Colors.purpleAccent, () => widget.onSwitchTab(2)),
            _quickTile(Icons.menu_book_rounded, 'መመሪያና ደንብ', Colors.orangeAccent, _showRulesModal),
            _quickTile(Icons.support_agent_rounded, 'ስለ ማህበሩ', Colors.tealAccent, () => widget.onSwitchTab(3)),
          ],
        ),
        const SizedBox(height: 18),

        // Official Bank Accounts Card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppTheme.navyCard,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppTheme.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              Row(
                children: [
                  Icon(Icons.account_balance, color: AppTheme.gold, size: 20),
                  SizedBox(width: 8),
                  Text('የማህበሩ ኦፊሴላዊ የባንክ ሂሳቦች', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                ],
              ),
              SizedBox(height: 10),
              Text('• ንግድ ባንክ (CBE): 1000245896321', style: TextStyle(color: Colors.white70, fontSize: 13)),
              SizedBox(height: 4),
              Text('• አዋሽ ባንክ (Awash): 01320458796500', style: TextStyle(color: Colors.white70, fontSize: 13)),
              SizedBox(height: 4),
              Text('• አቢሲኒያ ባንክ (BOA): 88541236', style: TextStyle(color: Colors.white70, fontSize: 13)),
              SizedBox(height: 4),
              Text('• ቴሌብር (Telebirr Merchant): 0911002233', style: TextStyle(color: Colors.white70, fontSize: 13)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _miniStat(String label, String value, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: AppTheme.textMuted, fontSize: 11)),
        const SizedBox(height: 3),
        Text(value, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 14)),
      ],
    );
  }

  Widget _quickTile(IconData icon, String title, Color color, VoidCallback onTap, {String? badge}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        decoration: BoxDecoration(
          color: AppTheme.navyCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.border),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.14),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: color, size: 24),
                ),
                const SizedBox(height: 8),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                ),
              ],
            ),
            if (badge != null)
              Positioned(
                top: 8,
                right: 8,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppTheme.gold,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(badge, style: const TextStyle(color: Colors.black, fontSize: 10, fontWeight: FontWeight.bold)),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
