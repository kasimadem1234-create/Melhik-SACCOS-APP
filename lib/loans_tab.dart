import 'dart:math';
import 'package:flutter/material.dart';
import 'store.dart';
import 'widgets.dart';

class LoansTab extends StatefulWidget {
  const LoansTab({super.key});

  @override
  State<LoansTab> createState() => _LoansTabState();
}

class _LoansTabState extends State<LoansTab> {
  final _amountController = TextEditingController(text: '3000');
  int _months = 12;
  String _collateralType = 'Member Guarantor';
  String? _selectedGuarantorId;
  final _assetDescController = TextEditingController();
  final _purposeController = TextEditingController();
  bool _showSchedule = true;

  @override
  void dispose() {
    _amountController.dispose();
    _assetDescController.dispose();
    _purposeController.dispose();
    super.dispose();
  }

  // Declining balance monthly payment calculation (12% annual = 1% monthly)
  double _calcMonthlyPayment(double principal, int months) {
    if (principal <= 0 || months <= 0) return 0;
    const double r = 0.12 / 12.0;
    final double factor = pow(1 + r, months).toDouble();
    return principal * (r * factor) / (factor - 1);
  }

  List<Map<String, double>> _buildSchedule(double principal, int months) {
    final List<Map<String, double>> rows = [];
    if (principal <= 0 || months <= 0) return rows;
    const double r = 0.12 / 12.0;
    final double emi = _calcMonthlyPayment(principal, months);
    double balance = principal;
    for (int m = 1; m <= months; m++) {
      final double interest = balance * r;
      double principalPart = emi - interest;
      if (m == months) {
        principalPart = balance;
      }
      final double payment = principalPart + interest;
      balance = max(0, balance - principalPart);
      rows.add({
        'month': m.toDouble(),
        'payment': payment,
        'principal': principalPart,
        'interest': interest,
        'balance': balance,
      });
    }
    return rows;
  }

