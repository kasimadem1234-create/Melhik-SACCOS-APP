import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:excel/excel.dart' as xl;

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

  // Beneficiary / Kin Info
  String kinName;
  String kinRel;
  String kinDob;
  int kinAge;
  String kinGender;
  String kinFaydaId;
  String kinFaydaFrontPhoto;
  String kinFaydaBackPhoto;
  String kinPhone;

  // Financial Info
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

  double get loanRemaining => (loanTaken - loanPaid) < 0 ? 0 : (loanTaken - loanPaid);
  double get remainingLoan => loanRemaining;
  double get loanCapacity => savings * 3.0;
  double get maxLoanLimit => savings * 3.0;
}

class PaymentReceipt {
  String id;
  String memberId;
  String memberName;
  String type;
  double amount;
  String receiptNumber;
  String paymentDate;
  String photoPath;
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

class TransactionModel {
  String id;
  String memberId;
  String memberName;
  String type;
  double amount;
  String date;
  String status;
  String receiptNo;

  TransactionModel({
    required this.id,
    required this.memberId,
    required this.memberName,
    required this.type,
    required this.amount,
    required this.date,
    this.status = 'Approved',
    this.receiptNo = '',
  });
}

class LoanRequestModel {
  String id;
  String memberId;
  String memberName;
  double amount;
  int durationMonths;
  String purpose;
  String collateralType;
  String guarantorMemberId;
  String guarantorName;
  String guarantorStatus; // Pending, Approved, Rejected
  String status; // Pending, Approved, Rejected
  String date;

  LoanRequestModel({
    required this.id,
    required this.memberId,
    required this.memberName,
    required this.amount,
    required this.durationMonths,
    this.purpose = '',
    required this.collateralType,
    this.guarantorMemberId = '',
    this.guarantorName = '',
    this.guarantorStatus = 'Approved',
    this.status = 'Pending',
    required this.date,
  });

  double get principal => amount;
  int get months => durationMonths;
}

typedef LoanRequest = LoanRequestModel;

class SocietyExpense {
  String id;
  String reason;
  double amount;
  String date;

  SocietyExpense({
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

  MemberModel? get currentUser => currentMember;

  final List<MemberModel> members = [];
  final List<PaymentReceipt> receipts = [];
  final List<TransactionModel> transactions = [];
  final List<LoanRequestModel> loanRequests = [];
  final List<SocietyExpense> expenses = [];
  final List<Map<String, String>> announcements = [];
  final Map<String, String> uploadedPdfs = {};

  List<LoanRequestModel> get loans => loanRequests;

  void _seedInitialData() {
    if (members.isNotEmpty) return;

    members.add(
      MemberModel(
        memberId: 'MLK/ADM/00001',
        fullName: 'አስተዳዳሪ (Admin)',
        dob: '01/Jan/1988',
        age: 38,
        gender: 'ወንድ',
        faydaId: '1000200030004001',
        phone: '+251920714309',
        address: 'አዲስ አበባ፣ ቦሌ ክ/ከተማ',
        jobSector: 'የማኅበሩ አስተዳደር',
        pin: '1234',
        isAdmin: true,
        kinName: 'መልሕቅ ኅብረት ሥራ ማኅበር',
        kinRel: 'ተቋም',
        savings: 25000,
        shares: 15000,
        monthlyPlan: 2000,
        dividend: 1850,
      ),
    );

    members.add(
      MemberModel(
        memberId: 'MLK/SAV/00001',
        fullName: 'አበበ ከበደ ሞላ',
        dob: '15/Mar/1992',
        age: 34,
        gender: 'ወንድ',
        faydaId: '4589123498765432',
        phone: '+251911223344',
        address: 'አዲስ አበባ፣ የካ ክ/ከተማ',
        jobSector: 'የግል ሥራ',
        pin: '1111',
        kinName: 'ትግስት ከበደ ሞላ',
        kinRel: 'እህት',
        kinFaydaId: '7890123456789012',
        kinPhone: '+251922334455',
        savings: 18000,
        shares: 10000,
        monthlyPlan: 1500,
        loanTaken: 10000,
        loanPaid: 4000,
        dividend: 1200,
      ),
    );

    members.add(
      MemberModel(
        memberId: 'MLK/SAV/00002',
        fullName: 'ሰላማዊት ታደሰ ገብሬ',
        dob: '10/Aug/1994',
        age: 32,
        gender: 'ሴት',
        faydaId: '3210987654321098',
        phone: '+251912720531',
        address: 'አዲስ አበባ፣ ንፋስ ስልክ ላፍቶ',
        jobSector: 'የመንግሥት ሠራተኛ',
        pin: '2222',
        kinName: 'ዳዊት ታደሰ ገብሬ',
        kinRel: 'ወንድም',
        kinFaydaId: '6543210987654321',
        kinPhone: '+251933445566',
        savings: 30000,
        shares: 20000,
        monthlyPlan: 2500,
        dividend: 2400,
      ),
    );

    transactions.add(
      TransactionModel(
        id: 'TX-1001',
        memberId: 'MLK/SAV/00001',
        memberName: 'አበበ ከበደ ሞላ',
        type: 'ወርሐዊ ቁጠባ (Savings)',
        amount: 1500,
        date: '2026-11-28',
        status: 'Approved',
        receiptNo: 'FT26332901',
      ),
    );

    announcements.add({
      'title': 'እንኳን ወደ መልሕቅ የገንዘብ ቁጠባና ብድር ኅብረት ሥራ ማኅበር በደህና መጡ!',
      'message': 'ወርሐዊ ቁጠባዎን ከ500 ብር ጀምሮ ያለ ገደብ በመቆጠብ የነገ ዕረፍትዎን ዛሬ ይገንቡ።',
      'date': '2026-12-01',
    });
  }

  String tr(String am, String en) => isAmharic ? am : en;

  String formatAmount(double val) {
    if (hideBalances) return '****';
    final intPart = val.round().toString();
    final reg = RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))');
    return '${intPart.replaceAllMapped(reg, (m) => '${m[1]},')} ETB';
  }

