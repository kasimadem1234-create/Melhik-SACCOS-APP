import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:excel/excel.dart';

class TransactionModel {
  final String id;
  final String memberId;
  final String memberName;
  final String type;
  final double amount;
  final String date;
  final String receiptNumber;
  final String photoPath;
  String status;

  TransactionModel({
    required this.id,
    required this.memberId,
    required this.memberName,
    required this.type,
    required this.amount,
    required this.date,
    this.receiptNumber = '',
    this.photoPath = '',
    this.status = 'Approved',
  });
}

typedef PaymentReceipt = TransactionModel;

class LoanRequest {
  final String id;
  final String memberId;
  final String memberName;
  final double principal;
  final int months;
  final double monthlyPayment;
  final double totalInterest;
  final double totalRepayable;
  final String collateralType;
  final String guarantorId;
  final String guarantorName;
  String guarantorStatus;
  String adminStatus;
  final String date;

  LoanRequest({
    required this.id,
    required this.memberId,
    required this.memberName,
    required this.principal,
    required this.months,
    required this.monthlyPayment,
    required this.totalInterest,
    required this.totalRepayable,
    required this.collateralType,
    this.guarantorId = '',
    this.guarantorName = '',
    this.guarantorStatus = 'Not Required',
    this.adminStatus = 'Pending',
    required this.date,
  });

  double get amount => principal;
  String get status => adminStatus;
  set status(String v) => adminStatus = v;
}

typedef LoanRequestModel = LoanRequest;

class MemberModel {
  String memberId;
  String fullName;
  String dob;
  int age;
  String gender;
  String nationality;
  String faydaId;
  String phone;
  String address;
  String jobSector;
  String passportPhoto;
  String faydaFrontPhoto;
  String faydaBackPhoto;
  bool faydaVerified;
  String pin;
  String status;
  bool isAdmin;

  String kinName;
  String kinRel;
  String kinDob;
  int kinAge;
  String kinGender;
  String kinFaydaId;
  String kinPhone;
  String kinFaydaFrontPhoto;
  String kinFaydaBackPhoto;

  double savings;
  double shares;
  double monthlyPlan;
  double loanTaken;
  double loanPaid;
  double dividend;

  MemberModel({
    required this.memberId,
    required this.fullName,
    required this.dob,
    required this.age,
    required this.gender,
    this.nationality = 'ኢትዮጵያዊ (Ethiopian)',
    required this.faydaId,
    required this.phone,
    required this.address,
    this.jobSector = 'የግል ሥራ',
    this.passportPhoto = '',
    this.faydaFrontPhoto = '',
    this.faydaBackPhoto = '',
    this.faydaVerified = true,
    required this.pin,
    this.status = 'Active',
    this.isAdmin = false,
    required this.kinName,
    required this.kinRel,
    this.kinDob = '01/Jan/1995',
    this.kinAge = 30,
    this.kinGender = 'ሴት',
    required this.kinFaydaId,
    required this.kinPhone,
    this.kinFaydaFrontPhoto = '',
    this.kinFaydaBackPhoto = '',
    this.savings = 0,
    this.shares = 0,
    this.monthlyPlan = 500,
    this.loanTaken = 0,
    this.loanPaid = 0,
    this.dividend = 0,
  });

  double get loanRemaining => (loanTaken - loanPaid) > 0 ? (loanTaken - loanPaid) : 0;
  double get loanCapacity => savings * 3.0;
  double get savingsInterest => savings * 0.05;
}

class ExpenseRecord {
  final String id;
  final String reason;
  final double amount;
  final String date;

  ExpenseRecord({
    required this.id,
    required this.reason,
    required this.amount,
    required this.date,
  });
}

class AppStore extends ChangeNotifier {
  AppStore._internal() {
    _seedInitialData();
  }
  static final AppStore instance = AppStore._internal();

  bool isAmharic = true;
  bool hideBalances = false;
  MemberModel? currentMember;

  final List<MemberModel> members = [];
  final List<TransactionModel> transactions = [];
  final List<LoanRequest> loanRequests = [];
  final List<ExpenseRecord> expenses = [];
  final List<Map<String, String>> announcements = [];
  final Map<String, String> uploadedPdfs = {};

