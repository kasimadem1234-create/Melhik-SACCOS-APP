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

class _AdminTabState extends State<AdminTab> {
  final _expReasonCtrl = TextEditingController();
  final _expAmountCtrl = TextEditingController();
  final _noticeCtrl = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _expReasonCtrl.dispose();
    _expAmountCtrl.dispose();
    _noticeCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickAndImportExcel() async {
    final store = AppStore.instance;
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['xlsx', 'xlsm', 'xls', 'csv'],
      );
      if (result != null && result.files.single.path != null) {
        final file = File(result.files.single.path!);
        final bytes = await file.readAsBytes();
        final summary = store.importExcelAndSync(bytes, result.files.single.name);
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: const Color(0xFF00794C),
            content: Text(summary),
            duration: const Duration(seconds: 4),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red.shade700,
          content: Text(store.tr('ፋይሉን ማንበብ አልተቻለም: $e', 'Failed to read file: $e')),
        ),
      );
    }
  }

  Future<void> _pickAndUploadPdf(String docKey, String defaultTitle) async {
    final store = AppStore.instance;
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
      );
      if (result != null && result.files.single.path != null) {
        final fileName = result.files.single.name;
        final filePath = result.files.single.path!;
        store.uploadPolicyPdf(docKey, fileName, filePath);
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: const Color(0xFF00794C),
            content: Text(
              store.tr(
                '$defaultTitle ($fileName) ተጭኗል፤ ስለ ማኅበሩ ገጽ ላይ ዘምኗል!',
                '$defaultTitle ($fileName) uploaded & synced to About Us!',
              ),
            ),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red.shade700,
          content: Text(store.tr('PDF መጫን አልተቻለም', 'Failed to upload PDF')),
        ),
      );
    }
  }

  void _exportCsvModal(String category, String title) {
    final store = AppStore.instance;
    final csvData = store.generateCsvReport(category);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF161B22),
        title: Row(
          children: [
            const Icon(Icons.table_chart, color: Color(0xFFD4AF37)),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(color: Colors.white, fontSize: 16),
              ),
            ),
          ],
        ),
        content: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
            child: SelectableText(
              csvData,
              style: const TextStyle(
                color: Colors.white70,
                fontFamily: 'monospace',
                fontSize: 12,
              ),
            ),
          ),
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

  void _showEditMemberDialog(MemberModel member) {
    final store = AppStore.instance;
    final nameCtrl = TextEditingController(text: member.fullName);
    final phoneCtrl = TextEditingController(text: member.phone);
    final addressCtrl = TextEditingController(text: member.address);
    final ageCtrl = TextEditingController(text: member.age.toString());
    final jobCtrl = TextEditingController(text: member.jobSector);
    final savingsCtrl = TextEditingController(text: member.savings.toStringAsFixed(0));
    final sharesCtrl = TextEditingController(text: member.shares.toStringAsFixed(0));
    final dividendCtrl = TextEditingController(text: member.dividend.toStringAsFixed(0));
    final pinCtrl = TextEditingController(text: member.pin);
    final kinNameCtrl = TextEditingController(text: member.kinName);
    final kinRelCtrl = TextEditingController(text: member.kinRel);
    final kinPhoneCtrl = TextEditingController(text: member.kinPhone);
    String gender = member.gender;
    String status = member.status;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) => AlertDialog(
          backgroundColor: const Color(0xFF161B22),
          title: Text(
            store.tr('የአባል መረጃ ማስተካከያ (${member.memberId})', 'Edit Member (${member.memberId})'),
            style: const TextStyle(color: Color(0xFFD4AF37), fontSize: 16, fontWeight: FontWeight.bold),
          ),
          content: SizedBox(
            width: double.maxFinite,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _editField(nameCtrl, store.tr('ሙሉ ስም', 'Full Name')),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: (gender == 'ወንድ' || gender == 'ሴት') ? gender : 'ወንድ',
                          dropdownColor: const Color(0xFF0D1117),
                          style: const TextStyle(color: Colors.white),
                          decoration: InputDecoration(
                            labelText: store.tr('ጾታ', 'Gender'),
                            labelStyle: const TextStyle(color: Colors.white70),
                            border: const OutlineInputBorder(),
                          ),
                          items: const [
                            DropdownMenuItem(value: 'ወንድ', child: Text('ወንድ / Male')),
                            DropdownMenuItem(value: 'ሴት', child: Text('ሴት / Female')),
                          ],
                          onChanged: (val) => setModalState(() => gender = val ?? 'ወንድ'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _editField(ageCtrl, store.tr('ዕድሜ', 'Age'), isNumber: true),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  _editField(phoneCtrl, store.tr('ስልክ ቁጥር', 'Phone Number')),
                  const SizedBox(height: 10),
                  _editField(addressCtrl, store.tr('አድራሻ', 'Address')),
                  const SizedBox(height: 10),
                  _editField(jobCtrl, store.tr('የሥራ ዘርፍ', 'Job Sector')),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: _editField(savingsCtrl, store.tr('ቁጠባ (ብር)', 'Savings (ETB)'), isNumber: true),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _editField(sharesCtrl, store.tr('ሼር (ብር)', 'Shares (ETB)'), isNumber: true),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: _editField(dividendCtrl, store.tr('ትርፍ ድርሻ', 'Dividend'), isNumber: true),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _editField(pinCtrl, store.tr('4-አሃዝ PIN', '4-Digit PIN'), isNumber: true),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    value: (status == 'Active' || status == 'Pending' || status == 'Suspended')
                        ? status
                        : 'Active',
                    dropdownColor: const Color(0xFF0D1117),
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      labelText: store.tr('የአባልነት ሁኔታ', 'Member Status'),
                      labelStyle: const TextStyle(color: Colors.white70),
                      border: const OutlineInputBorder(),
                    ),
                    items: const [
                      DropdownMenuItem(value: 'Active', child: Text('Active (ንቁ)')),
                      DropdownMenuItem(value: 'Pending', child: Text('Pending (በመጠባበቅ ላይ)')),
                      DropdownMenuItem(value: 'Suspended', child: Text('Suspended (የታገደ)')),
                    ],
                    onChanged: (val) => setModalState(() => status = val ?? 'Active'),
                  ),
                  const Divider(color: Colors.white24, height: 24),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      store.tr('የሕጋዊ ወራሽ መረጃ', 'Beneficiary Info'),
                      style: const TextStyle(color: Color(0xFFD4AF37), fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(height: 8),
                  _editField(kinNameCtrl, store.tr('የወራሽ ሙሉ ስም', 'Beneficiary Name')),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(child: _editField(kinRelCtrl, store.tr('ዝምድና', 'Relationship'))),
                      const SizedBox(width: 8),
                      Expanded(child: _editField(kinPhoneCtrl, store.tr('የወራሽ ስልክ', 'Kin Phone'))),
                    ],
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(store.tr('ሰርዝ', 'Cancel'), style: const TextStyle(color: Colors.white70)),
            ),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF00794C)),
              onPressed: () {
                store.updateMemberByAdmin(
                  memberId: member.memberId,
                  fullName: nameCtrl.text.trim(),
                  gender: gender,
                  age: int.tryParse(ageCtrl.text.trim()) ?? member.age,
                  phone: phoneCtrl.text.trim(),
                  address: addressCtrl.text.trim(),
                  jobSector: jobCtrl.text.trim(),
                  savings: double.tryParse(savingsCtrl.text.trim()) ?? member.savings,
                  shares: double.tryParse(sharesCtrl.text.trim()) ?? member.shares,
                  dividend: double.tryParse(dividendCtrl.text.trim()) ?? member.dividend,
                  pin: pinCtrl.text.trim().length == 4 ? pinCtrl.text.trim() : member.pin,
                  status: status,
                  kinName: kinNameCtrl.text.trim(),
                  kinRel: kinRelCtrl.text.trim(),
                  kinPhone: kinPhoneCtrl.text.trim(),
                );
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    backgroundColor: const Color(0xFF00794C),
                    content: Text(
                      store.tr('የአባሉ መረጃ ተስተካክሎ ዘምኗል!', 'Member record updated & synced!'),
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.save, color: Colors.white, size: 18),
              label: Text(store.tr('አስቀምጥ', 'Save'), style: const TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _editField(TextEditingController ctrl, String label, {bool isNumber = false}) {
    return TextField(
      controller: ctrl,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      style: const TextStyle(color: Colors.white, fontSize: 13),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white70, fontSize: 12),
        isDense: true,
        border: const OutlineInputBorder(),
        enabledBorder: const OutlineInputBorder(borderSide: BorderSide(color: Colors.white24)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = AppStore.instance;
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final pendingMembers = store.members.where((m) => m.status == 'Pending').toList();
        final pendingReceipts = store.receipts.where((r) => r.status == 'Pending').toList();
        final pendingLoans = store.loans.where((l) => l.status == 'Pending' || l.status == 'GuarantorApproved').toList();

        final filteredMembers = store.members.where((m) {
          final q = _searchQuery.toLowerCase();
          return m.fullName.toLowerCase().contains(q) ||
              m.memberId.toLowerCase().contains(q) ||
              m.phone.contains(q);
        }).toList();

        return Column(
          children: [
            const MemberPersistentHeader(),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(14),
                children: [
                  // 1. Live Society Statement & Capital
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF005C39), Color(0xFF00794C)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFD4AF37).withOpacity(0.5)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              store.tr('የማኅበሩ አጠቃላይ Statement', 'Live Society Statement'),
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            const MelhikLogoWidget(size: 32),
                          ],
                        ),
                        const Divider(color: Colors.white24, height: 18),
                        _statRow(store.tr('ንቁ አባላት ብዛት', 'Active Members'), '${store.activeMembersCount}'),
                        _statRow(store.tr('ጠቅላላ የቁጠባ ገቢ', 'Total Savings'), '${store.totalSocietySavings.toStringAsFixed(0)} ETB'),
                        _statRow(store.tr('ጠቅላላ የሼር ካፒታል', 'Total Share Capital'), '${store.totalSocietyShares.toStringAsFixed(0)} ETB'),
                        _statRow(store.tr('የሥራ ማስኬጃ ገቢ (30 ብር)', 'Admin Fee Income'), '${store.totalServiceFeeIncome.toStringAsFixed(0)} ETB'),
                        _statRow(store.tr('የተሰራጨ ቀሪ ብድር', 'Disbursed Active Loans'), '${store.totalDisbursedLoans.toStringAsFixed(0)} ETB'),
                        _statRow(store.tr('ጠቅላላ ወጪ', 'Total Expenses'), '- ${store.totalSocietyExpenses.toStringAsFixed(0)} ETB', isNegative: true),
                        const Divider(color: Colors.white30, height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              store.tr('የተጣራ አጠቃላይ ካፒታል', 'Net Society Capital'),
                              style: const TextStyle(color: Color(0xFFD4AF37), fontWeight: FontWeight.bold, fontSize: 15),
                            ),
                            Text(
                              '${store.netSocietyCapital.toStringAsFixed(0)} ETB',
                              style: const TextStyle(color: Color(0xFFD4AF37), fontWeight: FontWeight.bold, fontSize: 17),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // 2. Excel (.xlsm / .xlsx) & PDF Upload Center (Auto-Sync)
                  _sectionCard(
                    title: store.tr('የExcel (.xlsm/.xlsx) እና PDF ፋይሎች መጫኛ', 'Excel (.xlsm/.xlsx) & PDF Sync Center'),
                    icon: Icons.cloud_upload,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          store.tr(
                            'የExcel (.xlsm ወይም .xlsx) ፋይል ሲጭኑ የአባላት ቁጠባ፣ ሼር፣ ብድር፣ ትርፍ እና የማኅበሩ አጠቃላይ ካፒታል በቀጥታ ይዘምናሉ።',
                            'Uploading an Excel (.xlsm/.xlsx) file automatically updates member balances, dividends, and society capital.',
                          ),
                          style: const TextStyle(color: Colors.white70, fontSize: 12),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFD4AF37),
                              foregroundColor: Colors.black,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                            onPressed: _pickAndImportExcel,
                            icon: const Icon(Icons.upload_file),
                            label: Text(
                              store.tr('Excel (.xlsm / .xlsx) ጫንና አዘምን', 'Import Excel (.xlsm / .xlsx) & Sync'),
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          store.tr('መተዳደሪያ ደንብና መመሪያዎች (PDF መጫኛ)', 'Bylaw & Policies (PDF Upload)'),
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 13),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            _pdfUploadChip('bylaw', store.tr('መተዳደሪያ ደንብ (PDF)', 'Bylaw PDF')),
                            _pdfUploadChip('policy1', store.tr('መመሪያ 1 (PDF)', 'Policy 1 PDF')),
                            _pdfUploadChip('policy2', store.tr('መመሪያ 2 (PDF)', 'Policy 2 PDF')),
                            _pdfUploadChip('policy3', store.tr('መመሪያ 3 (PDF)', 'Policy 3 PDF')),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // 3. Export Excel/CSV Reports (5 Buttons)
                  _sectionCard(
                    title: store.tr('የExcel / CSV ሪፖርቶች ማውጫ', 'Export Excel / CSV Reports'),
                    icon: Icons.download_for_offline,
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _exportBtn('members', store.tr('የአባላት ሪፖርት', 'Members Report')),
                        _exportBtn('savings', store.tr('የቁጠባ ሪፖርት', 'Savings Report')),
                        _exportBtn('shares', store.tr('የሼር ሪፖርት', 'Shares Report')),
                        _exportBtn('loans', store.tr('የብድር ሪፖርት', 'Loans Report')),
                        _exportBtn('dividend', store.tr('የትርፍ ክፍፍል ሪፖርት', 'Dividend Report')),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // 4. Member Management & Direct Info Editor
                  _sectionCard(
                    title: store.tr('የአባላት ዝርዝርና መረጃ ማስተካከያ (${store.members.length})', 'Member Directory & Editor (${store.members.length})'),
                    icon: Icons.manage_accounts,
                    child: Column(
                      children: [
                        TextField(
                          onChanged: (v) => setState(() => _searchQuery = v),
                          style: const TextStyle(color: Colors.white, fontSize: 13),
                          decoration: InputDecoration(
                            hintText: store.tr('በስም፣ በመለያ ቁጥር ወይም በስልክ ፈልግ...', 'Search by name, ID, or phone...'),
                            hintStyle: const TextStyle(color: Colors.white54, fontSize: 12),
                            prefixIcon: const Icon(Icons.search, color: Color(0xFFD4AF37)),
                            isDense: true,
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: const BorderSide(color: Colors.white24),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        ...filteredMembers.map((m) => Container(
                              margin: const EdgeInsets.only(bottom: 8),
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: const Color(0xFF0D1117),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: Colors.white12),
                              ),
                              child: Row(
                                children: [
                                  CircleAvatar(
                                    radius: 20,
                                    backgroundColor: const Color(0xFF00794C),
                                    backgroundImage: (m.passportPhoto.isNotEmpty && File(m.passportPhoto).existsSync())
                                        ? FileImage(File(m.passportPhoto))
                                        : null,
                                    child: (m.passportPhoto.isEmpty || !File(m.passportPhoto).existsSync())
                                        ? Text(m.fullName.isNotEmpty ? m.fullName[0] : 'M',
                                            style: const TextStyle(color: Colors.white))
                                        : null,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          m.fullName,
                                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                                        ),
                                        Text(
                                          '${m.memberId} • ${m.gender} • ${m.age} ${store.tr("ዓመት", "yrs")}',
                                          style: const TextStyle(color: Color(0xFFD4AF37), fontSize: 11),
                                        ),
                                        Text(
                                          '${store.tr("ቁጠባ", "Sav")}: ${m.savings.toStringAsFixed(0)} | ${store.tr("ሼር", "Shr")}: ${m.shares.toStringAsFixed(0)} | ${m.status}',
                                          style: const TextStyle(color: Colors.white70, fontSize: 11),
                                        ),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    tooltip: store.tr('መረጃ አስተካክል', 'Edit Member'),
                                    onPressed: () => _showEditMemberDialog(m),
                                    icon: const Icon(Icons.edit_note, color: Color(0xFFD4AF37), size: 26),
                                  ),
                                ],
                              ),
                            )),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // 5. Pending Approvals (New Members, Receipts, Loans)
                  if (pendingMembers.isNotEmpty)
                    _sectionCard(
                      title: store.tr('አዲስ አባላት ማጽደቂያ (${pendingMembers.length})', 'Pending New Members (${pendingMembers.length})'),
                      icon: Icons.person_add_alt_1,
                      child: Column(
                        children: pendingMembers.map((m) => ListTile(
                              contentPadding: EdgeInsets.zero,
                              title: Text(m.fullName, style: const TextStyle(color: Colors.white, fontSize: 13)),
                              subtitle: Text('${m.memberId} • ${m.phone}', style: const TextStyle(color: Colors.white70, fontSize: 11)),
                              trailing: ElevatedButton(
                                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF00794C)),
                                onPressed: () => store.approveMember(m.memberId),
                                child: Text(store.tr('አጽድቅ', 'Approve'), style: const TextStyle(color: Colors.white)),
                              ),
                            )).toList(),
                      ),
                    ),

                  if (pendingReceipts.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    _sectionCard(
                      title: store.tr('የመጡ ክፍያዎች/ደረሰኞች ማረጋገጫ (${pendingReceipts.length})', 'Pending Payment Receipts (${pendingReceipts.length})'),
                      icon: Icons.receipt_long,
                      child: Column(
                        children: pendingReceipts.map((r) => Container(
                              margin: const EdgeInsets.only(bottom: 8),
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: const Color(0xFF0D1117),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text('${r.memberName} (${r.memberId})',
                                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                                        Text('${r.type}: ${r.amount.toStringAsFixed(0)} ETB • Ref: ${r.receiptNumber}',
                                            style: const TextStyle(color: Color(0xFFD4AF37), fontSize: 11)),
                                      ],
                                    ),
                                  ),
                                  ElevatedButton(
                                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF00794C)),
                                    onPressed: () => store.approveReceipt(r.id),
                                    child: Text(store.tr('አጽድቅ', 'Approve'), style: const TextStyle(color: Colors.white, fontSize: 12)),
                                  ),
                                ],
                              ),
                            )).toList(),
                      ),
                    ),
                  ],

                  if (pendingLoans.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    _sectionCard(
                      title: store.tr('የብድር ጥያቄዎች ማጽደቂያ (${pendingLoans.length})', 'Pending Loan Requests (${pendingLoans.length})'),
                      icon: Icons.request_quote,
                      child: Column(
                        children: pendingLoans.map((l) => Container(
                              margin: const EdgeInsets.only(bottom: 8),
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: const Color(0xFF0D1117),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text('${l.memberName} (${l.memberId})',
                                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                                        Text(
                                          '${l.principal.toStringAsFixed(0)} ETB • ${l.months} ${store.tr("ወር", "mos")} • ${store.tr("ዋስ", "Guarantor")}: ${l.guarantorStatus}',
                                          style: const TextStyle(color: Color(0xFFD4AF37), fontSize: 11),
                                        ),
                                      ],
                                    ),
                                  ),
                                  ElevatedButton(
                                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF00794C)),
                                    onPressed: () => store.approveLoan(l.id),
                                    child: Text(store.tr('ብድር አጽድቅ', 'Approve'), style: const TextStyle(color: Colors.white, fontSize: 12)),
                                  ),
                                ],
                              ),
                            )).toList(),
                      ),
                    ),
                  ],

                  const SizedBox(height: 16),

                  // 6. Record Society Expense & Announcements
                  _sectionCard(
                    title: store.tr('የማኅበሩ ወጪ መመዝገቢያና ማስታወቂያ', 'Record Expense & Announcements'),
                    icon: Icons.account_balance_wallet,
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              flex: 2,
                              child: _editField(_expReasonCtrl, store.tr('የወጪ ምክንያት', 'Expense Reason')),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _editField(_expAmountCtrl, store.tr('መጠን (ብር)', 'Amount'), isNumber: true),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(backgroundColor: Colors.red.shade800),
                            onPressed: () {
                              final amt = double.tryParse(_expAmountCtrl.text.trim()) ?? 0;
                              if (_expReasonCtrl.text.trim().isNotEmpty && amt > 0) {
                                store.recordSocietyExpense(_expReasonCtrl.text.trim(), amt);
                                _expReasonCtrl.clear();
                                _expAmountCtrl.clear();
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    backgroundColor: const Color(0xFF00794C),
                                    content: Text(store.tr('ወጪው ተመዝግቦ ከካፒታል ተቀንሷል!', 'Expense recorded & deducted from capital!')),
                                  ),
                                );
                              }
                            },
                            child: Text(store.tr('ወጪ መዝግብ', 'Record Expense'), style: const TextStyle(color: Colors.white)),
                          ),
                        ),
                        const Divider(color: Colors.white24, height: 20),
                        _editField(_noticeCtrl, store.tr('የስብሰባ ወይም የትርፍ ክፍፍል ማስታወቂያ ጻፍ...', 'Post meeting or dividend notice...')),
                        const SizedBox(height: 8),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF00794C)),
                            onPressed: () {
                              if (_noticeCtrl.text.trim().isNotEmpty) {
                                store.postAnnouncement(_noticeCtrl.text.trim());
                                _noticeCtrl.clear();
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    backgroundColor: const Color(0xFF00794C),
                                    content: Text(store.tr('ማስታወቂያው ለሁሉም አባላት ተለቋል!', 'Announcement posted to all members!')),
                                  ),
                                );
                              }
                            },
                            child: Text(store.tr('ማስታወቂያ ልቀቅ', 'Post Announcement'), style: const TextStyle(color: Colors.white)),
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
        );
      },
    );
  }

  Widget _statRow(String label, String value, {bool isNegative = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.white70, fontSize: 13)),
          Text(
            value,
            style: TextStyle(
              color: isNegative ? Colors.redAccent.shade100 : Colors.white,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionCard({required String title, required IconData icon, required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF161B22),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: const Color(0xFFD4AF37), size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                ),
              ),
            ],
          ),
          const Divider(color: Colors.white12, height: 18),
          child,
        ],
      ),
    );
  }

  Widget _pdfUploadChip(String key, String label) {
    final store = AppStore.instance;
    final isUploaded = store.uploadedPdfs.containsKey(key);
    return ActionChip(
      avatar: Icon(
        isUploaded ? Icons.check_circle : Icons.picture_as_pdf,
        color: isUploaded ? Colors.greenAccent : const Color(0xFFD4AF37),
        size: 16,
      ),
      backgroundColor: const Color(0xFF0D1117),
      label: Text(label, style: const TextStyle(color: Colors.white, fontSize: 11)),
      onPressed: () => _pickAndUploadPdf(key, label),
    );
  }

  Widget _exportBtn(String category, String label) {
    return OutlinedButton.icon(
      style: OutlinedButton.styleFrom(
        foregroundColor: const Color(0xFFD4AF37),
        side: const BorderSide(color: Color(0xFFD4AF37)),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      ),
      onPressed: () => _exportCsvModal(category, label),
      icon: const Icon(Icons.file_download, size: 16),
      label: Text(label, style: const TextStyle(fontSize: 11)),
    );
  }
}
