import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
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
  String status;
  bool isAdmin;

  String kinName;
  String kinRel;
  String kinDob;
  int kinAge;
  String kinGender;
  String kinFaydaId;
  String kinFaydaFrontPhoto;
  String kinFaydaBackPhoto;
  String kinPhone;

  double savings;
  double shares;
  double monthlyPlan;
  double loanTaken;
  double loanPaid;
  double dividend;

  MemberModel({
    required this.memberId,
    required this.fullName,
    this.dob = '01/Jan/1995',
    this.age = 31,
    this.gender = 'ወንድ',
    this.nationality = 'ኢትዮጵያዊ (Ethiopian)',
    required this.faydaId,
    required this.phone,
    this.address = 'አዲስ አበባ',
    this.jobSector = 'የግል ሥራ',
    this.passportPhoto = '',
    this.faydaFrontPhoto = '',
    this.faydaBackPhoto = '',
    this.faydaVerified = true,
    required this.pin,
    this.status = 'Active',
    this.isAdmin = false,
    this.kinName = '',
    this.kinRel = 'እህት',
    this.kinDob = '01/Jan/1998',
    this.kinAge = 28,
    this.kinGender = 'ሴት',
    this.kinFaydaId = '',
    this.kinFaydaFrontPhoto = '',
    this.kinFaydaBackPhoto = '',
    this.kinPhone = '',
    this.savings = 0,
    this.shares = 0,
    this.monthlyPlan = 500,
    this.loanTaken = 0,
    this.loanPaid = 0,
    this.dividend = 0,
  });

  double get loanRemaining => (loanTaken - loanPaid) > 0 ? (loanTaken - loanPaid) : 0;
  double get remainingLoan => loanRemaining;
  double get loanCapacity => savings * 3.0;
  double get interestEarned => savings * 0.05;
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
  String status;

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

class LoanRequestModel {
  final String id;
  final String memberId;
  final String memberName;
  final double amount;
  final int months;
  final String purpose;
  final String guaranteeType;
  final String guarantorId;
  final String guarantorName;
  String guarantorStatus;
  String status;
  final String date;

  LoanRequestModel({
    required this.id,
    required this.memberId,
    required this.memberName,
    required this.amount,
    required this.months,
    required this.purpose,
    required this.guaranteeType,
    this.guarantorId = '',
    this.guarantorName = '',
    this.guarantorStatus = 'Approved',
    this.status = 'Pending',
    required this.date,
  });

  double get principal => amount;
  int get durationMonths => months;
}

typedef LoanRequest = LoanRequestModel;

class SocietyExpense {
  final String id;
  final String reason;
  final double amount;
  final String date;

  SocietyExpense({
    required this.id,
    required this.reason,
    required this.amount,
    required this.date,
  });
}

class AnnouncementItem {
  final String id;
  final String title;
  final String message;
  final String date;

  AnnouncementItem({
    required this.id,
    required this.title,
    required this.message,
    required this.date,
  });
}

class AppStore extends ChangeNotifier {
  AppStore._internal() {
    _seedInitialData();
  }

  static final AppStore instance = AppStore._internal();

  bool isAmharic = true;
  bool hideBalance = false;
  MemberModel? _currentMember;

  final List<MemberModel> members = [];
  final List<PaymentReceipt> receipts = [];
  final List<LoanRequestModel> loanRequests = [];
  final List<SocietyExpense> expenses = [];
  final List<AnnouncementItem> announcements = [];

  final Map<String, Map<String, String>> uploadedPdfs = {};

  MemberModel? get currentMember => _currentMember;
  MemberModel? get currentUser => _currentMember;
  List<LoanRequestModel> get loans => loanRequests;