  @override
  Widget build(BuildContext context) {
    final store = AppStore.instance;
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final member = store.currentUser;
        if (member == null) return const SizedBox.shrink();

        final double maxCapacity = member.loanCapacity;
        final double enteredAmount = double.tryParse(_amountController.text.trim()) ?? 0.0;
        final bool exceedsCapacity = enteredAmount > maxCapacity;

        final schedule = _buildSchedule(enteredAmount, _months);
        final double monthlyPayment =
            schedule.isNotEmpty ? schedule.first['payment']! : 0.0;
        final double totalReturn =
            schedule.fold(0.0, (sum, row) => sum + row['payment']!);
        final double totalInterest = max(0.0, totalReturn - enteredAmount);

        // Eligible guarantors (active members excluding self)
        final eligibleGuarantors = store.members
            .where((m) => m.memberId != member.memberId && m.status == 'Active')
            .toList();

        MemberModel? selectedGuarantor;
        if (_selectedGuarantorId != null) {
          for (final g in eligibleGuarantors) {
            if (g.memberId == _selectedGuarantorId) {
              selectedGuarantor = g;
              break;
            }
          }
        }

        // Pending guarantor requests sent TO this member
        final incomingGuarantorRequests = store.loans
            .where((l) =>
                l.guarantorId == member.memberId &&
                l.guarantorStatus == 'Pending')
            .toList();

        // Member's own loans
        final myLoans = store.loans
            .where((l) => l.memberId == member.memberId)
            .toList();

        return SecureScreenWrapper(
          child: Scaffold(
            backgroundColor: MelhikTheme.bgDark,
            body: SafeArea(
              child: Column(
                children: [
                  const MemberPersistentHeader(),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // 1. INCOMING GUARANTOR APPROVAL REQUESTS (If any)
                          if (incomingGuarantorRequests.isNotEmpty) ...[
                            _buildIncomingGuarantorSection(
                                context, store, incomingGuarantorRequests),
                            const SizedBox(height: 16),
                          ],

                          // 2. LOAN CAPACITY & ELIGIBILITY BANNER
                          _buildCapacityCard(store, member, maxCapacity),
                          const SizedBox(height: 16),

                          // 3. LOAN APPLICATION & CALCULATOR CARD
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: MelhikTheme.cardDark,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: exceedsCapacity
                                    ? Colors.redAccent
                                    : MelhikTheme.gold.withOpacity(0.35),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    const Icon(Icons.request_quote,
                                        color: MelhikTheme.gold),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        store.tr(
                                          'የብድር ማመልከቻ እና ክፍያ ማስያ',
                                          'Loan Application & Repayment Calculator',
                                        ),
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 14),

                                // Loan Amount Input
                                TextField(
                                  controller: _amountController,
                                  keyboardType: TextInputType.number,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  onChanged: (_) => setState(() {}),
                                  decoration: InputDecoration(
                                    labelText: store.tr(
                                      'የሚፈለገው የብድር መጠን (ETB)',
                                      'Requested Loan Amount (ETB)',
                                    ),
                                    labelStyle:
                                        const TextStyle(color: Colors.white70),
                                    helperText: store.tr(
                                      'ከፍተኛ የሚፈቀድልዎት መጠን: ${store.formatMoney(maxCapacity)}',
                                      'Maximum allowed limit: ${store.formatMoney(maxCapacity)}',
                                    ),
                                    helperStyle: const TextStyle(
                                        color: MelhikTheme.gold),
                                    prefixIcon: const Icon(Icons.payments,
                                        color: MelhikTheme.emeraldLight),
                                    filled: true,
                                    fillColor: MelhikTheme.bgDark,
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide: BorderSide(
                                        color: exceedsCapacity
                                            ? Colors.redAccent
                                            : Colors.white24,
                                      ),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide: BorderSide(
                                        color: exceedsCapacity
                                            ? Colors.redAccent
                                            : MelhikTheme.emeraldLight,
                                        width: 2,
                                      ),
                                    ),
                                  ),
                                ),

                                // STRICT CAP WARNING BANNER
                                if (exceedsCapacity) ...[
                                  const SizedBox(height: 10),
                                  Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: Colors.red.withOpacity(0.18),
                                      borderRadius: BorderRadius.circular(10),
                                      border:
                                          Border.all(color: Colors.redAccent),
                                    ),
                                    child: Row(
                                      children: [
                                        const Icon(Icons.block,
                                            color: Colors.redAccent),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: Text(
                                            store.tr(
                                              'የተከለከለ መጠን! መበደር ከሚችሉት (${store.formatMoney(maxCapacity)}) በላይ ማስገባት አይችሉም።',
                                              'Amount Blocked! You cannot enter more than your loan limit (${store.formatMoney(maxCapacity)}).',
                                            ),
                                            style: const TextStyle(
                                              color: Colors.redAccent,
                                              fontWeight: FontWeight.w600,
                                              fontSize: 13,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],

                                const SizedBox(height: 16),

                                // Duration Selector (Months)
                                Text(
                                  store.tr(
                                    'የመመለሻ ጊዜ (በወራት): $_months ወር',
                                    'Repayment Duration: $_months Months',
                                  ),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Slider(
                                  value: _months.toDouble(),
                                  min: 3,
                                  max: 36,
                                  divisions: 11,
                                  activeColor: MelhikTheme.emeraldLight,
                                  inactiveColor: Colors.white24,
                                  label: '$_months',
                                  onChanged: (val) {
                                    setState(() {
                                      _months = val.round();
                                    });
                                  },
                                ),
                                Wrap(
                                  spacing: 8,
                                  children: [6, 12, 18, 24, 36].map((m) {
                                    final selected = _months == m;
                                    return ChoiceChip(
                                      label: Text(
                                        store.tr('$m ወር', '$m Mos'),
                                        style: TextStyle(
                                          color: selected
                                              ? Colors.white
                                              : Colors.white70,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      selected: selected,
                                      selectedColor: MelhikTheme.emerald,
                                      backgroundColor: MelhikTheme.bgDark,
                                      onSelected: (_) =>
                                          setState(() => _months = m),
                                    );
                                  }).toList(),
                                ),

                                const SizedBox(height: 16),

                                // LIVE REPAYMENT SUMMARY BOX
                                Container(
                                  padding: const EdgeInsets.all(14),
                                  decoration: BoxDecoration(
                                    color: MelhikTheme.bgDark,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                        color: MelhikTheme.emerald
                                            .withOpacity(0.5)),
                                  ),
                                  child: Column(
                                    children: [
                                      _summaryRow(
                                        store.tr('ወርሐዊ ክፍያ (12% ቀሪ ሒሳብ)',
                                            'Monthly Payment (12% Declining)'),
                                        '${monthlyPayment.toStringAsFixed(2)} ETB',
                                        highlight: true,
                                      ),
                                      const Divider(color: Colors.white12),
                                      _summaryRow(
                                        store.tr('ጠቅላላ የ12% ወለድ',
                                            'Total 12% Interest'),
                                        '${totalInterest.toStringAsFixed(2)} ETB',
                                      ),
                                      const SizedBox(height: 6),
                                      _summaryRow(
                                        store.tr(
                                            'ጠቅላላ ተመላሽ ገንዘብ', 'Total Repayment'),
                                        '${totalReturn.toStringAsFixed(2)} ETB',
                                      ),
                                      const SizedBox(height: 10),
                                      InkWell(
                                        onTap: () => setState(() =>
                                            _showSchedule = !_showSchedule),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Icon(
                                              _showSchedule
                                                  ? Icons.expand_less
                                                  : Icons.table_chart,
                                              color: MelhikTheme.gold,
                                              size: 18,
                                            ),
                                            const SizedBox(width: 6),
                                            Text(
                                              _showSchedule
                                                  ? store.tr(
                                                      'የወር በወር ክፍያ ማሳያ ደብቅ',
                                                      'Hide Monthly Repayment Schedule')
                                                  : store.tr(
                                                      'የወር በወር ክፍያ ማሳያ ይመልከቱ',
                                                      'View Monthly Repayment Schedule'),
                                              style: const TextStyle(
                                                color: MelhikTheme.gold,
                                                fontWeight: FontWeight.bold,
                                                fontSize: 13,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      if (_showSchedule &&
                                          schedule.isNotEmpty &&
                                          !exceedsCapacity) ...[
                                        const SizedBox(height: 10),
                                        _buildScheduleTable(store, schedule),
                                      ],
                                    ],
                                  ),
                                ),

                                const SizedBox(height: 16),

                                // COLLATERAL TYPE SELECTION
                                Text(
                                  store.tr('የዋስትና ዓይነት ይምረጡ',
                                      'Select Collateral / Guarantee Type'),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                DropdownButtonFormField<String>(
                                  value: _collateralType,
                                  dropdownColor: MelhikTheme.cardDark,
                                  style: const TextStyle(color: Colors.white),
                                  decoration: InputDecoration(
                                    filled: true,
                                    fillColor: MelhikTheme.bgDark,
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  items: [
                                    DropdownMenuItem(
                                      value: 'Member Guarantor',
                                      child: Text(store.tr(
                                          'የአባል ዋስትና (Member Guarantor)',
                                          'Member Guarantor')),
                                    ),
                                    DropdownMenuItem(
                                      value: 'Own Savings & Shares',
                                      child: Text(store.tr(
                                          'የራስ ቁጠባና ሼር (Own Savings & Shares)',
                                          'Own Savings & Shares')),
                                    ),
                                    DropdownMenuItem(
                                      value: 'Property / Vehicle Collateral',
                                      child: Text(store.tr(
                                          'የንብረት / መኪና ዋስትና (Property)',
                                          'Property / Vehicle Collateral')),
                                    ),
                                  ],
                                  onChanged: (val) {
                                    if (val != null) {
                                      setState(() => _collateralType = val);
                                    }
                                  },
                                ),

                                // MEMBER GUARANTOR DROPDOWN + FULL DETAILS PREVIEW
                                if (_collateralType == 'Member Guarantor') ...[
                                  const SizedBox(height: 14),
                                  Text(
                                    store.tr(
                                      'የዋሱን የአባል መለያ ቁጥር ይምረጡ',
                                      'Select Guarantor Member ID',
                                    ),
                                    style: const TextStyle(
                                      color: MelhikTheme.gold,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  DropdownButtonFormField<String>(
                                    value: _selectedGuarantorId,
                                    isExpanded: true,
                                    dropdownColor: MelhikTheme.cardDark,
                                    style: const TextStyle(color: Colors.white),
                                    hint: Text(
                                      store.tr('የአባል መለያ ይምረጡ...',
                                          'Choose Member ID...'),
                                      style: const TextStyle(
                                          color: Colors.white54),
                                    ),
                                    decoration: InputDecoration(
                                      filled: true,
                                      fillColor: MelhikTheme.bgDark,
                                      prefixIcon: const Icon(Icons.person_search,
                                          color: MelhikTheme.gold),
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    items: eligibleGuarantors.map((g) {
                                      return DropdownMenuItem<String>(
                                        value: g.memberId,
                                        child: Text(
                                          '${g.memberId} - ${g.fullName}',
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      );
                                    }).toList(),
                                    onChanged: (val) {
                                      setState(() => _selectedGuarantorId = val);
                                    },
                                  ),

                                  // FULL GUARANTOR DETAILS CARD
                                  if (selectedGuarantor != null) ...[
                                    const SizedBox(height: 12),
                                    Container(
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: MelhikTheme.emerald
                                            .withOpacity(0.14),
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(
                                            color: MelhikTheme.emeraldLight),
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              const Icon(Icons.verified_user,
                                                  color:
                                                      MelhikTheme.emeraldLight,
                                                  size: 20),
                                              const SizedBox(width: 8),
                                              Text(
                                                store.tr('የዋሱ ሙሉ መረጃ',
                                                    'Guarantor Full Details'),
                                                style: const TextStyle(
                                                  color:
                                                      MelhikTheme.emeraldLight,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ],
                                          ),
                                          const Divider(color: Colors.white12),
                                          _detailLine(
                                              store.tr('ሙሉ ስም:', 'Full Name:'),
                                              selectedGuarantor.fullName),
                                          _detailLine(
                                              store.tr('መለያ ቁጥር:', 'Member ID:'),
                                              selectedGuarantor.memberId),
                                          _detailLine(
                                              store.tr('ስልክ ቁጥር:', 'Phone:'),
                                              selectedGuarantor.phone),
                                          _detailLine(
                                              store.tr('ጾታ / ዕድሜ:',
                                                  'Gender / Age:'),
                                              '${selectedGuarantor.gender} | ${selectedGuarantor.age}'),
                                          _detailLine(
                                              store.tr('አጠቃላይ ቁጠባ:',
                                                  'Total Savings:'),
                                              '${selectedGuarantor.savings.toStringAsFixed(2)} ETB'),
                                          _detailLine(
                                              store.tr('አጠቃላይ ሼር:',
                                                  'Total Shares:'),
                                              '${selectedGuarantor.shares.toStringAsFixed(2)} ETB'),
                                          _detailLine(
                                              store.tr('የዋስትና አቅም:',
                                                  'Guarantee Capacity:'),
                                              '${(selectedGuarantor.savings + selectedGuarantor.shares).toStringAsFixed(2)} ETB'),
                                          const SizedBox(height: 6),
                                          Text(
                                            store.tr(
                                              'ማሳሰቢያ፡ ማመልከቻውን ሲልኩ ለዋሱ (${selectedGuarantor.fullName}) የማረጋገጫ መልእክት ይደርሰዋል።',
                                              'Note: Submitting sends an approval request directly to ${selectedGuarantor.fullName}.',
                                            ),
                                            style: const TextStyle(
                                              color: MelhikTheme.gold,
                                              fontSize: 12,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ] else if (_collateralType ==
                                    'Property / Vehicle Collateral') ...[
                                  const SizedBox(height: 12),
                                  TextField(
                                    controller: _assetDescController,
                                    style: const TextStyle(color: Colors.white),
                                    decoration: InputDecoration(
                                      labelText: store.tr(
                                        'የንብረት / የመኪና ሊብሬ ዝርዝር',
                                        'Property / Vehicle Title Details',
                                      ),
                                      labelStyle: const TextStyle(
                                          color: Colors.white70),
                                      filled: true,
                                      fillColor: MelhikTheme.bgDark,
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                  ),
                                ],

                                const SizedBox(height: 14),
                                TextField(
                                  controller: _purposeController,
                                  style: const TextStyle(color: Colors.white),
                                  decoration: InputDecoration(
                                    labelText: store.tr(
                                        'የብድሩ ዓላማ (Purpose)', 'Loan Purpose'),
                                    labelStyle:
                                        const TextStyle(color: Colors.white70),
                                    filled: true,
                                    fillColor: MelhikTheme.bgDark,
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                ),

                                const SizedBox(height: 18),

                                // SUBMIT LOAN BUTTON
                                SizedBox(
                                  width: double.infinity,
                                  height: 50,
                                  child: ElevatedButton.icon(
                                    onPressed: exceedsCapacity ||
                                            enteredAmount <= 0
                                        ? null
                                        : () => _submitLoan(
                                              context,
                                              store,
                                              member,
                                              enteredAmount,
                                              monthlyPayment,
                                              totalReturn,
                                              selectedGuarantor,
                                            ),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: MelhikTheme.emerald,
                                      disabledBackgroundColor: Colors.white12,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    icon: const Icon(Icons.send,
                                        color: Colors.white),
                                    label: Text(
                                      store.tr(
                                        'የብድር ማመልከቻ ላክ',
                                        'Submit Loan Application',
                                      ),
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 20),

                          // 4. MY LOAN APPLICATIONS & STATUS
                          Text(
                            store.tr('የእኔ የብድር ጥያቄዎች', 'My Loan Applications'),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 10),
                          if (myLoans.isEmpty)
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: MelhikTheme.cardDark,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                store.tr('እስካሁን ያቀረቡት የብድር ጥያቄ የለም።',
                                    'No loan applications submitted yet.'),
                                style: const TextStyle(color: Colors.white60),
                              ),
                            )
                          else
                            ...myLoans.map(
                                (loan) => _buildMyLoanCard(store, loan)),
                        ],
                      ),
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

  Widget _buildIncomingGuarantorSection(
      BuildContext context, AppStore store, List<LoanRequest> requests) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: MelhikTheme.gold.withOpacity(0.15),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: MelhikTheme.gold, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.notifications_active, color: MelhikTheme.gold),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  store.tr(
                    'የዋስትና ማረጋገጫ ጥያቄ ደርሶዎታል (${requests.length})',
                    'Incoming Guarantor Approval Requests (${requests.length})',
                  ),
                  style: const TextStyle(
                    color: MelhikTheme.gold,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ...requests.map((req) {
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: MelhikTheme.bgDark,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    store.tr(
                      'ተበዳሪ: ${req.memberName} (${req.memberId})',
                      'Borrower: ${req.memberName} (${req.memberId})',
                    ),
                    style: const TextStyle(
                        color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    store.tr(
                      'የብድር መጠን: ${req.amount.toStringAsFixed(2)} ETB | ለ ${req.months} ወር',
                      'Loan Amount: ${req.amount.toStringAsFixed(2)} ETB | ${req.months} Months',
                    ),
                    style: const TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () {
                            store.respondToGuarantorRequest(req.id, true);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                backgroundColor: MelhikTheme.emerald,
                                content: Text(store.tr(
                                  'ዋስትናውን አጽድቀዋል!',
                                  'Guarantee approved!',
                                )),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: MelhikTheme.emerald,
                          ),
                          icon: const Icon(Icons.check_circle,
                              color: Colors.white, size: 18),
                          label: Text(
                            store.tr('አጽድቅ (Approve)', 'Approve'),
                            style: const TextStyle(color: Colors.white),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            store.respondToGuarantorRequest(req.id, false);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                backgroundColor: Colors.redAccent,
                                content: Text(store.tr(
                                  'ዋስትናውን ሽረዋል!',
                                  'Guarantee rejected!',
                                )),
                              ),
                            );
                          },
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: Colors.redAccent),
                          ),
                          icon: const Icon(Icons.cancel,
                              color: Colors.redAccent, size: 18),
                          label: Text(
                            store.tr('ሻር (Reject)', 'Reject'),
                            style: const TextStyle(color: Colors.redAccent),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildCapacityCard(
      AppStore store, MemberModel member, double maxCapacity) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [MelhikTheme.emerald, Color(0xFF004D30)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            store.tr('የእርስዎ ከፍተኛ የብድር አቅም (ቁጠባ × 3)',
                'Your Maximum Loan Capacity (Savings × 3)'),
            style: const TextStyle(color: Colors.white70, fontSize: 13),
          ),
          const SizedBox(height: 6),
          Text(
            store.formatMoney(maxCapacity),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                store.tr('ቁጠባ: ${store.formatMoney(member.savings)}',
                    'Savings: ${store.formatMoney(member.savings)}'),
                style: const TextStyle(color: Colors.white, fontSize: 12),
              ),
              Text(
                store.tr('ቀሪ ብድር: ${store.formatMoney(member.loanRemaining)}',
                    'Active Loan: ${store.formatMoney(member.loanRemaining)}'),
                style: const TextStyle(color: MelhikTheme.gold, fontSize: 12),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildScheduleTable(AppStore store, List<Map<String, double>> rows) {
    return Container(
      constraints: const BoxConstraints(maxHeight: 220),
      decoration: BoxDecoration(
        color: MelhikTheme.cardDark,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.white12),
      ),
      child: SingleChildScrollView(
        child: Table(
          border: TableBorder.symmetric(
            inside: const BorderSide(color: Colors.white10),
          ),
          columnWidths: const {
            0: FlexColumnWidth(1),
            1: FlexColumnWidth(2),
            2: FlexColumnWidth(1.8),
            3: FlexColumnWidth(2),
          },
          children: [
            TableRow(
              decoration: BoxDecoration(
                color: MelhikTheme.emerald.withOpacity(0.3),
              ),
              children: [
                _tableHeader(store.tr('ወር', 'Mo')),
                _tableHeader(store.tr('ክፍያ', 'Payment')),
                _tableHeader(store.tr('ወለድ', 'Interest')),
                _tableHeader(store.tr('ቀሪ', 'Balance')),
              ],
            ),
            ...rows.map((r) {
              return TableRow(
                children: [
                  _tableCell(r['month']!.toInt().toString()),
                  _tableCell(r['payment']!.toStringAsFixed(0)),
                  _tableCell(r['interest']!.toStringAsFixed(0)),
                  _tableCell(r['balance']!.toStringAsFixed(0)),
                ],
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _tableHeader(String text) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: const TextStyle(
              color: MelhikTheme.gold,
              fontWeight: FontWeight.bold,
              fontSize: 12),
        ),
      );

  Widget _tableCell(String text) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 4),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.white70, fontSize: 12),
        ),
      );

  Widget _summaryRow(String label, String value, {bool highlight = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: const TextStyle(color: Colors.white70, fontSize: 13)),
        Text(
          value,
          style: TextStyle(
            color: highlight ? MelhikTheme.gold : Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: highlight ? 15 : 13,
          ),
        ),
      ],
    );
  }

  Widget _detailLine(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: const TextStyle(color: Colors.white70, fontSize: 12)),
          Text(value,
              style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildMyLoanCard(AppStore store, LoanRequest loan) {
    Color statusColor = Colors.orangeAccent;
    if (loan.status == 'Approved') statusColor = MelhikTheme.emeraldLight;
    if (loan.status == 'Rejected') statusColor = Colors.redAccent;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: MelhikTheme.cardDark,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${loan.amount.toStringAsFixed(2)} ETB (${loan.months} ${store.tr('ወር', 'Mos')})',
                style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 15),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.18),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  loan.status,
                  style: TextStyle(
                      color: statusColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 12),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            store.tr(
              'ወርሐዊ ክፍያ: ${loan.monthlyPayment.toStringAsFixed(2)} ETB | ዋስትና: ${loan.collateralType}',
              'Monthly: ${loan.monthlyPayment.toStringAsFixed(2)} ETB | Collateral: ${loan.collateralType}',
            ),
            style: const TextStyle(color: Colors.white70, fontSize: 12),
          ),
          if (loan.collateralType == 'Member Guarantor' &&
              loan.guarantorId != null) ...[
            const SizedBox(height: 4),
            Text(
              store.tr(
                'ዋስ: ${loan.guarantorName} (${loan.guarantorId}) — ሁኔታ: ${loan.guarantorStatus}',
                'Guarantor: ${loan.guarantorName} (${loan.guarantorId}) — Status: ${loan.guarantorStatus}',
              ),
              style: TextStyle(
                color: loan.guarantorStatus == 'Approved'
                    ? MelhikTheme.emeraldLight
                    : (loan.guarantorStatus == 'Rejected'
                        ? Colors.redAccent
                        : MelhikTheme.gold),
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _submitLoan(
    BuildContext context,
    AppStore store,
    MemberModel member,
    double amount,
    double monthlyPayment,
    double totalReturn,
    MemberModel? guarantor,
  ) {
    if (amount > member.loanCapacity) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.redAccent,
          content: Text(store.tr(
            'መበደር ከሚችሉት በላይ ማስገባት አይችሉም!',
            'Cannot exceed your maximum loan limit!',
          )),
        ),
      );
      return;
    }

    if (_collateralType == 'Member Guarantor' && guarantor == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.redAccent,
          content: Text(store.tr(
            'እባክዎ መጀመሪያ የዋሱን የአባል መለያ ይምረጡ!',
            'Please select a Member Guarantor first!',
          )),
        ),
      );
      return;
    }

    final req = LoanRequest(
      id: 'LN-${DateTime.now().millisecondsSinceEpoch}',
      memberId: member.memberId,
      memberName: member.fullName,
      amount: amount,
      months: _months,
      monthlyPayment: monthlyPayment,
      totalReturn: totalReturn,
      collateralType: _collateralType,
      guarantorId: guarantor?.memberId,
      guarantorName: guarantor?.fullName,
      guarantorStatus:
          _collateralType == 'Member Guarantor' ? 'Pending' : 'N/A',
      assetDetails: _assetDescController.text.trim(),
      purpose: _purposeController.text.trim(),
      status: 'Pending',
    );

    store.submitLoanRequest(req);
    _purposeController.clear();
    _assetDescController.clear();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: MelhikTheme.emerald,
        content: Text(
          _collateralType == 'Member Guarantor'
              ? store.tr(
                  'የብድር ጥያቄዎ ተልኳል! ለዋሱ (${guarantor!.fullName}) የማረጋገጫ መልእክት ደርሶታል።',
                  'Loan request submitted! Approval notification sent to ${guarantor!.fullName}.',
                )
              : store.tr(
                  'የብድር ማመልከቻዎ በተሳካ ሁኔታ ተልኳል!',
                  'Loan application submitted successfully!',
                ),
        ),
      ),
    );
  }
}