  MemberModel? get currentUser => currentMember;
  List<LoanRequest> get loans => loanRequests;
  List<TransactionModel> get receipts => transactions;
  Map<String, String> get uploadedPDFs => uploadedPdfs;

  void _seedInitialData() {
    final admin = MemberModel(
      memberId: 'MLK/SAV/00001',
      fullName: 'ካሲም አደም (Admin)',
      dob: '12/May/1988',
      age: 38,
      gender: 'ወንድ',
      faydaId: '1000200030004001',
      phone: '+251920714309',
      address: 'አዲስ አበባ፣ ቦሌ ክ/ከተማ',
      jobSector: 'የማኅበሩ ሥራ አስኪያጅ',
      pin: '1234',
      status: 'Active',
      isAdmin: true,
      kinName: 'ፋጡማ አደም',
      kinRel: 'እህት',
      kinFaydaId: '1000200030004002',
      kinPhone: '+251912720531',
      savings: 45000,
      shares: 15000,
      monthlyPlan: 2000,
      loanTaken: 0,
      loanPaid: 0,
      dividend: 3250,
    );

    final sampleMember = MemberModel(
      memberId: 'MLK/SAV/00002',
      fullName: 'አበበ ከበደ ሞላ',
      dob: '15/Mar/1992',
      age: 34,
      gender: 'ወንድ',
      faydaId: '2000300040005001',
      phone: '+251911223344',
      address: 'አዲስ አበባ፣ የካ ክ/ከተማ',
      jobSector: 'ነጋዴ',
      pin: '0000',
      status: 'Active',
      isAdmin: false,
      kinName: 'ትግስት ከበደ ሞላ',
      kinRel: 'እህት',
      kinFaydaId: '2000300040005002',
      kinPhone: '+251911556677',
      savings: 18000,
      shares: 5000,
      monthlyPlan: 1000,
      loanTaken: 10000,
      loanPaid: 4000,
      dividend: 1150,
    );

    members.addAll([admin, sampleMember]);
    currentMember = admin;

    transactions.addAll([
      TransactionModel(
        id: 'TX-1001',
        memberId: 'MLK/SAV/00001',
        memberName: 'ካሲም አደም (Admin)',
        type: 'Savings',
        amount: 15000,
        date: '2026-11-01',
        receiptNumber: 'CBE-99812',
        status: 'Approved',
      ),
      TransactionModel(
        id: 'TX-1002',
        memberId: 'MLK/SAV/00002',
        memberName: 'አበበ ከበደ ሞላ',
        type: 'Savings',
        amount: 6000,
        date: '2026-11-10',
        receiptNumber: 'CBE-88412',
        status: 'Approved',
      ),
    ]);

    announcements.add({
      'title': 'ዓመታዊ ጠቅላላ ጉባኤ እና የትርፍ ክፍፍል',
      'message': 'የመልሕቅ ገንዘብ ቁጠባና ብድር ኅብረት ሥራ ማኅበር ዓመታዊ ጉባኤ በቅርቡ ይካሄዳል።',
      'date': '2026-12-01',
    });
  }

  String tr(String am, String en) => isAmharic ? am : en;

  void toggleLanguage() {
    isAmharic = !isAmharic;
    notifyListeners();
  }

  void toggleHideBalances() {
    hideBalances = !hideBalances;
    notifyListeners();
  }

