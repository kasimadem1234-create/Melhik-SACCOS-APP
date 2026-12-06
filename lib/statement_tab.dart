import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'store.dart';
import 'widgets.dart';

class StatementTab extends StatefulWidget {
  final AppStore store;
  const StatementTab({super.key, required this.store});

  @override
  State<StatementTab> createState() => _StatementTabState();
}

class _StatementTabState extends State<StatementTab> {
  String _filterType = 'ሁሉም';
  String _searchQuery = '';
  final _fmt = NumberFormat('#,##0.00');

  @override
  Widget build(BuildContext context) {
    final user = widget.store.currentUser;
    if (user == null) {
      return const Center(
        child: Text('መጀመሪያ ይግቡ', style: TextStyle(color: Colors.white70)),
      );
    }

    final allTxns = widget.store.transactionsFor(user.memberId);
    final filtered = allTxns.where((t) {
      final matchesType = _filterType == 'ሁሉም' || t.category == _filterType;
      final matchesQuery = _searchQuery.isEmpty ||
          t.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          t.reference.toLowerCase().contains(_searchQuery.toLowerCase());
      return matchesType && matchesQuery;
    }).toList();

    return Scaffold(
      backgroundColor: AppTheme.bgNavy,
      body: SafeArea(
        child: Column(
          children: [
            PersistentMemberHeader(store: widget.store),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  _buildSummaryHeader(user),
                  const SizedBox(height: 16),
                  _buildFilterRow(),
                  const SizedBox(height: 12),
                  _buildSearchBar(),
                  const SizedBox(height: 16),
                  if (filtered.isEmpty)
                    _buildEmptyState()
                  else
                    ...filtered.map((txn) => _buildTxnCard(txn)),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryHeader(MemberAccount user) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF102A4C), Color(0xFF0A1B33)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.gold.withOpacity(0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'የሂሳብ መግለጫ (Statement)',
                style: TextStyle(
                  color: AppTheme.gold,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.emerald.withOpacity(0.18),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'የተረጋገጠ ሌጀር',
                  style: TextStyle(color: AppTheme.emerald, fontSize: 11),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _miniStat('መደበኛ ቁጠባ', '${_fmt.format(user.regularSavings)} ብር'),
              ),
              Expanded(
                child: _miniStat('የአክሲዮን ድርሻ', '${_fmt.format(user.shareCapital)} ብር'),
              ),
            ],
          ),
          const Divider(color: Colors.white12, height: 22),
          Row(
            children: [
              Expanded(
                child: _miniStat('ልዩ / ፈቃደኛ ቁጠባ', '${_fmt.format(user.voluntarySavings)} ብር'),
              ),
              Expanded(
                child: _miniStat(
                  'ጠቅላላ የተጣራ ቀሪ',
                  '${_fmt.format(user.totalSavingsAndShares)} ብር',
                  highlight: true,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _miniStat(String label, String value, {bool highlight = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.white60, fontSize: 11)),
        const SizedBox(height: 3),
        Text(
          value,
          style: TextStyle(
            color: highlight ? AppTheme.gold : Colors.white,
            fontSize: highlight ? 14 : 13,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildFilterRow() {
    final categories = ['ሁሉም', 'ቁጠባ', 'አክሲዮን', 'ብድር', 'ክፍያ'];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: categories.map((cat) {
          final selected = _filterType == cat;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(cat),
              selected: selected,
              selectedColor: AppTheme.gold,
              backgroundColor: AppTheme.cardNavy,
              labelStyle: TextStyle(
                color: selected ? Colors.black : Colors.white70,
                fontWeight: selected ? FontWeight.bold : FontWeight.normal,
              ),
              onSelected: (_) => setState(() => _filterType = cat),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildSearchBar() {
    return TextField(
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        hintText: 'በደረሰኝ ቁጥር ወይም በዝርዝር ይፈልጉ...',
        hintStyle: const TextStyle(color: Colors.white38, fontSize: 13),
        prefixIcon: const Icon(Icons.search, color: AppTheme.gold),
        filled: true,
        fillColor: AppTheme.cardNavy,
        contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.12)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.12)),
        ),
      ),
      onChanged: (v) => setState(() => _searchQuery = v.trim()),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: AppTheme.cardNavy,
        borderRadius: BorderRadius.circular(14),
      ),
      child: const Column(
        children: [
          Icon(Icons.receipt_long, color: Colors.white38, size: 42),
          SizedBox(height: 10),
          Text(
            'ምንም የተመዘገበ የሂሳብ እንቅስቃሴ አልተገኘም',
            style: TextStyle(color: Colors.white70, fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget _buildTxnCard(LedgerTransaction txn) {
    final isCredit = txn.isCredit;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.cardNavy,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: (isCredit ? AppTheme.emerald : Colors.orangeAccent)
                  .withOpacity(0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              isCredit ? Icons.arrow_downward : Icons.arrow_upward,
              color: isCredit ? AppTheme.emerald : Colors.orangeAccent,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  txn.title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  '${txn.dateLabel} • Ref: ${txn.reference}',
                  style: const TextStyle(color: Colors.white54, fontSize: 11),
                ),
                const SizedBox(height: 3),
                Text(
                  'መደብ፦ ${txn.category} • ሁኔታ፦ ${txn.status}',
                  style: const TextStyle(color: AppTheme.gold, fontSize: 11),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${isCredit ? '+' : '-'}${_fmt.format(txn.amount)}',
                style: TextStyle(
                  color: isCredit ? AppTheme.emerald : Colors.orangeAccent,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
              const Text(
                'ብር',
                style: TextStyle(color: Colors.white54, fontSize: 11),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
