import 'package:flutter/material.dart';
import 'store.dart';

class AdminView extends StatefulWidget {
  const AdminView({super.key});

  @override
  State<AdminView> createState() => _AdminViewState();
}

class _AdminViewState extends State<AdminView> {
  final _reasonController = TextEditingController();
  final _amountController = TextEditingController();
  final _authorizedByController = TextEditingController();

  @override
  void dispose() {
    _reasonController.dispose();
    _amountController.dispose();
    _authorizedByController.dispose();
    super.dispose();
  }

  void _saveExpense() {
    final reason = _reasonController.text.trim();
    final amount = double.tryParse(_amountController.text.trim()) ?? 0;
    final authBy = _authorizedByController.text.trim();

    if (reason.isNotEmpty && amount > 0 && authBy.isNotEmpty) {
      AppStore.instance.addExpense(reason, amount, authBy);
      _reasonController.clear();
      _amountController.clear();
      _authorizedByController.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppStore.instance.tr('ወጪው በተሳካ ሁኔታ ተመዝግቧል!', 'Expense recorded successfully!')),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = AppStore.instance;

    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(
            title: Text(store.tr('የአድሚን መቆጣጠሪያ ገጽ', 'Admin Dashboard')),
          ),
          body: ListView(
            padding: const EdgeInsets.all(12),
            children: [
              // 1. Excel Sheet መጫኛ እና መመሪያዎቹ ከታች በሚያምር ሁኔታ
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        store.tr('1. የአባላት መረጃ መጫኛ (Excel Upload)', '1. Upload Members Excel Sheet'),
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 12)),
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(store.tr('Excel ፋይል መምረጫ ተከፍቷል...', 'Opening file picker...')),
                              ),
                            );
                          },
                          icon: const Icon(Icons.upload_file),
                          label: Text(store.tr('Excel ፋይል ይጫኑ (.xlsx)', 'Upload Excel File (.xlsx)')),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.teal.shade50,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.teal.shade200),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              store.tr('📌 የExcel አጫጫን መመሪያዎች፦', '📌 Excel Upload Guidelines:'),
                              style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.teal),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              store.tr(
                                '• ፋይሉ የግድ በ .xlsx ወይም .xls ፎርማት መሆን አለበት።\n'
                                '• የመጀመሪያው ረድፍ (Header)፦ ID, Full Name, Savings, Shares, Loan መሆን አለበት።\n'
                                '• ባዶ ረድፎች እንዳይኖሩ ያረጋግጡ።',
                                '• File must be in .xlsx or .xls format.\n'
                                '• First row headers must be: ID, Full Name, Savings, Shares, Loan.\n'
                                '• Ensure there are no empty rows.',
                              ),
                              style: const TextStyle(fontSize: 12, height: 1.5),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // 2. የማኅበሩ ወጪ መመዝገቢያ እና ከታች List
              Card(
                child: ExpansionTile(
                  leading: const Icon(Icons.money_off, color: Colors.red),
                  title: Text(
                    store.tr('2. የማኅበሩ ወጪ መመዝገቢያ', '2. SACCO Expense Tracker'),
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          TextField(
                            controller: _reasonController,
                            decoration: InputDecoration(
                              labelText: store.tr('የወጪው ምክንያት', 'Expense Reason'),
                              border: const OutlineInputBorder(),
                            ),
                          ),
                          const SizedBox(height: 10),
                          TextField(
                            controller: _amountController,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              labelText: store.tr('የገንዘብ መጠን (ብር)', 'Amount (ETB)'),
                              border: const OutlineInputBorder(),
                            ),
                          ),
                          const SizedBox(height: 10),
                          TextField(
                            controller: _authorizedByController,
                            decoration: InputDecoration(
                              labelText: store.tr('ወጪውን ያወጣው አካል/ኃላፊ', 'Authorized By'),
                              border: const OutlineInputBorder(),
                            ),
                          ),
                          const SizedBox(height: 10),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: _saveExpense,
                              child: Text(store.tr('ወጪውን መዝግብ', 'Record Expense')),
                            ),
                          ),
                          const Divider(height: 24),
                          Text(
                            store.tr('የወጡ ወጪዎች ዝርዝር (Recorded Expenses)', 'Recorded Expenses List'),
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 8),
                          ListView.separated(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: store.expenses.length,
                            separatorBuilder: (_, __) => const Divider(),
                            itemBuilder: (context, index) {
                              final exp = store.expenses[index];
                              return ListTile(
                                contentPadding: EdgeInsets.zero,
                                leading: const CircleAvatar(
                                  backgroundColor: Colors.redAccent,
                                  child: Icon(Icons.receipt, color: Colors.white, size: 18),
                                ),
                                title: Text('${exp.reason} — ${exp.amount.toStringAsFixed(2)} ብር'),
                                subtitle: Text(
                                  '${store.tr("ያወጣው አካል", "Authorized By")}: ${exp.authorizedBy} • ${exp.date}',
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // 3. የማኅበሩ አጠቃላይ ካፒታል ዝርዝር
              Card(
                child: ExpansionTile(
                  leading: const Icon(Icons.account_balance_wallet, color: Colors.teal),
                  title: Text(
                    store.tr('3. የማኅበሩ አጠቃላይ ካፒታል ዝርዝር', '3. SACCO Total Capital Breakdown'),
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        children: [
                          _capitalRow(store.tr('የመመዝገቢያ ክፍያ', 'Registration Fee'), store.registrationFee),
                          _capitalRow(store.tr('የተሰጡ ብድሮች', 'Disbursed Loans'), store.disbursedLoans),
                          _capitalRow(store.tr('የተመለሱ ብድሮች', 'Repaid Loans'), store.repaidLoans),
                          _capitalRow(store.tr('የተሰበሰበ ወለድ', 'Collected Interest'), store.collectedInterest),
                          _capitalRow(store.tr('ሌሎች ገቢዎች', 'Other Income'), store.otherIncome),
                          _capitalRow(store.tr('የትርፍ ክፍፍል', 'Profit Dividend'), store.profitDividend),
                          const Divider(),
                          _capitalRow(
                            store.tr('አጠቃላይ ካፒታል', 'Total Capital'),
                            store.totalCapital,
                            isTotal: true,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _capitalRow(String label, double amount, {bool isTotal = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
              fontSize: isTotal ? 13 : 12,
            ),
          ),
          Text(
            '${amount.toStringAsFixed(2)} ብር',
            style: TextStyle(
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
              color: isTotal ? Colors.teal.shade800 : Colors.black87,
              fontSize: isTotal ? 13 : 12,
            ),
          ),
        ],
      ),
    );
  }
}
