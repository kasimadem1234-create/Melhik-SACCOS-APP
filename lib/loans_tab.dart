import 'package:flutter/material.dart';
import 'store.dart';
import 'widgets.dart';

class LoansTab extends StatefulWidget {
  final AppStore store;
  const LoansTab({super.key, required this.store});

  @override
  State<LoansTab> createState() => _LoansTabState();
}

class _LoansTabState extends State<LoansTab> {
  double _amount = 30000;
  int _months = 12;
  String _loanType = 'መደበኛ ብድር (10.5%)';
  final _purposeCtrl = TextEditingController();

  double get _rate {
    if (_loanType.contains('አስቸኳይ')) return 0.12;
    if (_loanType.contains('የንግድ')) return 0.115;
    return 0.105;
  }

  double get _monthlyPayment {
    final totalWithInterest = _amount + (_amount * _rate * (_months / 12.0));
    return totalWithInterest / _months;
  }

  @override
  void dispose() {
    _purposeCtrl.dispose();
    super.dispose();
  }

  void _submitLoanRequest(Member member) {
    final maxAllowed = member.totalBalance * 3;
    if (_amount > maxAllowed) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('ከፍተኛው የሚፈቀድልዎት ብድር ${formatBirr(maxAllowed)} ብቻ ነው።'),
          backgroundColor: kRed,
        ),
      );
      return;
    }
    if (_purposeCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('እባክዎ የብድሩን ዓላማ በአጭሩ ይግለጹ።'),
          backgroundColor: kRed,
        ),
      );
      return;
    }

    widget.store.submitLoan(
      memberId: member.id,
      memberName: member.fullName,
      amount: _amount,
      months: _months,
      loanType: _loanType,
      purpose: _purposeCtrl.text.trim(),
    );

    _purposeCtrl.clear();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('የብድር ጥያቄዎ በተሳካ ሁኔታ ተልኳል! የብድር ኮሚቴ ሲያጸድቀው ማሳወቂያ ይደርስዎታል።'),
        backgroundColor: kGreen,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final member = widget.store.currentUser;
    if (member == null) return const SizedBox.shrink();

    final maxAllowed = member.totalBalance * 3;
    final myLoans = widget.store.loanRequests.where((l) => l.memberId == member.id).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF102A54), Color(0xFF1A3A6E)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: kGold.withValues(alpha: 0.4)),
            ),
            child: Row(
              children: [
                const Icon(Icons.account_balance, color: kGold, size: 32),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'የብድር ብቁነት ገደብ (3 እጥፍ)',
                        style: TextStyle(color: kTextMuted, fontSize: 12),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        formatBirr(maxAllowed),
                        style: const TextStyle(color: kGold, fontSize: 22, fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'በአጠቃላይ ቁጠባና አክሲዮን (${formatBirr(member.totalBalance)}) መሰረት',
                        style: const TextStyle(color: kTextMuted, fontSize: 11),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'የብድር ማስያ እና መጠየቂያ',
            style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: kCardBg,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: kBorderColor),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('የብድር ዓይነት ይምረጡ', style: TextStyle(color: kTextMuted, fontSize: 12)),
                const SizedBox(height: 6),
                DropdownButtonFormField<String>(
                  value: _loanType,
                  dropdownColor: kCardBg,
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: kBgDark,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'መደበኛ ብድር (10.5%)', child: Text('መደበኛ ብድር (10.5% ዓመታዊ ወለድ)')),
                    DropdownMenuItem(value: 'የንግድ ማስፋፊያ ብድር (11.5%)', child: Text('የንግድ ማስፋፊያ ብድር (11.5% ወለድ)')),
                    DropdownMenuItem(value: 'አስቸኳይ ብድር (12.0%)', child: Text('አስቸኳይ ብድር (12.0% ወለድ)')),
                  ],
                  onChanged: (v) {
                    if (v != null) setState(() => _loanType = v);
                  },
                ),
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('የሚፈለገው የብድር መጠን', style: TextStyle(color: kTextMuted, fontSize: 12)),
                    Text(
                      formatBirr(_amount),
                      style: const TextStyle(color: kGold, fontSize: 16, fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
                Slider(
                  value: _amount,
                  min: 5000,
                  max: maxAllowed > 10000 ? maxAllowed : 50000,
                  divisions: 45,
                  activeColor: kGold,
                  inactiveColor: kBorderColor,
                  onChanged: (v) => setState(() => _amount = (v / 1000).round() * 1000.0),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('የመክፈያ ጊዜ (በወራት)', style: TextStyle(color: kTextMuted, fontSize: 12)),
                    Text(
                      '$_months ወራት',
                      style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
                Slider(
                  value: _months.toDouble(),
                  min: 3,
                  max: 36,
                  divisions: 11,
                  activeColor: kBlueAccent,
                  inactiveColor: kBorderColor,
                  onChanged: (v) => setState(() => _months = v.round()),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: kBgDark,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: kGold.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('ወርሃዊ ተመላሽ ክፍያ፦', style: TextStyle(color: kTextMuted, fontSize: 13)),
                      Text(
                        formatBirr(_monthlyPayment),
                        style: const TextStyle(color: kGreen, fontSize: 16, fontWeight: FontWeight.w800),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _purposeCtrl,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    labelText: 'የብድሩ ዓላማ (ለምሳሌ፦ ለንግድ ማስፋፊያ)',
                    labelStyle: const TextStyle(color: kTextMuted, fontSize: 13),
                    filled: true,
                    fillColor: kBgDark,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton.icon(
                    onPressed: () => _submitLoanRequest(member),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: kGold,
                      foregroundColor: kBgDark,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    icon: const Icon(Icons.send_rounded),
                    label: const Text('የብድር ጥያቄ ላክ', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'የእኔ የብድር ጥያቄዎች ሁኔታ',
            style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          if (myLoans.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: kCardBg,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: kBorderColor),
              ),
              child: const Text(
                'እስካሁን ያቀረቡት የብድር ጥያቄ የለም።',
                textAlign: TextAlign.center,
                style: TextStyle(color: kTextMuted),
              ),
            )
          else
            ...myLoans.map((loan) {
              Color statusColor = kGold;
              String statusLabel = 'በመጠባበቅ ላይ (Pending)';
              if (loan.status == 'Approved') {
                statusColor = kGreen;
                statusLabel = 'ጸድቋል (Approved)';
              } else if (loan.status == 'Rejected') {
                statusColor = kRed;
                statusLabel = 'ውድቅ ተደርጓል (Rejected)';
              }
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: kCardBg,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: statusColor.withValues(alpha: 0.4)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(loan.loanType, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: statusColor.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(statusLabel, style: TextStyle(color: statusColor, fontSize: 11, fontWeight: FontWeight.w700)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text('መጠን፦ ${formatBirr(loan.amount)} • ለ${loan.months} ወራት', style: const TextStyle(color: kGold, fontSize: 13)),
                    const SizedBox(height: 4),
                    Text('ዓላማ፦ ${loan.purpose}', style: const TextStyle(color: kTextMuted, fontSize: 12)),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }
}
