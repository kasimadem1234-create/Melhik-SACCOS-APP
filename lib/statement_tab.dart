import 'package:flutter/material.dart';
import 'store.dart';
import 'widgets.dart';

class StatementTab extends StatelessWidget {
  const StatementTab({super.key});

  @override
  Widget build(BuildContext context) {
    final store = AppStore.instance;
    final member = store.currentMember;

    if (member == null) {
      return Center(
        child: Text(store.tr('መረጃ አልተገኘም', 'No member data found')),
      );
    }

    final savingsInterest = member.savings * 0.05;
    final loanCapacity = member.savings * 3;
    final dividendAmount = member.dividend > 0 ? member.dividend : (member.shares * 0.12);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Column(
        children: [
          const MemberPersistentHeader(),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Top Member Summary Green Card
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
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      MemberAvatarWidget(member: member, radius: 28),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              member.fullName,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${member.memberId} | ${member.gender} | ${member.age} ${store.tr("ዓመት", "yrs")}',
                              style: const TextStyle(
                                color: Color(0xFFD4AF37),
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const MelhikLogoWidget(size: 40),
                    ],
                  ),
                ),

                const SizedBox(height: 18),

                // Section Title
                Row(
                  children: [
                    const Icon(Icons.account_balance_wallet, color: Color(0xFFD4AF37), size: 22),
                    const SizedBox(width: 8),
                    Text(
                      store.tr('የአባሉ 8 የሂሳብ ዝርዝር መግለጫ', 'Member 8-Point Account Statement'),
                      style: const TextStyle(
                        color: Color(0xFFD4AF37),
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                // 8 Financial Breakdown Rows
                Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFF161B22),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.white12),
                  ),
                  child: Column(
                    children: [
                      _statementRow(
                        index: '1',
                        title: store.tr('አጠቃላይ ቁጠባ (Savings)', 'Total Savings'),
                        value: store.formatAmount(member.savings),
                        icon: Icons.savings_outlined,
                        color: const Color(0xFF00C875),
                      ),
                      const Divider(color: Colors.white10, height: 1),
                      _statementRow(
                        index: '2',
                        title: store.tr('የ5% የቁጠባ ወለድ (Interest)', '5% Savings Interest'),
                        value: store.formatAmount(savingsInterest),
                        icon: Icons.trending_up,
                        color: const Color(0xFF4ADE80),
                      ),
                      const Divider(color: Colors.white10, height: 1),
                      _statementRow(
                        index: '3',
                        title: store.tr('አጠቃላይ ሼር / ዕጣ (Shares)', 'Total Shares'),
                        value: store.formatAmount(member.shares),
                        icon: Icons.pie_chart_outline,
                        color: const Color(0xFFD4AF37),
                      ),
                      const Divider(color: Colors.white10, height: 1),
                      _statementRow(
                        index: '4',
                        title: store.tr('የብድር አቅም (Capacity 3x)', 'Loan Capacity (3x)'),
                        value: store.formatAmount(loanCapacity),
                        icon: Icons.bolt,
                        color: const Color(0xFF38BDF8),
                      ),
                      const Divider(color: Colors.white10, height: 1),
                      _statementRow(
                        index: '5',
                        title: store.tr('የተወሰደ ብድር (Loan Taken)', 'Total Loan Taken'),
                        value: store.formatAmount(member.loanTaken),
                        icon: Icons.request_quote_outlined,
                        color: Colors.orangeAccent,
                      ),
                      const Divider(color: Colors.white10, height: 1),
                      _statementRow(
                        index: '6',
                        title: store.tr('የተከፈለ ብድር (Loan Paid)', 'Total Loan Paid'),
                        value: store.formatAmount(member.loanPaid),
                        icon: Icons.check_circle_outline,
                        color: const Color(0xFF00C875),
                      ),
                      const Divider(color: Colors.white10, height: 1),
                      _statementRow(
                        index: '7',
                        title: store.tr('ቀሪ ብድር (Remaining 12%)', 'Remaining Loan (12% Bal)'),
                        value: store.formatAmount(member.loanRemaining),
                        icon: Icons.pending_actions,
                        color: Colors.redAccent,
                      ),
                      const Divider(color: Colors.white10, height: 1),
                      _statementRow(
                        index: '8',
                        title: store.tr('የትርፍ ድርሻና ክፍፍል (Dividend)', 'Annual Dividend Share'),
                        value: store.formatAmount(dividendAmount),
                        icon: Icons.workspace_premium,
                        color: const Color(0xFFD4AF37),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 22),

                // Transaction History
                Row(
                  children: [
                    const Icon(Icons.receipt_long, color: Color(0xFFD4AF37), size: 20),
                    const SizedBox(width: 8),
                    Text(
                      store.tr('የግብይት መዝገብ (Transactions)', 'Transaction History'),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 10),

                ...store.memberTransactions(member.memberId).map((tx) {
                  return Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFF161B22),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: Colors.white12),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: const Color(0xFF00794C).withOpacity(0.2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.swap_vert, color: Color(0xFF00C875), size: 22),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                tx.title,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                '${tx.date} • ${tx.reference}',
                                style: const TextStyle(color: Colors.white54, fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              store.formatAmount(tx.amount),
                              style: const TextStyle(
                                color: Color(0xFFD4AF37),
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: tx.status == 'Approved'
                                    ? const Color(0xFF00794C).withOpacity(0.3)
                                    : Colors.orange.withOpacity(0.25),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                tx.status,
                                style: TextStyle(
                                  color: tx.status == 'Approved'
                                      ? const Color(0xFF4ADE80)
                                      : Colors.orangeAccent,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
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
          ),
        ],
      ),
    );
  }

  Widget _statementRow({
    required String index,
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      child: Row(
        children: [
          Container(
            width: 28,
            height: 28,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: color.withOpacity(0.18),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 17),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13.5,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 14.5,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
