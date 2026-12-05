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
  String status; // 'Active', 'Pending', 'Suspended'

  // Beneficiary / Kin
  String kinName;
  String kinRel;
  String kinDob;
  int kinAge;
  String kinGender;
  String kinFaydaId;
  String kinPhone;
  String kinFaydaFrontPhoto;
  String kinFaydaBackPhoto;

  // Financials
  double savings;
  double shares;
  double monthlyPlan;
  double dividend;
  int activeMonths;

  MemberModel({
    required this.memberId,
    required this.fullName,
    this.dob = '01/Jan/1995',
    this.age = 31,
    this.gender = 'ወንድ',
    this.nationality = 'ኢትዮጵያዊ (Ethiopian)',
    this.faydaId = '',
    required this.phone,
    this.address = 'አዲስ አበባ',
    this.jobSector = 'የግል ሥራ',
    this.passportPhoto = '',
    this.faydaFrontPhoto = '',
    this.faydaBackPhoto = '',
    this.faydaVerified = true,
    this.pin = '1234',
    this.status = 'Active',
    this.kinName = '',
    this.kinRel = 'እህት',
    this.kinDob = '01/Jan/1998',
    this.kinAge = 28,
    this.kinGender = 'ሴት',
    this.kinFaydaId = '',
    this.kinPhone = '',
    this.kinFaydaFrontPhoto = '',
    this.kinFaydaBackPhoto = '',
    this.savings = 0,
    this.shares = 0,
    this.monthlyPlan = 500,
    this.dividend = 0,
    this.activeMonths = 6,
  });

  double get savingsInterest => savings * 0.05;
  double get loanCapacity => savings * 3.0;
}

class PaymentReceipt {
  final String id;
  final String memberId;
  final String memberName;
  final String type;
  final double amount;
  final String receiptNumber;
  final String paymentDate;
  final String photoPath;
  String status; // 'Pending', 'Approved', 'Rejected'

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
}

class LoanModel {
  final String id;
  final String memberId;
  final String memberName;
  final double principal;
  final int durationMonths;
  final double interestRate;
  final String collateralType;
  final String collateralDetails;
  final String? guarantorMemberId;
  final String? guarantorMemberName;
  String guarantorStatus; // 'NotRequired', 'PendingGuarantor', 'ApprovedByGuarantor', 'RejectedByGuarantor'
  String status; // 'PendingGuarantor', 'PendingAdmin', 'Active', 'Completed', 'Rejected'
  double paidAmount;
  final DateTime createdAt;

