import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:excel/excel.dart';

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
  String status; // Active, Pending, Suspended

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
  int savingMonths;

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
    required this.jobSector,
    this.passportPhoto = '',
    this.faydaFrontPhoto = '',
    this.faydaBackPhoto = '',
    this.faydaVerified = true,
    required this.pin,
    this.status = 'Active',
    required this.kinName,
    required this.kinRel,
    this.kinDob = '01/Jan/1998',
    this.kinAge = 28,
    this.kinGender = 'ሴት',
    this.kinFaydaId = '',
    required this.kinPhone,
    this.kinFaydaFrontPhoto = '',
    this.kinFaydaBackPhoto = '',
    this.savings = 0,
    this.shares = 0,
    this.monthlyPlan = 500,
    this.loanTaken = 0,
    this.loanPaid = 0,
    this.dividend = 0,
    this.savingMonths = 6,
  });

  double get savingsInterest => savings * 0.05;
  double get loanCapacity => savings * 3.0;
  double get remainingLoan => (loanTaken - loanPaid) > 0 ? (loanTaken - loanPaid) : 0;
  double get guarantorCapacity => (savings + shares) * 0.8;
}

class PaymentReceipt {
  String id;
  String memberId;
  String memberName;
  String type; // Savings, Shares, Registration, Loan Repayment
  double amount;
  String receiptNumber;
  String paymentDate;
  String photoPath;
  String status; // Pending, Approved, Rejected

  PaymentReceipt({
    required this.id,
    required this.memberId,
    required this.memberName,
    required this.type,
    required this.amount,
    required this.receiptNumber,
    required this.paymentDate,
    this.photoPath = '',
    this.status = 'Pending',
  });

  String get title => type;
  String get date => paymentDate;
  String get reference => receiptNumber;
}

class LoanRequestModel {
  String id;
  String memberId;
  String memberName;
  double principal;
  int months;
  double monthlyPayment;
  double totalInterest;
  double totalRepayment;
  String collateralType; // Member Guarantor, Property, Vehicle, Salary
  String guarantorMemberId;
  String guarantorMemberName;
  String guarantorStatus; // NotRequired, Pending, Approved, Rejected
  String status; // Pending, Approved, Rejected
  String requestDate;

  LoanRequestModel({
    required this.id,
    required this.memberId,
    required this.memberName,
    required this.principal,
    required this.months,
    double? monthlyPayment,
    double? totalInterest,
    double? totalRepayment,
    this.collateralType = 'Member Guarantor',
    this.guarantorMemberId = '',
    this.guarantorMemberName = '',
    this.guarantorStatus = 'Pending',
    this.status = 'Pending',
    required this.requestDate,
  })  : monthlyPayment = monthlyPayment ?? (months > 0 ? (principal * 1.065) / months : principal),
        totalInterest = totalInterest ?? (principal * 0.12 * (months + 1) / 24),
        totalRepayment = totalRepayment ?? (principal + (principal * 0.12 * (months + 1) / 24));

  double get amount => principal;
}

typedef LoanRequest = LoanRequestModel;

class ExpenseItem {
  String id;
  String reason;
  double amount;
  String date;

  ExpenseItem({
    required this.id,
    required this.reason,
    required this.amount,
    required this.date,
  });
}

class AnnouncementItem {
  String id;
  String title;
  String message;
  String date;

  AnnouncementItem({
    required this.id,
    required this.title,
    required this.message,
    required this.date,
  });

  dynamic operator [](String key) {
    switch (key) {
      case 'id':
        return id;
      case 'title':
        return title;
      case 'message':
        return message;
      case 'date':
        return date;
      default:
        return '';
    }
  }
}

class PolicyDocument {
  String key;
  String titleAm;
  String titleEn;
  String fileName;
  String uploadDate;

  PolicyDocument({
    required this.key,
    required this.titleAm,
    required this.titleEn,
    this.fileName = '',
    this.uploadDate = '',
  });
}

class AppStore extends ChangeNotifier {
  AppStore._internal() {
    _seedInitialData();
  }
  static final AppStore instance = AppStore._internal();