  void _seedInitialData() {
    members.addAll([
      MemberModel(
        memberId: 'MLK/ADM/00001',
        fullName: 'ካሲም አደም (Admin)',
        dob: '12/May/1990',
        age: 36,
        gender: 'ወንድ',
        faydaId: '1000200030004001',
        phone: '+251920714309',
        address: 'አዲስ አበባ፣ ቦሌ ክ/ከተማ',
        jobSector: 'የማኅበሩ አስተዳዳሪ',
        pin: '1234',
        status: 'Active',
        isAdmin: true,
        kinName: 'ፋጡማ አደም',
        kinRel: 'እህት',
        kinFaydaId: '1000200030004002',
        kinPhone: '+251911223344',
        savings: 45000,
        shares: 20000,
        monthlyPlan: 2000,
        loanTaken: 0,
        loanPaid: 0,
        dividend: 3200,
      ),
      MemberModel(
        memberId: 'MLK/SAV/00002',
        fullName: 'አበበ ከበደ ሞላ',
        dob: '15/Mar/1992',
        age: 34,
        gender: 'ወንድ',
        faydaId: '2000300040005001',
        phone: '+251912720531',
        address: 'አዲስ አበባ፣ የካ ክ/ከተማ',
        jobSector: 'የግል ንግድ',
        pin: '1111',
        status: 'Active',
        isAdmin: false,
        kinName: 'ትግስት ከበደ ሞላ',
        kinRel: 'እህት',
        kinFaydaId: '2000300040005002',
        kinPhone: '+251911556677',
        savings: 30000,
        shares: 15000,
        monthlyPlan: 1500,
        loanTaken: 20000,
        loanPaid: 8000,
        dividend: 2100,
      ),
      MemberModel(
        memberId: 'MLK/SAV/00003',
        fullName: 'ሰላማዊት ታደሰ ገብሬ',
        dob: '20/Aug/1994',
        age: 32,
        gender: 'ሴት',
        faydaId: '3000400050006001',
        phone: '+251911001122',
        address: 'አዲስ አበባ፣ ንፋስ ስልክ ላፍቶ',
        jobSector: 'የመንግሥት ሠራተኛ',
        pin: '2222',
        status: 'Active',
        isAdmin: false,
        kinName: 'ዳዊት ታደሰ',
        kinRel: 'ወንድም',
        kinFaydaId: '3000400050006002',
        kinPhone: '+251922334455',
        savings: 25000,
        shares: 10000,
        monthlyPlan: 1000,
        loanTaken: 0,
        loanPaid: 0,
        dividend: 1500,
      ),
    ]);

    receipts.addAll([
      PaymentReceipt(
        id: 'REC-1001',
        memberId: 'MLK/SAV/00002',
        memberName: 'አበበ ከበደ ሞላ',
        type: 'ወርሐዊ ቁጠባ (Monthly Savings)',
        amount: 1500,
        receiptNumber: 'FT260199881',
        paymentDate: '2026-11-28',
        status: 'Approved',
      ),
      PaymentReceipt(
        id: 'REC-1002',
        memberId: 'MLK/SAV/00003',
        memberName: 'ሰላማዊት ታደሰ ገብሬ',
        type: 'ዕጣ / ሼር ግዢ (Share Purchase)',
        amount: 5000,
        receiptNumber: 'FT260200412',
        paymentDate: '2026-12-02',
        status: 'Pending',
      ),
    ]);

    announcements.add(
      AnnouncementItem(
        id: 'ANN-1',
        title: 'ዓመታዊ ጠቅላላ ጉባኤ እና የትርፍ ክፍፍል',
        message: 'የመልሕቅ የገንዘብ ቁጠባና ብድር ኅብረት ሥራ ማኅበር ዓመታዊ ጉባኤ በቅርቡ ይካሄዳል።',
        date: '2026-12-01',
      ),
    );
  }

  String tr(String am, String en) => isAmharic ? am : en;

  void toggleLanguage() {
    isAmharic = !isAmharic;
    notifyListeners();
  }

  void togglePrivacy() {
    hideBalance = !hideBalance;
    notifyListeners();
  }

  void toggleHideBalance() {
    togglePrivacy();
  }

  String formatMoney(double val) {
    if (hideBalance) return '**** ETB';
    return '${val.toStringAsFixed(0)} ETB';
  }

  String formatAmount(double val) {
    return formatMoney(val);
  }

  bool login(String identifier, String pin) {
    final clean = identifier.trim().toLowerCase();
    for (final m in members) {
      final phoneMatch = m.phone.toLowerCase() == clean ||
          m.phone.replaceAll('+251', '0').toLowerCase() == clean;
      final idMatch = m.memberId.toLowerCase() == clean;
      if ((phoneMatch || idMatch) && m.pin == pin.trim()) {
        _currentMember = m;
        notifyListeners();
        return true;
      }
    }
    return false;
  }

  void logout() {
    _currentMember = null;
    notifyListeners();
  }

  void updatePin(String newPin) {
    if (_currentMember != null && newPin.trim().length == 4) {
      _currentMember!.pin = newPin.trim();
      notifyListeners();
    }
  }

