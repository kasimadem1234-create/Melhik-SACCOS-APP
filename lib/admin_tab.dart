import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'store.dart';
import 'widgets.dart';

class AdminTab extends StatefulWidget {
  const AdminTab({super.key});

  @override
  State<AdminTab> createState() => _AdminTabState();
}

class _AdminTabState extends State<AdminTab> with SingleTickerProviderStateMixin {
  final store = AppStore.instance;
  late TabController _tabController;
  String _searchQuery = '';
  bool _isSyncing = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _pickAndSyncFile() async {
    setState(() => _isSyncing = true);
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['xlsx', 'xlsm', 'xls', 'csv', 'pdf'],
      );
      if (result != null && result.files.single.path != null) {
        final file = File(result.files.single.path!);
        final summary = await store.importLedgerFile(file);
        if (!mounted) return;
        setState(() {});
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(summary),
            backgroundColor: Colors.green.shade700,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('ፋይሉን ማንበብ አልተቻለም: $e'),
          backgroundColor: Colors.red.shade700,
        ),
      );
    } finally {
      if (mounted) setState(() => _isSyncing = false);
    }
  }

  void _showEditMemberDialog(Member member) {
    final nameCtrl = TextEditingController(text: member.fullName);
    final phoneCtrl = TextEditingController(text: member.phone);
    final faydaCtrl = TextEditingController(text: member.faydaId);
    final regCtrl = TextEditingController(text: member.regularSavings.toStringAsFixed(2));
    final volCtrl = TextEditingController(text: member.voluntarySavings.toStringAsFixed(2));
    final shareCtrl = TextEditingController(text: member.shares.toStringAsFixed(2));
    final heirCtrl = TextEditingController(text: member.heirName);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF132238),
        title: Text(
          'የአባል መረጃ ማስተካከያ (${member.memberId})',
          style: const TextStyle(color: Colors.amber, fontSize: 16),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _dialogField('ሙሉ ስም', nameCtrl),
              _dialogField('ስልክ ቁጥር', phoneCtrl),
              _dialogField('ፋይዳ መታወቂያ', faydaCtrl),
              _dialogField('መደበኛ ቁጠባ (ብር)', regCtrl, isNumber: true),
              _dialogField('ፈቃደኛ ቁጠባ (ብር)', volCtrl, isNumber: true),
              _dialogField('አክሲዮን (ብር)', shareCtrl, isNumber: true),
              _dialogField('ወራሽ ስም', heirCtrl),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('ሰርዝ', style: TextStyle(color: Colors.white60)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.amber, foregroundColor: Colors.black),
            onPressed: () {
              store.updateMemberDetails(
                memberId: member.memberId,
                fullName: nameCtrl.text.trim(),
                phone: phoneCtrl.text.trim(),
                faydaId: faydaCtrl.text.trim(),
                regularSavings: double.tryParse(regCtrl.text) ?? member.regularSavings,
                voluntarySavings: double.tryParse(volCtrl.text) ?? member.voluntarySavings,
                shares: double.tryParse(shareCtrl.text) ?? member.shares,
                heirName: heirCtrl.text.trim(),
              );
              setState(() {});
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('የአባሉ መረጃ በትክክል ተስተካክሏል')),
              );
            },
            child: const Text('አስቀምጥ'),
          ),
        ],
      ),
    );
  }

  Widget _dialogField(String label, TextEditingController ctrl, {bool isNumber = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextField(
        controller: ctrl,
        keyboardType: isNumber ? TextInputType.number : TextInputType.text,
        style: const TextStyle(color: Colors.white, fontSize: 14),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: Colors.white60, fontSize: 13),
          filled: true,
          fillColor: const Color(0xFF0A192F),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pendingPayments = store.paymentSubmissions.where((p) => p.status == 'በመጠባበቅ ላይ').toList();
    final pendingLoans = store.loanRequests.where((l) => l.status == 'በመጠባበቅ ላይ').toList();
    final filteredMembers = store.members.where((m) {
      final q = _searchQuery.toLowerCase();
      return m.fullName.toLowerCase().contains(q) ||
          m.memberId.toLowerCase().contains(q) ||
          m.phone.contains(q);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF102542),
        title: const Text(
          'የአስተዳዳሪ መቆጣጠሪያ (Admin)',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Colors.amber),
        ),
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          indicatorColor: Colors.amber,
          labelColor: Colors.amber,
          unselectedLabelColor: Colors.white60,
          tabs: [
            Tab(text: 'ክፍያዎች (${pendingPayments.length})'),
            Tab(text: 'ብድሮች (${pendingLoans.length})'),
            Tab(text: 'አባላት (${store.members.length})'),
            const Tab(text: 'Excel / PDF Sync'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // 1. Pending Payments Tab
          pendingPayments.isEmpty
              ? const Center(child: Text('በመጠባበቅ ላይ ያለ የክፍያ ደረሰኝ የለም', style: TextStyle(color: Colors.white60)))
              : ListView.builder(
                  padding: const EdgeInsets.all(14),
                  itemCount: pendingPayments.length,
                  itemBuilder: (context, idx) {
                    final item = pendingPayments[idx];
                    return Card(
                      color: const Color(0xFF132238),
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${item.memberName} (${item.memberId})',
                              style: const TextStyle(color: Colors.amber, fontWeight: FontWeight.bold, fontSize: 15),
                            ),
                            const SizedBox(height: 6),
                            Text('መደብ: ${item.category} • መጠን: ${item.amount.toStringAsFixed(2)} ብር',
                                style: const TextStyle(color: Colors.white)),
                            Text('ባንክ: ${item.bankName} • ሪፈረንስ: ${item.referenceNo}',
                                style: const TextStyle(color: Colors.white70, fontSize: 13)),
                            Text('ቀን: ${item.date}', style: const TextStyle(color: Colors.white54, fontSize: 12)),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: ElevatedButton.icon(
                                    style: ElevatedButton.styleFrom(backgroundColor: Colors.green.shade700),
                                    onPressed: () {
                                      store.approvePayment(item.id);
                                      setState(() {});
                                    },
                                    icon: const Icon(Icons.check, size: 18, color: Colors.white),
                                    label: const Text('አጽድቅ (Approve)', style: TextStyle(color: Colors.white)),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: OutlinedButton.icon(
                                    style: OutlinedButton.styleFrom(foregroundColor: Colors.redAccent),
                                    onPressed: () {
                                      store.rejectPayment(item.id);
                                      setState(() {});
                                    },
                                    icon: const Icon(Icons.close, size: 18),
                                    label: const Text('ውድቅ አድርግ'),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),

          // 2. Pending Loans Tab
          pendingLoans.isEmpty
              ? const Center(child: Text('በመጠባበቅ ላይ ያለ የብድር ጥያቄ የለም', style: TextStyle(color: Colors.white60)))
              : ListView.builder(
                  padding: const EdgeInsets.all(14),
                  itemCount: pendingLoans.length,
                  itemBuilder: (context, idx) {
                    final loan = pendingLoans[idx];
                    return Card(
                      color: const Color(0xFF132238),
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${loan.memberName} (${loan.memberId})',
                              style: const TextStyle(color: Colors.amber, fontWeight: FontWeight.bold, fontSize: 15),
                            ),
                            const SizedBox(height: 6),
                            Text('የተጠየቀ ብድር: ${loan.amount.toStringAsFixed(2)} ብር (${loan.months} ወራት)',
                                style: const TextStyle(color: Colors.white)),
                            Text('ምክንያት: ${loan.purpose}',
                                style: const TextStyle(color: Colors.white70, fontSize: 13)),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: ElevatedButton.icon(
                                    style: ElevatedButton.styleFrom(backgroundColor: Colors.green.shade700),
                                    onPressed: () {
                                      store.approveLoan(loan.id);
                                      setState(() {});
                                    },
                                    icon: const Icon(Icons.check, size: 18, color: Colors.white),
                                    label: const Text('ብድሩን ፍቀድ', style: TextStyle(color: Colors.white)),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: OutlinedButton.icon(
                                    style: OutlinedButton.styleFrom(foregroundColor: Colors.redAccent),
                                    onPressed: () {
                                      store.rejectLoan(loan.id);
                                      setState(() {});
                                    },
                                    icon: const Icon(Icons.close, size: 18),
                                    label: const Text('ውድቅ አድርግ'),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),

          // 3. Members Management Tab
          Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(12),
                child: TextField(
                  onChanged: (v) => setState(() => _searchQuery = v),
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    hintText: 'በስም፣ በመለያ ቁጥር ወይም በስልክ ይፈልጉ...',
                    hintStyle: const TextStyle(color: Colors.white54),
                    prefixIcon: const Icon(Icons.search, color: Colors.amber),
                    filled: true,
                    fillColor: const Color(0xFF132238),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                  ),
                ),
              ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  itemCount: filteredMembers.length,
                  itemBuilder: (context, idx) {
                    final m = filteredMembers[idx];
                    return Card(
                      color: const Color(0xFF132238),
                      margin: const EdgeInsets.only(bottom: 10),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      child: ListTile(
                        title: Text(
                          '${m.fullName} (${m.memberId})',
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                        ),
                        subtitle: Text(
                          'ስልክ: ${m.phone} • ጠቅላላ: ${m.totalBalance.toStringAsFixed(0)} ብር',
                          style: const TextStyle(color: Colors.white60, fontSize: 12.5),
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.edit, color: Colors.amber),
                          tooltip: 'መረጃ አስተካክል',
                          onPressed: () => _showEditMemberDialog(m),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),

          // 4. Excel / PDF Auto-Sync Tab
          Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: const Color(0xFF132238),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.amber.withValues(alpha: 0.3)),
                  ),
                  child: Column(
                    children: [
                      const Icon(Icons.sync_alt, size: 48, color: Colors.amber),
                      const SizedBox(height: 12),
                      const Text(
                        'Excel (.xlsx / .xlsm) እና PDF ቀጥታ ማመሳሰያ',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'የማህበሩን የሂሳብ መዝገብ ፋይል ሲመርጡ ስርዓቱ የአባላትን ቁጠባ፣ አክሲዮን እና የደረሰኝ ቁጥር በራስ-ሰር ያዘምናል።',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 13, color: Colors.white70),
                      ),
                      const SizedBox(height: 18),
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.amber,
                            foregroundColor: Colors.black,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          onPressed: _isSyncing ? null : _pickAndSyncFile,
                          icon: _isSyncing
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black),
                                )
                              : const Icon(Icons.upload_file),
                          label: Text(
                            _isSyncing ? 'በመጫን ላይ...' : 'Excel ወይም PDF ፋይል ምረጥ',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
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
  }
}