  String formatMoney(double val) => formatAmount(val);

  void toggleLanguage() {
    isAmharic = !isAmharic;
    notifyListeners();
  }

  void toggleHideBalances() {
    hideBalances = !hideBalances;
    notifyListeners();
  }

  bool login(String identifier, String pin) {
    final cleanId = identifier.trim().toLowerCase();
    for (final m in members) {
      if ((m.phone.toLowerCase() == cleanId ||
              m.memberId.toLowerCase() == cleanId ||
              m.phone.endsWith(cleanId) && cleanId.length >= 9) &&
          m.pin == pin.trim()) {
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

  void registerMember(MemberModel member) {
    members.add(member);
    currentMember = member;
    notifyListeners();
  }

  void updateMemberByAdmin(MemberModel updated) {
    final idx = members.indexWhere((m) => m.memberId == updated.memberId);
    if (idx != -1) {
      members[idx] = updated;
      if (currentMember?.memberId == updated.memberId) {
        currentMember = updated;
      }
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

  void changePin(String newPin) {
    if (currentMember != null) {
      currentMember!.pin = newPin;
      notifyListeners();
    }
  }

  List<TransactionModel> memberTransactions(String memberId) {
    return transactions.where((t) => t.memberId == memberId).toList();
  }

  void submitReceipt(PaymentReceipt receipt) {
    receipts.insert(0, receipt);
    transactions.insert(
      0,
      TransactionModel(
        id: receipt.id,
        memberId: receipt.memberId,
        memberName: receipt.memberName,
        type: receipt.type,
        amount: receipt.amount,
        date: receipt.paymentDate,
        status: receipt.status,
        receiptNo: receipt.receiptNumber,
      ),
    );
    if (receipt.status == 'Approved') {
      _applyPaymentToMember(receipt);
    }
    notifyListeners();
  }

  void approveReceipt(String receiptId) {
    final idx = receipts.indexWhere((r) => r.id == receiptId);
    if (idx != -1 && receipts[idx].status != 'Approved') {
      receipts[idx].status = 'Approved';
      _applyPaymentToMember(receipts[idx]);
      final txIdx = transactions.indexWhere((t) => t.id == receiptId);
      if (txIdx != -1) transactions[txIdx].status = 'Approved';
      notifyListeners();
    }
  }

  void rejectReceipt(String receiptId) {
    final idx = receipts.indexWhere((r) => r.id == receiptId);
    if (idx != -1) {
      receipts[idx].status = 'Rejected';
      final txIdx = transactions.indexWhere((t) => t.id == receiptId);
      if (txIdx != -1) transactions[txIdx].status = 'Rejected';
      notifyListeners();
    }
  }

  void _applyPaymentToMember(PaymentReceipt r) {
    final mIdx = members.indexWhere((m) => m.memberId == r.memberId);
    if (mIdx == -1) return;
    final m = members[mIdx];
    final t = r.type.toLowerCase();
    if (t.contains('saving') || t.contains('ቁጠባ')) {
      m.savings += r.amount;
    } else if (t.contains('share') || t.contains('ሼር') || t.contains('ዕጣ')) {
      m.shares += r.amount;
    } else if (t.contains('loan') || t.contains('ብድር')) {
      m.loanPaid += r.amount;
    }
  }

  void submitLoanRequest(LoanRequestModel req) {
    loanRequests.insert(0, req);
    notifyListeners();
  }

  void respondToGuarantorRequest(String loanId, bool accept) {
    final idx = loanRequests.indexWhere((l) => l.id == loanId);
    if (idx != -1) {
      loanRequests[idx].guarantorStatus = accept ? 'Approved' : 'Rejected';
      if (!accept) {
        loanRequests[idx].status = 'Rejected';
      }
      notifyListeners();
    }
  }

  void approveLoan(String loanId) {
    final idx = loanRequests.indexWhere((l) => l.id == loanId);
    if (idx != -1 && loanRequests[idx].status != 'Approved') {
      loanRequests[idx].status = 'Approved';
      final mIdx = members.indexWhere((m) => m.memberId == loanRequests[idx].memberId);
      if (mIdx != -1) {
        members[mIdx].loanTaken += loanRequests[idx].amount;
      }
      notifyListeners();
    }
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
      SocietyExpense(
        id: 'EXP-${DateTime.now().millisecondsSinceEpoch}',
        reason: reason,
        amount: amount,
        date: DateTime.now().toString().split(' ').first,
      ),
    );
    notifyListeners();
  }

  void postAnnouncement(String title, String message) {
    announcements.insert(0, {
      'title': title,
      'message': message,
      'date': DateTime.now().toString().split(' ').first,
    });
    notifyListeners();
  }

  void uploadPdfDocument(String key, String fileName) {
    uploadedPdfs[key] = fileName;
    notifyListeners();
  }

  // Totals
  int get activeMemberCount => members.where((m) => m.status == 'Active').length;
  double get totalSavings => members.fold(0.0, (sum, m) => sum + m.savings);
  double get totalShares => members.fold(0.0, (sum, m) => sum + m.shares);
  double get totalLoanDisbursed => members.fold(0.0, (sum, m) => sum + m.loanRemaining);
  double get totalServiceFees => activeMemberCount * 30.0 * 6;
  double get totalSocietyExpenses => expenses.fold(0.0, (sum, e) => sum + e.amount);
  double get totalSocietyCapital =>
      (totalSavings + totalShares + totalServiceFees) - totalSocietyExpenses;

  // Excel (.xlsx / .xlsm) Import & Auto-Sync
  String importExcelAndSync(Uint8List bytes) {
    try {
      final excel = xl.Excel.decodeBytes(bytes);
      int updatedCount = 0;
      for (final table in excel.tables.keys) {
        final sheet = excel.tables[table];
        if (sheet == null || sheet.rows.length < 2) continue;
        for (int r = 1; r < sheet.rows.length; r++) {
          final row = sheet.rows[r];
          if (row.isEmpty) continue;
          final idVal = row[0]?.value?.toString().trim() ?? '';
          if (idVal.isEmpty) continue;
          final mIdx = members.indexWhere(
            (m) => m.memberId.toLowerCase() == idVal.toLowerCase() || m.phone == idVal,
          );
          if (mIdx != -1) {
            if (row.length > 2 && row[2]?.value != null) {
              final sav = double.tryParse(row[2]!.value.toString());
              if (sav != null) members[mIdx].savings = sav;
            }
            if (row.length > 3 && row[3]?.value != null) {
              final shr = double.tryParse(row[3]!.value.toString());
              if (shr != null) members[mIdx].shares = shr;
            }
            if (row.length > 4 && row[4]?.value != null) {
              final ln = double.tryParse(row[4]!.value.toString());
              if (ln != null) members[mIdx].loanTaken = ln;
            }
            if (row.length > 5 && row[5]?.value != null) {
              final div = double.tryParse(row[5]!.value.toString());
              if (div != null) members[mIdx].dividend = div;
            }
            updatedCount++;
          }
        }
      }
      notifyListeners();
      return tr(
        'የExcel መረጃ በተሳካ ሁኔታ ተጭኗል! ($updatedCount አባላት እና አጠቃላይ ካፒታል ተዘምነዋል)',
        'Excel synced successfully! ($updatedCount members & society capital updated)',
      );
    } catch (e) {
      return tr('ፋይሉን በማንበብ ላይ ስህተት ተፈጥሯል: $e', 'Error reading Excel file: $e');
    }
  }

  String generateCsvReport(String type) {
    final sb = StringBuffer();
    sb.writeln('Member ID,Full Name,Phone,Savings,Shares,Loan Remaining,Dividend,Status');
    for (final m in members) {
      sb.writeln(
        '${m.memberId},"${m.fullName}",${m.phone},${m.savings},${m.shares},${m.loanRemaining},${m.dividend},${m.status}',
      );
    }
    return sb.toString();
  }
}