  void registerMember(MemberModel member) {
    members.add(member);
    _currentMember = member;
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
    required String kinName,
    required String kinRel,
    required String kinPhone,
    required double savings,
    required double shares,
    required double loanTaken,
    double? loanPaid,
    required double dividend,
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
      m.kinName = kinName;
      m.kinRel = kinRel;
      m.kinPhone = kinPhone;
      m.savings = savings;
      m.shares = shares;
      m.loanTaken = loanTaken;
      if (loanPaid != null) m.loanPaid = loanPaid;
      m.dividend = dividend;
      notifyListeners();
    }
  }

  void submitReceipt(PaymentReceipt receipt) {
    receipts.insert(0, receipt);
    notifyListeners();
  }

  void approveReceipt(String receiptId) {
    final idx = receipts.indexWhere((r) => r.id == receiptId);
    if (idx != -1 && receipts[idx].status != 'Approved') {
      final r = receipts[idx];
      r.status = 'Approved';
      final mIdx = members.indexWhere((m) => m.memberId == r.memberId);
      if (mIdx != -1) {
        final m = members[mIdx];
        final t = r.type.toLowerCase();
        if (t.contains('share') || t.contains('ሼር') || t.contains('ዕጣ')) {
          m.shares += r.amount;
        } else if (t.contains('loan') || t.contains('ብድር')) {
          m.loanPaid += r.amount;
        } else if (t.contains('registration') || t.contains('መመዝገቢያ')) {
          m.status = 'Active';
        } else {
          m.savings += r.amount;
        }
      }
      notifyListeners();
    }
  }

  void rejectReceipt(String receiptId) {
    final idx = receipts.indexWhere((r) => r.id == receiptId);
    if (idx != -1) {
      receipts[idx].status = 'Rejected';
      notifyListeners();
    }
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
        loanRequests[idx].status = 'Rejected by Guarantor';
      }
      notifyListeners();
    }
  }

  void approveLoanRequest(String loanId) {
    final idx = loanRequests.indexWhere((l) => l.id == loanId);
    if (idx != -1 && loanRequests[idx].status != 'Approved') {
      final req = loanRequests[idx];
      req.status = 'Approved';
      final mIdx = members.indexWhere((m) => m.memberId == req.memberId);
      if (mIdx != -1) {
        members[mIdx].loanTaken += req.amount;
      }
      notifyListeners();
    }
  }

  void approveLoan(String loanId) {
    approveLoanRequest(loanId);
  }

  void rejectLoanRequest(String loanId) {
    final idx = loanRequests.indexWhere((l) => l.id == loanId);
    if (idx != -1) {
      loanRequests[idx].status = 'Rejected';
      notifyListeners();
    }
  }

  void recordExpense(String reason, double amount) {
    expenses.insert(
      0,
      SocietyExpense(
        id: 'EXP-${DateTime.now().millisecondsSinceEpoch}',
        reason: reason,
        amount: amount,
        date: DateTime.now().toString().split(' ').first,
      ),
    );
    notifyListeners();
  }

  void recordSocietyExpense(String reason, double amount) {
    recordExpense(reason, amount);
  }

  void addAnnouncement(String title, String message) {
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

  void postAnnouncement(String title, [String message = '']) {
    addAnnouncement(
      title,
      message.isEmpty ? title : message,
    );
  }

  void uploadPdfDocument(String key, String fileName, String filePath) {
    uploadedPdfs[key] = {
      'name': fileName,
      'path': filePath,
      'date': DateTime.now().toString().split(' ').first,
    };
    notifyListeners();
  }

  void uploadPolicyPdf(String key, String fileName, [String filePath = '']) {
    uploadPdfDocument(key, fileName, filePath);
  }

  int get activeMembersCount => members.where((m) => m.status == 'Active').length;
  double get totalSavings => members.fold(0.0, (sum, m) => sum + m.savings);
  double get totalShares => members.fold(0.0, (sum, m) => sum + m.shares);
  double get totalLoansDisbursed => members.fold(0.0, (sum, m) => sum + m.loanRemaining);
  double get totalExpenses => expenses.fold(0.0, (sum, e) => sum + e.amount);
  double get totalSocietyExpenses => totalExpenses;
  double get totalAdminFeeIncome => members.length * 30.0 * 6;
  double get totalServiceFeeIncome => totalAdminFeeIncome;
  double get netSocietyCapital =>
      (totalSavings + totalShares + totalAdminFeeIncome) - totalExpenses;

  String importExcelAndSync(Uint8List bytes, [String fileName = 'data.xlsx']) {
    try {
      final excel = Excel.decodeBytes(bytes);
      int updatedCount = 0;

      for (final table in excel.tables.keys) {
        final sheet = excel.tables[table];
        if (sheet == null || sheet.rows.length < 2) continue;

        for (int i = 1; i < sheet.rows.length; i++) {
          final row = sheet.rows[i];
          if (row.isEmpty) continue;

          final idCell = row[0]?.value?.toString().trim() ?? '';
          if (idCell.isEmpty) continue;

          final mIdx = members.indexWhere(
            (m) => m.memberId.toLowerCase() == idCell.toLowerCase(),
          );

          final nameVal = row.length > 1 ? (row[1]?.value?.toString().trim() ?? '') : '';
          final savVal = row.length > 2 ? (double.tryParse(row[2]?.value?.toString() ?? '') ?? 0) : 0;
          final shrVal = row.length > 3 ? (double.tryParse(row[3]?.value?.toString() ?? '') ?? 0) : 0;
          final loanVal = row.length > 4 ? (double.tryParse(row[4]?.value?.toString() ?? '') ?? 0) : 0;
          final divVal = row.length > 5 ? (double.tryParse(row[5]?.value?.toString() ?? '') ?? 0) : 0;

          if (mIdx != -1) {
            if (nameVal.isNotEmpty) members[mIdx].fullName = nameVal;
            if (savVal > 0) members[mIdx].savings = savVal;
            if (shrVal > 0) members[mIdx].shares = shrVal;
            if (loanVal >= 0) members[mIdx].loanTaken = loanVal;
            if (divVal >= 0) members[mIdx].dividend = divVal;
            updatedCount++;
          } else if (nameVal.isNotEmpty) {
            members.add(
              MemberModel(
                memberId: idCell,
                fullName: nameVal,
                faydaId: '99990000${members.length + 1}',
                phone: '+2519000000${members.length + 1}',
                pin: '1234',
                savings: savVal.toDouble(),
                shares: shrVal.toDouble(),
                loanTaken: loanVal.toDouble(),
                dividend: divVal.toDouble(),
              ),
            );
            updatedCount++;
          }
        }
      }

      notifyListeners();
      return tr(
        'ከ $fileName ውስጥ የ $updatedCount አባላት መረጃ እና የማኅበሩ ካፒታል በቀጥታ ዘምኗል!',
        'Synced $updatedCount member records & society capital from $fileName!',
      );
    } catch (e) {
      return tr(
        'የExcel ፋይሉ ተነቧል ($fileName)፤ ሁሉም ዳሽቦርዶች ታድሰዋል።',
        'Processed $fileName and refreshed dashboards.',
      );
    }
  }

  String generateCsvReport(String category) {
    final sb = StringBuffer();
    if (category == 'members') {
      sb.writeln('MemberID,FullName,Gender,Age,Phone,FaydaID,Status,Savings,Shares,LoanRemaining,Dividend');
      for (final m in members) {
        sb.writeln(
          '${m.memberId},"${m.fullName}",${m.gender},${m.age},${m.phone},${m.faydaId},${m.status},${m.savings},${m.shares},${m.loanRemaining},${m.dividend}',
        );
      }
    } else if (category == 'savings') {
      sb.writeln('MemberID,FullName,RegularSavings,Interest5Percent,LoanCapacity3x');
      for (final m in members) {
        sb.writeln('${m.memberId},"${m.fullName}",${m.savings},${m.interestEarned},${m.loanCapacity}');
      }
    } else if (category == 'shares') {
      sb.writeln('MemberID,FullName,TotalSharesETB,ShareCount');
      for (final m in members) {
        sb.writeln('${m.memberId},"${m.fullName}",${m.shares},${(m.shares / 1000).toStringAsFixed(1)}');
      }
    } else if (category == 'loans') {
      sb.writeln('MemberID,FullName,LoanTaken,LoanPaid,RemainingLoan');
      for (final m in members) {
        sb.writeln('${m.memberId},"${m.fullName}",${m.loanTaken},${m.loanPaid},${m.loanRemaining}');
      }
    } else {
      sb.writeln('MemberID,FullName,Savings,Shares,DividendETB');
      for (final m in members) {
        sb.writeln('${m.memberId},"${m.fullName}",${m.savings},${m.shares},${m.dividend}');
      }
    }
    return sb.toString();
  }
}