  String formatAmount(double amount) {
    if (hideBalances) return '****';
    final intVal = amount.round();
    final str = intVal.toString();
    final reg = RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))');
    final formatted = str.replaceAllMapped(reg, (Match m) => '${m[1]},');
    return '$formatted ETB';
  }

  String formatMoney(double amount) => formatAmount(amount);

  List<TransactionModel> memberTransactions(String memberId) {
    return transactions.where((t) => t.memberId == memberId).toList().reversed.toList();
  }

  bool login(String identifier, String pin) {
    final clean = identifier.trim();
    for (final m in members) {
      if ((m.phone == clean || m.memberId.toLowerCase() == clean.toLowerCase()) && m.pin == pin.trim()) {
        currentMember = m;
        notifyListeners();
        return true;
      }
    }
    return false;
  }

  void logout() {
    currentMember = null;
    notifyListeners();
  }

  void changePin(String newPin) {
    if (currentMember != null && newPin.trim().length == 4) {
      currentMember!.pin = newPin.trim();
      notifyListeners();
    }
  }

  void registerMember(MemberModel member) {
    members.add(member);
    currentMember = member;
    notifyListeners();
  }

  void approveMember(String memberId) {
    final idx = members.indexWhere((m) => m.memberId == memberId);
    if (idx != -1) {
      members[idx].status = 'Active';
      notifyListeners();
    }
  }

  void updateMemberByAdmin({
    required String memberId,
    required String fullName,
    required String gender,
    required int age,
    required String phone,
    required String address,
    required String jobSector,
    required String status,
    required String pin,
    required double savings,
    required double shares,
    required double loanTaken,
    required double loanPaid,
    required double dividend,
    required String kinName,
    required String kinRel,
    required String kinPhone,
  }) {
    final idx = members.indexWhere((m) => m.memberId == memberId);
    if (idx != -1) {
      final m = members[idx];
      m.fullName = fullName;
      m.gender = gender;
      m.age = age;
      m.phone = phone;
      m.address = address;
      m.jobSector = jobSector;
      m.status = status;
      if (pin.length == 4) m.pin = pin;
      m.savings = savings;
      m.shares = shares;
      m.loanTaken = loanTaken;
      m.loanPaid = loanPaid;
      m.dividend = dividend;
      m.kinName = kinName;
      m.kinRel = kinRel;
      m.kinPhone = kinPhone;
      notifyListeners();
    }
  }

  void submitReceipt(TransactionModel tx) {
    transactions.add(tx);
    if (tx.status == 'Approved') {
      _applyTransactionToMember(tx);
    }
    notifyListeners();
  }

  void approveReceipt(String txId) {
    final idx = transactions.indexWhere((t) => t.id == txId);
    if (idx != -1 && transactions[idx].status != 'Approved') {
      transactions[idx].status = 'Approved';
      _applyTransactionToMember(transactions[idx]);
      notifyListeners();
    }
  }

  void rejectReceipt(String txId) {
    final idx = transactions.indexWhere((t) => t.id == txId);
    if (idx != -1) {
      transactions[idx].status = 'Rejected';
      notifyListeners();
    }
  }

  void _applyTransactionToMember(TransactionModel tx) {
    final mIdx = members.indexWhere((m) => m.memberId == tx.memberId);
    if (mIdx == -1) return;
    final m = members[mIdx];
    final t = tx.type.toLowerCase();
    if (t.contains('saving') || t.contains('ቁጠባ')) {
      m.savings += tx.amount;
    } else if (t.contains('share') || t.contains('ሼር') || t.contains('ዕጣ')) {
      m.shares += tx.amount;
    } else if (t.contains('loan') || t.contains('ብድር')) {
      m.loanPaid += tx.amount;
    }
  }

  void submitLoanRequest(LoanRequest req) {
    loanRequests.add(req);
    notifyListeners();
  }

  void respondGuarantor(String loanId, bool approved) {
    final idx = loanRequests.indexWhere((l) => l.id == loanId);
    if (idx != -1) {
      loanRequests[idx].guarantorStatus = approved ? 'Approved' : 'Rejected';
      if (!approved) {
        loanRequests[idx].adminStatus = 'Rejected by Guarantor';
      }
      notifyListeners();
    }
  }

  void approveLoan(String loanId) {
    final idx = loanRequests.indexWhere((l) => l.id == loanId);
    if (idx != -1 && loanRequests[idx].adminStatus != 'Approved') {
      final req = loanRequests[idx];
      req.adminStatus = 'Approved';
      final mIdx = members.indexWhere((m) => m.memberId == req.memberId);
      if (mIdx != -1) {
        members[mIdx].loanTaken += req.principal;
      }
      notifyListeners();
    }
  }

  void rejectLoan(String loanId) {
    final idx = loanRequests.indexWhere((l) => l.id == loanId);
    if (idx != -1) {
      loanRequests[idx].adminStatus = 'Rejected';
      notifyListeners();
    }
  }

  double get totalSocietySavings => members.fold(0.0, (sum, m) => sum + m.savings);
  double get totalSocietyShares => members.fold(0.0, (sum, m) => sum + m.shares);
  double get totalAdminFeeIncome => members.length * 30.0;
  double get totalDisbursedLoans => members.fold(0.0, (sum, m) => sum + m.loanRemaining);
  double get totalSocietyExpenses => expenses.fold(0.0, (sum, e) => sum + e.amount);
  double get netSocietyCapital =>
      (totalSocietySavings + totalSocietyShares + totalAdminFeeIncome) - totalSocietyExpenses;

  void recordSocietyExpense(String reason, double amount) {
    if (reason.trim().isEmpty || amount <= 0) return;
    expenses.add(
      ExpenseRecord(
        id: 'EXP-${DateTime.now().millisecondsSinceEpoch}',
        reason: reason.trim(),
        amount: amount,
        date: DateTime.now().toString().split(' ').first,
      ),
    );
    notifyListeners();
  }

  void postAnnouncement(String titleOrMsg, [String? body]) {
    if (titleOrMsg.trim().isEmpty) return;
    announcements.insert(0, {
      'title': body != null ? titleOrMsg.trim() : tr('የማኅበሩ ማስታወቂያ', 'Society Announcement'),
      'message': body != null ? body.trim() : titleOrMsg.trim(),
      'date': DateTime.now().toString().split(' ').first,
    });
    notifyListeners();
  }

  void uploadPdfDocument(String key, String filePath) {
    uploadedPdfs[key] = filePath;
    notifyListeners();
  }

  Future<int> importExcelAndSync(String filePath) async {
    int updatedCount = 0;
    try {
      final bytes = File(filePath).readAsBytesSync();
      final excel = Excel.decodeBytes(bytes);
      for (final table in excel.tables.keys) {
        final sheet = excel.tables[table];
        if (sheet == null) continue;
        for (int r = 1; r < sheet.maxRows; r++) {
          final row = sheet.rows[r];
          if (row.isEmpty) continue;
          final idCell = row[0]?.value?.toString().trim() ?? '';
          if (idCell.isEmpty) continue;

          final mIdx = members.indexWhere(
            (m) => m.memberId.toLowerCase() == idCell.toLowerCase(),
          );
          double parseCol(int c) {
            if (c >= row.length || row[c]?.value == null) return 0.0;
            return double.tryParse(row[c]!.value.toString().replaceAll(',', '').trim()) ?? 0.0;
          }

          if (mIdx != -1) {
            if (row.length > 1 && (row[1]?.value?.toString().trim().isNotEmpty ?? false)) {
              members[mIdx].fullName = row[1]!.value.toString().trim();
            }
            if (row.length > 2) members[mIdx].savings = parseCol(2);
            if (row.length > 3) members[mIdx].shares = parseCol(3);
            if (row.length > 4) members[mIdx].loanTaken = parseCol(4);
            if (row.length > 5) members[mIdx].loanPaid = parseCol(5);
            if (row.length > 6) members[mIdx].dividend = parseCol(6);
            updatedCount++;
          } else if (row.length > 2) {
            members.add(
              MemberModel(
                memberId: idCell,
                fullName: row[1]?.value?.toString().trim() ?? 'አባል ($idCell)',
                dob: '01/Jan/1995',
                age: 31,
                gender: 'ወንድ',
                faydaId: '000000000000',
                phone: '+251900000000',
                address: 'አዲስ አበባ',
                pin: '1234',
                kinName: 'ወራሽ',
                kinRel: 'ቤተሰብ',
                kinFaydaId: '000000000000',
                kinPhone: '+251900000000',
                savings: parseCol(2),
                shares: parseCol(3),
                loanTaken: parseCol(4),
                loanPaid: parseCol(5),
                dividend: parseCol(6),
              ),
            );
            updatedCount++;
          }
        }
      }
      notifyListeners();
    } catch (_) {}
    return updatedCount;
  }

  String generateCsvReport(String category) {
    final buffer = StringBuffer();
    buffer.writeln('Member ID,Full Name,Gender,Age,Phone,Savings (ETB),Shares (ETB),Loan Taken,Loan Paid,Loan Remaining,Dividend,Status');
    for (final m in members) {
      buffer.writeln(
        '"${m.memberId}","${m.fullName}","${m.gender}",${m.age},"${m.phone}",${m.savings},${m.shares},${m.loanTaken},${m.loanPaid},${m.loanRemaining},${m.dividend},"${m.status}"',
      );
    }
    return buffer.toString();
  }
}