  LoanModel({
    required this.id,
    required this.memberId,
    required this.memberName,
    required this.principal,
    required this.durationMonths,
    this.interestRate = 0.12,
    required this.collateralType,
    this.collateralDetails = '',
    this.guarantorMemberId,
    this.guarantorMemberName,
    this.guarantorStatus = 'NotRequired',
    this.status = 'PendingAdmin',
    this.paidAmount = 0,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  double get totalInterest => principal * interestRate * (durationMonths / 12.0) * 0.55;
  double get totalRepayable => principal + totalInterest;
  double get remainingBalance => (totalRepayable - paidAmount).clamp(0.0, double.infinity);
  double get monthlyInstallment => durationMonths > 0 ? totalRepayable / durationMonths : totalRepayable;
}

class SocietyExpense {
  final String id;
  final String reason;
  final double amount;
  final DateTime date;

  SocietyExpense({
    required this.id,
    required this.reason,
    required this.amount,
    DateTime? date,
  }) : date = date ?? DateTime.now();
}

class SocietyAnnouncement {
  final String id;
  final String message;
  final DateTime date;

  SocietyAnnouncement({
    required this.id,
    required this.message,
    DateTime? date,
  }) : date = date ?? DateTime.now();
}

class UploadedPdfDoc {
  final String key;
  final String titleAm;
  final String titleEn;
  final String fileName;
  final Uint8List? bytes;
  final DateTime uploadedAt;

  UploadedPdfDoc({
    required this.key,
    required this.titleAm,
    required this.titleEn,
    required this.fileName,
    this.bytes,
    DateTime? uploadedAt,
  }) : uploadedAt = uploadedAt ?? DateTime.now();
}

class AppStore extends ChangeNotifier {
  static final AppStore instance = AppStore._internal();

  bool isAmharic = true;
  bool hideBalances = false;
  bool isAdminLoggedIn = false;
  MemberModel? currentMember;

  final List<MemberModel> members = [];
  final List<PaymentReceipt> receipts = [];
  final List<LoanModel> loans = [];
  final List<SocietyExpense> expenses = [];
  final List<SocietyAnnouncement> announcements = [];
  final Map<String, UploadedPdfDoc> uploadedPDFs = {};

  double operationalFeeIncome = 0;

  AppStore._internal() {
    _seedInitialData();
  }

  void _seedInitialData() {
    final m1 = MemberModel(
      memberId: 'MLK/SAV/00001',
      fullName: 'ካሲም አደም ሙሐመድ',
      dob: '12/May/1990',
      age: 36,
      gender: 'ወንድ',
      faydaId: '482910384721',
      phone: '+251920714309',
      address: 'አዲስ አበባ፣ ቦሌ ክ/ከተማ',
      jobSector: 'ነጋዴ / ንግድ',
      pin: '1234',
      status: 'Active',
      kinName: 'ፋጡማ አደም ሙሐመድ',
      kinRel: 'እህት',
      kinDob: '18/Aug/1994',
      kinAge: 32,
      kinGender: 'ሴት',
      kinFaydaId: '938472615092',
      kinPhone: '+251911223344',
      savings: 25000,
      shares: 15000,
      monthlyPlan: 2000,
      dividend: 1850,
      activeMonths: 10,
    );

    final m2 = MemberModel(
      memberId: 'MLK/SAV/00002',
      fullName: 'ኢዮብ ተስፋዬ ገብሬ',
      dob: '04/Nov/1991',
      age: 35,
      gender: 'ወንድ',
      faydaId: '738291045612',
      phone: '+251912720531',
      address: 'አዲስ አበባ፣ የካ ክ/ከተማ',
      jobSector: 'የመንግሥት ሠራተኛ',
      pin: '1234',
      status: 'Active',
      kinName: 'ሳራ ተስፋዬ ገብሬ',
      kinRel: 'እህት',
      kinDob: '10/Feb/1996',
      kinAge: 30,
      kinGender: 'ሴት',
      kinFaydaId: '519283746501',
      kinPhone: '+251911998877',
      savings: 18000,
      shares: 10000,
      monthlyPlan: 1500,
      dividend: 1200,
      activeMonths: 8,
    );

    final m3 = MemberModel(
      memberId: 'MLK/SAV/00003',
      fullName: 'መሠረት ታደሰ አበበ',
      dob: '21/Jun/1994',
      age: 32,
      gender: 'ሴት',
      faydaId: '610293847561',
      phone: '+251911445566',
      address: 'አዲስ አበባ፣ ለሚ ኩራ',
      jobSector: 'የግል ድርጅት',
      pin: '1234',
      status: 'Active',
      kinName: 'ዳዊት ታደሰ አበበ',
      kinRel: 'ወንድም',
      kinDob: '09/Sep/1997',
      kinAge: 29,
      kinGender: 'ወንድ',
      kinFaydaId: '827364519023',
      kinPhone: '+251922334455',
      savings: 12000,
      shares: 8000,
      monthlyPlan: 1000,
      dividend: 820,
      activeMonths: 7,
    );

    members.addAll([m1, m2, m3]);
    operationalFeeIncome = 900;

    receipts.addAll([
      PaymentReceipt(
        id: 'REC-1001',
        memberId: 'MLK/SAV/00001',
        memberName: 'ካሲም አደም ሙሐመድ',
        type: 'ወርሐዊ ቁጠባ (Savings)',
        amount: 2000,
        receiptNumber: 'FT260918273',
        paymentDate: '2026-12-01',
        status: 'Approved',
      ),
      PaymentReceipt(
        id: 'REC-1002',
        memberId: 'MLK/SAV/00002',
        memberName: 'ኢዮብ ተስፋዬ ገብሬ',
        type: 'ሼር ግዢ (Shares)',
        amount: 5000,
        receiptNumber: 'FT260918999',
        paymentDate: '2026-12-03',
        status: 'Pending',
      ),
    ]);

    announcements.add(
      SocietyAnnouncement(
        id: 'ANN-1',
        message: 'ውድ የመልሕቅ ኅብረት ሥራ ማኅበር አባላት፦ ወርሐዊ ቁጠባዎን ከ500 ብር ጀምሮ ያለገደብ በመቆጠብ የብድር አቅምዎን በ3 እጥፍ ያሳድጉ!',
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

  String formatMoney(double amount) {
    if (hideBalances && !isAdminLoggedIn) return '****';
    return amount.toStringAsFixed(2);
  }

  String formatRawMoney(double amount) => amount.toStringAsFixed(2);

  bool login(String identifier, String pin) {
    final cleanId = identifier.trim();
    final cleanPin = pin.trim();

    if ((cleanId.toLowerCase() == 'admin' || cleanId == '0920714309' || cleanId == '+251920714309') &&
        cleanPin == '0000') {
      isAdminLoggedIn = true;
      currentMember = members.isNotEmpty ? members.first : null;
      notifyListeners();
      return true;
    }

    for (final m in members) {
      final phoneMatch = m.phone == cleanId ||
          m.phone.replaceFirst('+251', '0') == cleanId ||
          cleanId.replaceFirst('0', '+251') == m.phone;
      final idMatch = m.memberId.toLowerCase() == cleanId.toLowerCase();
      if ((phoneMatch || idMatch) && m.pin == cleanPin) {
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
    operationalFeeIncome += 30;
    notifyListeners();
  }

  void updateMemberByAdmin({
    required String memberId,
    String? fullName,
    String? phone,
    String? address,
    String? gender,
    int? age,
    String? jobSector,
    String? pin,
    String? status,
    double? savings,
    double? shares,
    double? dividend,
    String? kinName,
    String? kinRel,
    String? kinPhone,
  }) {
    final idx = members.indexWhere((m) => m.memberId == memberId);
    if (idx == -1) return;
    final m = members[idx];
    if (fullName != null && fullName.isNotEmpty) m.fullName = fullName;
    if (phone != null && phone.isNotEmpty) m.phone = phone;
    if (address != null && address.isNotEmpty) m.address = address;
    if (gender != null && gender.isNotEmpty) m.gender = gender;
    if (age != null && age > 0) m.age = age;
    if (jobSector != null && jobSector.isNotEmpty) m.jobSector = jobSector;
    if (pin != null && pin.length == 4) m.pin = pin;
    if (status != null && status.isNotEmpty) m.status = status;
    if (savings != null) m.savings = savings;
    if (shares != null) m.shares = shares;
    if (dividend != null) m.dividend = dividend;
    if (kinName != null) m.kinName = kinName;
    if (kinRel != null) m.kinRel = kinRel;
    if (kinPhone != null) m.kinPhone = kinPhone;
    notifyListeners();
  }

  void changeMemberPin(String memberId, String newPin) {
    final idx = members.indexWhere((m) => m.memberId == memberId);
    if (idx != -1 && newPin.length == 4) {
      members[idx].pin = newPin;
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
    if (receipt.status == 'Approved') {
      _applyReceiptToMember(receipt);
    }
    notifyListeners();
  }

  void approveReceipt(String receiptId) {
    final idx = receipts.indexWhere((r) => r.id == receiptId);
    if (idx == -1) return;
    if (receipts[idx].status == 'Approved') return;
    receipts[idx].status = 'Approved';
    _applyReceiptToMember(receipts[idx]);
    notifyListeners();
  }

  void rejectReceipt(String receiptId) {
    final idx = receipts.indexWhere((r) => r.id == receiptId);
    if (idx != -1) {
      receipts[idx].status = 'Rejected';
      notifyListeners();
    }
  }

  void _applyReceiptToMember(PaymentReceipt receipt) {
    final mIdx = members.indexWhere((m) => m.memberId == receipt.memberId);
    if (mIdx == -1) return;
    final m = members[mIdx];
    final lowerType = receipt.type.toLowerCase();

    if (lowerType.contains('share') || lowerType.contains('ሼር') || lowerType.contains('ዕጣ')) {
      m.shares += receipt.amount;
    } else if (lowerType.contains('repay') || lowerType.contains('ብድር')) {
      final activeLoans = loans.where((l) => l.memberId == m.memberId && l.status == 'Active').toList();
      if (activeLoans.isNotEmpty) {
        activeLoans.first.paidAmount += receipt.amount;
        if (activeLoans.first.remainingBalance <= 0) {
          activeLoans.first.status = 'Completed';
        }
      }
    } else if (lowerType.contains('registration') || lowerType.contains('መመዝገቢያ')) {
      operationalFeeIncome += receipt.amount;
    } else {
      m.savings += receipt.amount;
      operationalFeeIncome += 30;
    }
  }

  // Loans & Guarantor Workflow
  double availableGuarantorCapacity(String guarantorMemberId) {
    final idx = members.indexWhere((m) => m.memberId == guarantorMemberId);
    if (idx == -1) return 0;
    final g = members[idx];
    final baseCap = g.savings + g.shares;
    double committed = 0;
    for (final l in loans) {
      if (l.guarantorMemberId == guarantorMemberId &&
          (l.status == 'Active' || l.status == 'PendingAdmin' || l.status == 'PendingGuarantor')) {
        committed += l.principal;
      }
    }
    return (baseCap - committed).clamp(0.0, double.infinity);
  }

  void submitLoanApplication(LoanModel loan) {
    loans.insert(0, loan);
    notifyListeners();
  }

  void respondToGuarantorRequest(String loanId, bool accept) {
    final idx = loans.indexWhere((l) => l.id == loanId);
    if (idx == -1) return;
    if (accept) {
      loans[idx].guarantorStatus = 'ApprovedByGuarantor';
      loans[idx].status = 'PendingAdmin';
    } else {
      loans[idx].guarantorStatus = 'RejectedByGuarantor';
      loans[idx].status = 'Rejected';
    }
    notifyListeners();
  }

  void approveLoanByAdmin(String loanId) {
    final idx = loans.indexWhere((l) => l.id == loanId);
    if (idx != -1) {
      loans[idx].status = 'Active';
      notifyListeners();
    }
  }

  void rejectLoanByAdmin(String loanId) {
    final idx = loans.indexWhere((l) => l.id == loanId);
    if (idx != -1) {
      loans[idx].status = 'Rejected';
      notifyListeners();
    }
  }

  // Society Financials & Admin Actions
  int get activeMemberCount => members.where((m) => m.status == 'Active').length;
  double get totalMemberSavings => members.fold(0.0, (sum, m) => sum + m.savings);
  double get totalMemberShares => members.fold(0.0, (sum, m) => sum + m.shares);
  double get totalMemberDividends => members.fold(0.0, (sum, m) => sum + m.dividend);
  double get totalExpenses => expenses.fold(0.0, (sum, e) => sum + e.amount);

  double get totalDisbursedLoans => loans
      .where((l) => l.status == 'Active' || l.status == 'Completed')
      .fold(0.0, (sum, l) => sum + l.principal);

  double get totalOutstandingLoans => loans
      .where((l) => l.status == 'Active')
      .fold(0.0, (sum, l) => sum + l.remainingBalance);

  double get totalSocietyCapital =>
      (totalMemberSavings + totalMemberShares + operationalFeeIncome - totalExpenses).clamp(0.0, double.infinity);

  void recordSocietyExpense(String reason, double amount) {
    if (reason.trim().isEmpty || amount <= 0) return;
    expenses.insert(
      0,
      SocietyExpense(
        id: 'EXP-${DateTime.now().millisecondsSinceEpoch}',
        reason: reason.trim(),
        amount: amount,
      ),
    );
    notifyListeners();
  }

  void postAnnouncement(String message) {
    if (message.trim().isEmpty) return;
    announcements.insert(
      0,
      SocietyAnnouncement(
        id: 'ANN-${DateTime.now().millisecondsSinceEpoch}',
        message: message.trim(),
      ),
    );
    notifyListeners();
  }

  void uploadPdfDocument({
    required String key,
    required String titleAm,
    required String titleEn,
    required String fileName,
    Uint8List? bytes,
  }) {
    uploadedPDFs[key] = UploadedPdfDoc(
      key: key,
      titleAm: titleAm,
      titleEn: titleEn,
      fileName: fileName,
      bytes: bytes,
    );
    notifyListeners();
  }

  // Excel (.xlsx / .xlsm) Import & Auto-Update
  String importExcelAndSync(Uint8List bytes) {
    try {
      final excel = Excel.decodeBytes(bytes);
      int updatedCount = 0;
      int createdCount = 0;

      for (final tableName in excel.tables.keys) {
        final sheet = excel.tables[tableName];
        if (sheet == null || sheet.rows.isEmpty) continue;

        for (int r = 1; r < sheet.rows.length; r++) {
          final row = sheet.rows[r];
          if (row.isEmpty) continue;

          String cellStr(int idx) {
            if (idx >= row.length || row[idx]?.value == null) return '';
            return row[idx]!.value.toString().trim();
          }

          double cellNum(int idx) {
            final s = cellStr(idx).replaceAll(',', '');
            return double.tryParse(s) ?? 0.0;
          }

          final idOrPhone = cellStr(0);
          final name = cellStr(1);
          if (idOrPhone.isEmpty && name.isEmpty) continue;

          final savingsVal = cellNum(2);
          final sharesVal = cellNum(3);
          final dividendVal = cellNum(4);
          final phoneVal = cellStr(5).isNotEmpty ? cellStr(5) : '+251900000000';

          final existingIdx = members.indexWhere((m) =>
              m.memberId.toLowerCase() == idOrPhone.toLowerCase() ||
              m.phone == idOrPhone ||
              (name.isNotEmpty && m.fullName == name));

          if (existingIdx != -1) {
            if (savingsVal > 0) members[existingIdx].savings = savingsVal;
            if (sharesVal > 0) members[existingIdx].shares = sharesVal;
            if (dividendVal > 0) members[existingIdx].dividend = dividendVal;
            if (name.isNotEmpty) members[existingIdx].fullName = name;
            updatedCount++;
          } else {
            final newId = idOrPhone.startsWith('MLK/')
                ? idOrPhone
                : 'MLK/SAV/${(members.length + 1).toString().padLeft(5, '0')}';
            members.add(
              MemberModel(
                memberId: newId,
                fullName: name.isNotEmpty ? name : 'አዲስ አባል ${members.length + 1}',
                phone: phoneVal,
                savings: savingsVal > 0 ? savingsVal : 500,
                shares: sharesVal > 0 ? sharesVal : 1000,
                dividend: dividendVal,
                status: 'Active',
              ),
            );
            createdCount++;
          }
        }
      }

      notifyListeners();
      return tr(
        'Excel ተነብቧል፦ $updatedCount አባላት ታድሰዋል፣ $createdCount አዲስ ተጨምረዋል!',
        'Excel synced: $updatedCount members updated, $createdCount added!',
      );
    } catch (e) {
      return tr('የExcel ፋይል ማንበብ አልተቻለም: $e', 'Failed to parse Excel file: $e');
    }
  }

  String generateCsvReport(String category) {
    final buffer = StringBuffer();
    if (category == 'members') {
      buffer.writeln('MemberID,FullName,Gender,Age,Phone,FaydaID,Status,Savings,Shares,Dividend');
      for (final m in members) {
        buffer.writeln(
            '${m.memberId},"${m.fullName}",${m.gender},${m.age},${m.phone},${m.faydaId},${m.status},${m.savings},${m.shares},${m.dividend}');
      }
    } else if (category == 'savings') {
      buffer.writeln('MemberID,FullName,Savings,Interest5Percent,MonthlyPlan');
      for (final m in members) {
        buffer.writeln('${m.memberId},"${m.fullName}",${m.savings},${m.savingsInterest},${m.monthlyPlan}');
      }
    } else if (category == 'shares') {
      buffer.writeln('MemberID,FullName,SharesETB,ShareCount');
      for (final m in members) {
        buffer.writeln('${m.memberId},"${m.fullName}",${m.shares},${(m.shares / 1000).floor()}');
      }
    } else if (category == 'loans') {
      buffer.writeln('LoanID,MemberID,MemberName,Principal,DurationMonths,TotalRepayable,Paid,Remaining,Status');
      for (final l in loans) {
        buffer.writeln(
            '${l.id},${l.memberId},"${l.memberName}",${l.principal},${l.durationMonths},${l.totalRepayable},${l.paidAmount},${l.remainingBalance},${l.status}');
      }
    } else {
      buffer.writeln('MemberID,FullName,Shares,Savings,Dividend');
      for (final m in members) {
        buffer.writeln('${m.memberId},"${m.fullName}",${m.shares},${m.savings},${m.dividend}');
      }
    }
    return utf8.decode(utf8.encode(buffer.toString()));
  }
}