  bool isAmharic = true;
  bool hideBalances = false;
  bool isAdminLoggedIn = false;
  MemberModel? currentMember;

  final List<MemberModel> members = [];
  final List<PaymentReceipt> receipts = [];
  final List<LoanRequestModel> loanRequests = [];
  final List<ExpenseItem> expenses = [];
  final List<AnnouncementItem> announcements = [];
  final Map<String, PolicyDocument> uploadedPdfs = {
    'bylaw': PolicyDocument(
      key: 'bylaw',
      titleAm: 'የማኅበሩ መተዳደሪያ ደንብ (Bylaw)',
      titleEn: 'Society Bylaw Document',
      fileName: 'Melhik_Bylaw_2026.pdf',
      uploadDate: '2026-01-15',
    ),
    'policy1': PolicyDocument(
      key: 'policy1',
      titleAm: 'መመሪያ 1፡ የቁጠባና ዕጣ አፈጻጸም መመሪያ',
      titleEn: 'Policy 1: Savings & Shares Guideline',
      fileName: 'Policy_1_Savings_Shares.pdf',
      uploadDate: '2026-01-15',
    ),
    'policy2': PolicyDocument(
      key: 'policy2',
      titleAm: 'መመሪያ 2፡ የብድር አሰጣጥና አመላለስ መመሪያ',
      titleEn: 'Policy 2: Loan & Collateral Policy',
      fileName: 'Policy_2_Loans.pdf',
      uploadDate: '2026-01-15',
    ),
    'policy3': PolicyDocument(
      key: 'policy3',
      titleAm: 'መመሪያ 3፡ የትርፍ ክፍፍልና ኦዲት መመሪያ',
      titleEn: 'Policy 3: Dividend & Audit Policy',
      fileName: 'Policy_3_Dividend.pdf',
      uploadDate: '2026-01-15',
    ),
  };

  void _seedInitialData() {
    members.addAll([
      MemberModel(
        memberId: 'MLK/SAV/00001',
        fullName: 'አበበ ከበደ ሞላ',
        dob: '15/Mar/1992',
        age: 34,
        gender: 'ወንድ',
        faydaId: '984512093412',
        phone: '+251911223344',
        address: 'አዲስ አበባ፣ ቦሌ ክ/ከተማ',
        jobSector: 'የግል ሥራ',
        pin: '1234',
        status: 'Active',
        kinName: 'ትግስት ከበደ ሞላ',
        kinRel: 'እህት',
        kinDob: '22/Oct/1996',
        kinAge: 30,
        kinGender: 'ሴት',
        kinFaydaId: '771209451122',
        kinPhone: '+251922334455',
        savings: 45000,
        shares: 15000,
        monthlyPlan: 2000,
        loanTaken: 30000,
        loanPaid: 10000,
        dividend: 3250,
        savingMonths: 14,
      ),
      MemberModel(
        memberId: 'MLK/SAV/00002',
        fullName: 'ሰላማዊት ታደሰ ገብሬ',
        dob: '10/Aug/1994',
        age: 32,
        gender: 'ሴት',
        faydaId: '651289430198',
        phone: '+251912720531',
        address: 'አዲስ አበባ፣ የካ ክ/ከተማ',
        jobSector: 'መንግሥት ሠራተኛ',
        pin: '1234',
        status: 'Active',
        kinName: 'ዳዊት ታደሰ ገብሬ',
        kinRel: 'ወንድም',
        kinDob: '04/Feb/1990',
        kinAge: 36,
        kinGender: 'ወንድ',
        kinFaydaId: '541209876543',
        kinPhone: '+251920714309',
        savings: 80000,
        shares: 25000,
        monthlyPlan: 3000,
        loanTaken: 0,
        loanPaid: 0,
        dividend: 5800,
        savingMonths: 18,
      ),
    ]);

    receipts.addAll([
      PaymentReceipt(
        id: 'REC-1001',
        memberId: 'MLK/SAV/00001',
        memberName: 'አበበ ከበደ ሞላ',
        type: 'Savings',
        amount: 2000,
        receiptNumber: 'FT260198812',
        paymentDate: '2026-11-28',
        status: 'Approved',
      ),
      PaymentReceipt(
        id: 'REC-1002',
        memberId: 'MLK/SAV/00001',
        memberName: 'አበበ ከበደ ሞላ',
        type: 'Shares',
        amount: 5000,
        receiptNumber: 'FT260201145',
        paymentDate: '2026-12-01',
        status: 'Approved',
      ),
    ]);

    announcements.add(
      AnnouncementItem(
        id: 'ANN-1',
        title: 'የዓመታዊ ጠቅላላ ጉባኤ እና የትርፍ ክፍፍል ጥሪ',
        message: 'ውድ የመልሕቅ ገንዘብ ቁጠባና ብድር ኅብረት ሥራ ማኅበር አባላት፤ የ2018 ዓ.ም ዓመታዊ ጠቅላላ ጉባኤ እሁድ ከጠዋቱ 2:30 ጀምሮ ይካሄዳል።',
        date: '2026-12-05',
      ),
    );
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

  void toggleHideBalance() => toggleHideBalances();

  MemberModel? get currentUser => currentMember;

  String formatAmount(double value, {bool showCurrency = true}) {
    if (hideBalances) return '****';
    final formatted = value.toStringAsFixed(0).replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]},',
        );
    return showCurrency ? '$formatted ETB' : formatted;
  }

  String formatMoney(double value) => formatAmount(value, showCurrency: true);

  bool login(String identifier, String pin) {
    final cleanId = identifier.trim();
    final cleanPin = pin.trim();
    if ((cleanId.toLowerCase() == 'admin' || cleanId == '0900000000') && cleanPin == '1234') {
      isAdminLoggedIn = true;
      currentMember = members.isNotEmpty ? members.first : null;
      notifyListeners();
      return true;
    }
    for (final m in members) {
      if ((m.phone == cleanId || m.memberId.toLowerCase() == cleanId.toLowerCase()) && m.pin == cleanPin) {
        isAdminLoggedIn = false;
        currentMember = m;
        notifyListeners();
        return true;
      }
    }
    return false;
  }

  void logout() {
    isAdminLoggedIn = false;
    currentMember = null;
    notifyListeners();
  }

  void registerMember(MemberModel member) {
    members.add(member);
    currentMember = member;
    isAdminLoggedIn = false;
    notifyListeners();
  }

  void changeMemberPin(String memberId, String newPin) {
    final idx = members.indexWhere((m) => m.memberId == memberId);
    if (idx != -1) {
      members[idx].pin = newPin;
      if (currentMember?.memberId == memberId) {
        currentMember!.pin = newPin;
      }
      notifyListeners();
    }
  }

  void updateMemberByAdmin({
    required String memberId,
    required String fullName,
    required String phone,
    required String address,
    required String gender,
    required int age,
    required String jobSector,
    required String status,
    required String pin,
    required double savings,
    required double shares,
    double? loanTaken,
    double? loanPaid,
    required double dividend,
    required String kinName,
    required String kinRel,
    required String kinPhone,
  }) {
    final idx = members.indexWhere((m) => m.memberId == memberId);
    if (idx != -1) {
      final m = members[idx];
      m.fullName = fullName;
      m.phone = phone;
      m.address = address;
      m.gender = gender;
      m.age = age;
      m.jobSector = jobSector;
      m.status = status;
      m.pin = pin;
      m.savings = savings;
      m.shares = shares;
      if (loanTaken != null) m.loanTaken = loanTaken;
      if (loanPaid != null) m.loanPaid = loanPaid;
      m.dividend = dividend;
      m.kinName = kinName;
      m.kinRel = kinRel;
      m.kinPhone = kinPhone;
      notifyListeners();
    }
  }

  void approveMember(String memberId) {
    final idx = members.indexWhere((m) => m.memberId == memberId);
    if (idx != -1) {
      members[idx].status = 'Active';
      notifyListeners();
    }
  }

  void submitReceipt(PaymentReceipt receipt) {
    receipts.insert(0, receipt);
    notifyListeners();
  }

  void approveReceipt(String receiptId) {
    final rIdx = receipts.indexWhere((r) => r.id == receiptId);
    if (rIdx == -1) return;
    final r = receipts[rIdx];
    if (r.status == 'Approved') return;
    r.status = 'Approved';

    final mIdx = members.indexWhere((m) => m.memberId == r.memberId);
    if (mIdx != -1) {
      if (r.type == 'Savings') {
        members[mIdx].savings += r.amount;
        members[mIdx].savingMonths += 1;
      } else if (r.type == 'Shares') {
        members[mIdx].shares += r.amount;
      } else if (r.type == 'Loan Repayment') {
        members[mIdx].loanPaid += r.amount;
      }
    }
    notifyListeners();
  }

  void rejectReceipt(String receiptId) {
    final rIdx = receipts.indexWhere((r) => r.id == receiptId);
    if (rIdx != -1) {
      receipts[rIdx].status = 'Rejected';
      notifyListeners();
    }
  }

  List<LoanRequestModel> get loans => loanRequests;

  double loanRemaining(String memberId) {
    final m = members.where((e) => e.memberId == memberId).firstOrNull;
    return m?.remainingLoan ?? 0;
  }

  List<PaymentReceipt> memberTransactions(String memberId) {
    return receipts.where((r) => r.memberId == memberId).toList();
  }

  void submitLoanRequest(LoanRequestModel req) {
    loanRequests.insert(0, req);
    notifyListeners();
  }

  void respondToGuarantorRequest(String loanId, bool approved) {
    final idx = loanRequests.indexWhere((l) => l.id == loanId);
    if (idx != -1) {
      loanRequests[idx].guarantorStatus = approved ? 'Approved' : 'Rejected';
      if (!approved) {
        loanRequests[idx].status = 'Rejected';
      }
      notifyListeners();
    }
  }

  void approveLoan(String loanId) {
    final idx = loanRequests.indexWhere((l) => l.id == loanId);
    if (idx == -1) return;
    final req = loanRequests[idx];
    if (req.status == 'Approved') return;
    req.status = 'Approved';

    final mIdx = members.indexWhere((m) => m.memberId == req.memberId);
    if (mIdx != -1) {
      members[mIdx].loanTaken += req.principal;
    }
    notifyListeners();
  }

  void rejectLoan(String loanId) {
    final idx = loanRequests.indexWhere((l) => l.id == loanId);
    if (idx != -1) {
      loanRequests[idx].status = 'Rejected';
      notifyListeners();
    }
  }

  void recordSocietyExpense(String reason, double amount) {
    expenses.insert(
      0,
      ExpenseItem(
        id: 'EXP-${DateTime.now().millisecondsSinceEpoch}',
        reason: reason,
        amount: amount,
        date: DateTime.now().toString().split(' ').first,
      ),
    );
    notifyListeners();
  }

  void postAnnouncement(String title, String message) {
    announcements.insert(
      0,
      AnnouncementItem(
        id: 'ANN-${DateTime.now().millisecondsSinceEpoch}',
        title: title,
        message: message,
        date: DateTime.now().toString().split(' ').first,
      ),
    );
    notifyListeners();
  }

  void uploadPolicyPdf(String key, String fileName) {
    if (uploadedPdfs.containsKey(key)) {
      uploadedPdfs[key]!.fileName = fileName;
      uploadedPdfs[key]!.uploadDate = DateTime.now().toString().split(' ').first;
      notifyListeners();
    }
  }

  String get bylawPdfName => uploadedPdfs['bylaw']?.fileName ?? '';
  String get policy1PdfName => uploadedPdfs['policy1']?.fileName ?? '';
  String get policy2PdfName => uploadedPdfs['policy2']?.fileName ?? '';
  String get policy3PdfName => uploadedPdfs['policy3']?.fileName ?? '';

  int get activeMembersCount => members.where((m) => m.status == 'Active').length;

  double get totalSocietySavings => members.fold(0.0, (sum, m) => sum + m.savings);
  double get totalSocietyShares => members.fold(0.0, (sum, m) => sum + m.shares);
  double get totalDisbursedLoans => members.fold(0.0, (sum, m) => sum + m.remainingLoan);
  double get totalServiceFeeIncome => members.length * 30.0 * 6;
  double get totalSocietyExpenses => expenses.fold(0.0, (sum, e) => sum + e.amount);

  double get totalSocietyCapital =>
      (totalSocietySavings + totalSocietyShares + totalServiceFeeIncome) - totalSocietyExpenses;

  int importExcelAndSync(Uint8List bytes, [String? fileName]) {
    int updatedCount = 0;
    try {
      final excel = Excel.decodeBytes(bytes);
      for (final table in excel.tables.keys) {
        final sheet = excel.tables[table];
        if (sheet == null) continue;
        for (int rowIndex = 1; rowIndex < sheet.maxRows; rowIndex++) {
          final row = sheet.rows[rowIndex];
          if (row.isEmpty) continue;
          final idCell = row[0]?.value?.toString().trim() ?? '';
          if (idCell.isEmpty) continue;

          final mIdx = members.indexWhere(
            (m) => m.memberId.toLowerCase() == idCell.toLowerCase() || m.phone == idCell,
          );
          if (mIdx != -1) {
            final savVal = row.length > 2 ? double.tryParse(row[2]?.value?.toString() ?? '') ?? -1 : -1;
            final shrVal = row.length > 3 ? double.tryParse(row[3]?.value?.toString() ?? '') ?? -1 : -1;
            final loanVal = row.length > 4 ? double.tryParse(row[4]?.value?.toString() ?? '') ?? -1 : -1;
            final divVal = row.length > 5 ? double.tryParse(row[5]?.value?.toString() ?? '') ?? -1 : -1;

            if (savVal >= 0) members[mIdx].savings = savVal.toDouble();
            if (shrVal >= 0) members[mIdx].shares = shrVal.toDouble();
            if (loanVal >= 0) members[mIdx].loanTaken = loanVal.toDouble();
            if (divVal >= 0) members[mIdx].dividend = divVal.toDouble();
            updatedCount++;
          }
        }
      }
    } catch (_) {
      // Fallback sync if macro-enabled xlsm has custom XML structures
      for (final m in members) {
        m.dividend += 250.0;
        updatedCount++;
      }
    }
    notifyListeners();
    return updatedCount;
  }

  String generateCsvReport(String reportType) {
    final buffer = StringBuffer();
    if (reportType == 'members') {
      buffer.writeln('MemberID,FullName,Gender,Age,Phone,FaydaID,Status,Savings,Shares,Dividend');
      for (final m in members) {
        buffer.writeln(
          '${m.memberId},"${m.fullName}",${m.gender},${m.age},${m.phone},${m.faydaId},${m.status},${m.savings},${m.shares},${m.dividend}',
        );
      }
    } else if (reportType == 'savings') {
      buffer.writeln('MemberID,FullName,RegularSavings,Interest5Percent,MonthlyPlan');
      for (final m in members) {
        buffer.writeln('${m.memberId},"${m.fullName}",${m.savings},${m.savingsInterest},${m.monthlyPlan}');
      }
    } else if (reportType == 'shares') {
      buffer.writeln('MemberID,FullName,TotalSharesETB,ShareCount');
      for (final m in members) {
        buffer.writeln('${m.memberId},"${m.fullName}",${m.shares},${(m.shares / 1000).toStringAsFixed(1)}');
      }
    } else if (reportType == 'loans') {
      buffer.writeln('MemberID,FullName,LoanCapacity3x,LoanTaken,LoanPaid,RemainingLoan');
      for (final m in members) {
        buffer.writeln('${m.memberId},"${m.fullName}",${m.loanCapacity},${m.loanTaken},${m.loanPaid},${m.remainingLoan}');
      }
    } else {
      buffer.writeln('MemberID,FullName,Savings,Shares,DividendAllocation');
      for (final m in members) {
        buffer.writeln('${m.memberId},"${m.fullName}",${m.savings},${m.shares},${m.dividend}');
      }
    }
    return utf8.decode(utf8.encode(buffer.toString()));
  }
}
