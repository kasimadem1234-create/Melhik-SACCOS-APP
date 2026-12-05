import 'dart:convert';
import 'dart:math';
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
  String faydaFrontPath;
  String faydaBackPath;
  String phone;
  String address;
  String jobSector;
  String passportPhoto;
  bool faydaVerified;
  String pin;
  String status; // 'Active', 'Pending'
  bool isAdmin;

  // Beneficiary / Kin info
  String kinName;
  String kinRel;
  String kinDob;
  int kinAge;
  String kinGender;
  String kinFaydaId;
  String kinFaydaFrontPath;
  String kinFaydaBackPath;
  String kinPhone;

  // Financial balances
  double savings;
  double shares;
  double monthlyPlan;
  double dividend;
  double loanTaken;
  double loanPaid;

  MemberModel({
    required this.memberId,
    required this.fullName,
    required this.dob,
    required this.age,
    required this.gender,
    this.nationality = 'ኢትዮጵያዊ (Ethiopian)',
    required this.faydaId,
    this.faydaFrontPath = '',
    this.faydaBackPath = '',
    required this.phone,
    required this.address,
    this.jobSector = 'የግል ሥራ',
    this.passportPhoto = '',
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
    this.kinFaydaFrontPath = '',
    this.kinFaydaBackPath = '',
    required this.kinPhone,
    this.savings = 0,
    this.shares = 0,
    this.monthlyPlan = 500,
    this.dividend = 0,
    this.loanTaken = 0,
    this.loanPaid = 0,
  });

  double get savingsInterest5Percent => savings * 0.05;
  double get loanCapacity3x => savings * 3.0;
  double get remainingLoan => max(0.0, loanTaken - loanPaid);
  double get remainingLoanWithInterest12 => remainingLoan * 1.12;
  double get guarantorAvailableCapacity => max(0.0, (savings + shares) - (remainingLoan * 0.5));
}

class PaymentReceipt {
  String id;
  String memberId;
  String memberName;
  String type; // 'Savings', 'Shares', 'Registration', 'Loan Repayment', 'Initial Registration'
  double amount;
  String receiptNumber;
  String paymentDate;
  String photoPath;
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

class LoanRequestModel {
  String id;
  String memberId;
  String memberName;
  double amount;
  int durationMonths;
  double monthlyInstallment;
  double totalInterest;
  double totalRepayment;
  String collateralType; // 'Member Guarantor', 'Property/Asset'
  String? guarantorId;
  String? guarantorName;
  String guarantorStatus; // 'NotRequired', 'Pending', 'Approved', 'Rejected'
  String status; // 'PendingGuarantor', 'PendingAdmin', 'Approved', 'Rejected'
  String requestDate;

  LoanRequestModel({
    required this.id,
    required this.memberId,
    required this.memberName,
    required this.amount,
    required this.durationMonths,
    required this.monthlyInstallment,
    required this.totalInterest,
    required this.totalRepayment,
    required this.collateralType,
    this.guarantorId,
    this.guarantorName,
    this.guarantorStatus = 'NotRequired',
    this.status = 'PendingAdmin',
    required this.requestDate,
  });
}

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
  bool hideBalance = false;
  MemberModel? currentUser;

  final List<MemberModel> members = [];
  final List<PaymentReceipt> receipts = [];
  final List<LoanRequestModel> loans = [];
  final List<SocietyExpense> expenses = [];
  final List<String> announcements = [
    'መልሕቅ የገንዘብ ቁጠባና ብድር ኅብረት ሥራ ማኅበር — ወርሐዊ ቁጠባዎን በወቅቱ በመፈጸም የብድር አቅምዎን ያሳድጉ!',
  ];

  // Key: 'bylaw', 'policy1', 'policy2', 'policy3' -> Value: file path or file name
  final Map<String, String> uploadedPdfs = {};

  void _seedInitialData() {
    members.addAll([
      MemberModel(
        memberId: 'MLK/SAV/00001',
        fullName: 'አስተዳዳሪ (Admin Melhik)',
        dob: '10/May/1988',
        age: 38,
        gender: 'ወንድ',
        faydaId: '1000200030004001',
        phone: '0920714309',
        address: 'አዲስ አበባ፣ ቦሌ ክ/ከተማ',
        jobSector: 'የማኅበሩ ሥራ አስኪያጅ',
        pin: '1234',
        status: 'Active',
        isAdmin: true,
        kinName: 'ሳራ ተስፋዬ',
        kinRel: 'ባለቤት',
        kinFaydaId: '1000200030004002',
        kinPhone: '0911223344',
        savings: 45000,
        shares: 20000,
        monthlyPlan: 2000,
        dividend: 3200,
        loanTaken: 0,
        loanPaid: 0,
      ),
      MemberModel(
        memberId: 'MLK/SAV/00002',
        fullName: 'አበበ ከበደ ሞላ',
        dob: '15/Mar/1992',
        age: 34,
        gender: 'ወንድ',
        faydaId: '2000300040005001',
        phone: '0912720531',
        address: 'አዲስ አበባ፣ የካ ክ/ከተማ',
        jobSector: 'ነጋዴ',
        pin: '1111',
        status: 'Active',
        isAdmin: false,
        kinName: 'ትግስት ከበደ ሞላ',
        kinRel: 'እህት',
        kinFaydaId: '2000300040005002',
        kinPhone: '0911556677',
        savings: 18000,
        shares: 10000,
        monthlyPlan: 1500,
        dividend: 1450,
        loanTaken: 15000,
        loanPaid: 5000,
      ),
      MemberModel(
        memberId: 'MLK/SAV/00003',
        fullName: 'መቅደስ ታደሰ ዓለሙ',
        dob: '22/Aug/1995',
        age: 31,
        gender: 'ሴት',
        faydaId: '3000400050006001',
        phone: '0911000003',
        address: 'አዲስ አበባ፣ ንፋስ ስልክ ላፍቶ',
        jobSector: 'የመንግሥት ሠራተኛ',
        pin: '2222',
        status: 'Active',
        isAdmin: false,
        kinName: 'ዳዊት ታደሰ ዓለሙ',
        kinRel: 'ወንድም',
        kinFaydaId: '3000400050006002',
        kinPhone: '0911889900',
        savings: 30000,
        shares: 15000,
        monthlyPlan: 2500,
        dividend: 2400,
        loanTaken: 0,
        loanPaid: 0,
      ),
    ]);

    receipts.addAll([
      PaymentReceipt(
        id: 'REC-1001',
        memberId: 'MLK/SAV/00002',
        memberName: 'አበበ ከበደ ሞላ',
        type: 'Savings',
        amount: 3000,
        receiptNumber: 'CBE-99887766',
        paymentDate: '2026-11-28',
        status: 'Approved',
      ),
      PaymentReceipt(
        id: 'REC-1002',
        memberId: 'MLK/SAV/00003',
        memberName: 'መቅደስ ታደሰ ዓለሙ',
        type: 'Shares',
        amount: 5000,
        receiptNumber: 'TELE-55443322',
        paymentDate: '2026-12-02',
        status: 'Pending',
      ),
    ]);

    expenses.add(
      SocietyExpense(
        id: 'EXP-1',
        reason: 'የቢሮ ጽሕፈት መሣሪያዎች እና ህትመት',
        amount: 1200,
        date: '2026-11-15',
      ),
    );
  }

  String tr(String am, String en) => isAmharic ? am : en;

  void toggleLanguage() {
    isAmharic = !isAmharic;
    notifyListeners();
  }

  void toggleHideBalance() {
    hideBalance = !hideBalance;
    notifyListeners();
  }

  String formatMoney(double val) {
    if (hideBalance) return '****';
    return '${val.toStringAsFixed(2)} ETB';
  }

  bool login(String identifier, String pin) {
    final cleanId = identifier.trim().toLowerCase();
    final cleanPin = pin.trim();
    for (final m in members) {
      if ((m.phone.toLowerCase() == cleanId ||
              m.memberId.toLowerCase() == cleanId) &&
          m.pin == cleanPin) {
        currentUser = m;
        notifyListeners();
        return true;
      }
    }
    return false;
  }

  void logout() {
    currentUser = null;
    notifyListeners();
  }

  void changeCurrentUserPin(String newPin) {
    if (currentUser != null && newPin.length == 4) {
      currentUser!.pin = newPin;
      notifyListeners();
    }
  }

  void registerMember(MemberModel newMember) {
    members.add(newMember);
    currentUser = newMember;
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
    required double savings,
    required double shares,
    required double dividend,
    required double loanTaken,
    required double loanPaid,
    required String pin,
    required String status,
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
      m.savings = savings;
      m.shares = shares;
      m.dividend = dividend;
      m.loanTaken = loanTaken;
      m.loanPaid = loanPaid;
      m.pin = pin;
      m.status = status;
      m.kinName = kinName;
      m.kinRel = kinRel;
      m.kinPhone = kinPhone;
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
    final receipt = receipts[rIdx];
    if (receipt.status == 'Approved') return;

    receipt.status = 'Approved';

    final mIdx = members.indexWhere((m) => m.memberId == receipt.memberId);
    if (mIdx != -1) {
      final member = members[mIdx];
      if (receipt.type == 'Savings') {
        member.savings += receipt.amount;
      } else if (receipt.type == 'Shares') {
        member.shares += receipt.amount;
      } else if (receipt.type == 'Loan Repayment') {
        member.loanPaid += receipt.amount;
      } else if (receipt.type == 'Initial Registration') {
        member.status = 'Active';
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

  void submitLoanRequest(LoanRequestModel request) {
    loans.insert(0, request);
    notifyListeners();
  }

  void respondToGuarantorRequest(String loanId, bool accept) {
    final idx = loans.indexWhere((l) => l.id == loanId);
    if (idx == -1) return;
    if (accept) {
      loans[idx].guarantorStatus = 'Approved';
      loans[idx].status = 'PendingAdmin';
    } else {
      loans[idx].guarantorStatus = 'Rejected';
      loans[idx].status = 'Rejected';
    }
    notifyListeners();
  }

  void approveLoan(String loanId) {
    final idx = loans.indexWhere((l) => l.id == loanId);
    if (idx == -1) return;
    final loan = loans[idx];
    if (loan.status == 'Approved') return;

    loan.status = 'Approved';
    final mIdx = members.indexWhere((m) => m.memberId == loan.memberId);
    if (mIdx != -1) {
      members[mIdx].loanTaken += loan.amount;
    }
    notifyListeners();
  }

  void rejectLoan(String loanId) {
    final idx = loans.indexWhere((l) => l.id == loanId);
    if (idx != -1) {
      loans[idx].status = 'Rejected';
      notifyListeners();
    }
  }

  void recordSocietyExpense(String reason, double amount) {
    if (reason.trim().isEmpty || amount <= 0) return;
    expenses.insert(
      0,
      SocietyExpense(
        id: 'EXP-${DateTime.now().millisecondsSinceEpoch}',
        reason: reason.trim(),
        amount: amount,
        date: DateTime.now().toString().split(' ').first,
      ),
    );
    notifyListeners();
  }

  void postAnnouncement(String text) {
    if (text.trim().isEmpty) return;
    announcements.insert(0, text.trim());
    notifyListeners();
  }

  void uploadPdfDocument(String key, String pathOrName) {
    uploadedPdfs[key] = pathOrName;
    notifyListeners();
  }

  // Society Capital & Totals Getters (All exact names used across tabs)
  int get activeMembersCount => members.where((m) => m.status == 'Active').length;
  double get totalSocietySavings => members.fold(0.0, (sum, m) => sum + m.savings);
  double get totalSocietyShares => members.fold(0.0, (sum, m) => sum + m.shares);
  double get totalOperationalIncome => activeMembersCount * 30.0 + (activeMembersCount * 1000.0);
  double get totalDisbursedLoans => members.fold(0.0, (sum, m) => sum + m.remainingLoan);
  double get totalSocietyExpenses => expenses.fold(0.0, (sum, e) => sum + e.amount);
  double get totalExpenses => totalSocietyExpenses;
  double get totalNetSocietyCapital =>
      (totalSocietySavings + totalSocietyShares + totalOperationalIncome) - totalSocietyExpenses;
  double get netSocietyCapital => totalNetSocietyCapital;

  // Excel (.xlsx / .xlsm) Import & Auto-Sync across all members and society totals
  int importExcelAndSync(List<int> bytes) {
    final excel = Excel.decodeBytes(bytes);
    int updatedCount = 0;

    for (final table in excel.tables.keys) {
      final sheet = excel.tables[table];
      if (sheet == null || sheet.rows.length < 2) continue;

      for (int r = 1; r < sheet.rows.length; r++) {
        final row = sheet.rows[r];
        if (row.isEmpty || row[0]?.value == null) continue;

        final idCell = row[0]!.value.toString().trim();
        final nameCell = row.length > 1 && row[1]?.value != null
            ? row[1]!.value.toString().trim()
            : '';
        final savingsVal = row.length > 2 && row[2]?.value != null
            ? double.tryParse(row[2]!.value.toString().trim())
            : null;
        final sharesVal = row.length > 3 && row[3]?.value != null
            ? double.tryParse(row[3]!.value.toString().trim())
            : null;
        final loanTakenVal = row.length > 4 && row[4]?.value != null
            ? double.tryParse(row[4]!.value.toString().trim())
            : null;
        final loanPaidVal = row.length > 5 && row[5]?.value != null
            ? double.tryParse(row[5]!.value.toString().trim())
            : null;
        final dividendVal = row.length > 6 && row[6]?.value != null
            ? double.tryParse(row[6]!.value.toString().trim())
            : null;

        final mIdx = members.indexWhere(
          (m) => m.memberId.toLowerCase() == idCell.toLowerCase() || m.phone == idCell,
        );

        if (mIdx != -1) {
          final m = members[mIdx];
          if (nameCell.isNotEmpty) m.fullName = nameCell;
          if (savingsVal != null) m.savings = savingsVal;
          if (sharesVal != null) m.shares = sharesVal;
          if (loanTakenVal != null) m.loanTaken = loanTakenVal;
          if (loanPaidVal != null) m.loanPaid = loanPaidVal;
          if (dividendVal != null) m.dividend = dividendVal;
          updatedCount++;
        } else if (idCell.isNotEmpty && nameCell.isNotEmpty) {
          members.add(
            MemberModel(
              memberId: idCell,
              fullName: nameCell,
              dob: '01/Jan/1995',
              age: 31,
              gender: 'ወንድ',
              faydaId: '9000000000000000',
              phone: '0900000000',
              address: 'አዲስ አበባ',
              pin: '1234',
              status: 'Active',
              kinName: 'ወራሽ',
              kinRel: 'ቤተሰብ',
              kinFaydaId: '9000000000000001',
              kinPhone: '0900000001',
              savings: savingsVal ?? 0,
              shares: sharesVal ?? 0,
              loanTaken: loanTakenVal ?? 0,
              loanPaid: loanPaidVal ?? 0,
              dividend: dividendVal ?? 0,
            ),
          );
          updatedCount++;
        }
      }
    }

    if (updatedCount > 0) {
      notifyListeners();
    }
    return updatedCount;
  }

  String generateCsvReport(String category) {
    final sb = StringBuffer();
    if (category == 'members') {
      sb.writeln('Member ID,Full Name,Gender,Age,Phone,Address,Status,Kin Name,Kin Phone');
      for (final m in members) {
        sb.writeln(
            '"${m.memberId}","${m.fullName}","${m.gender}",${m.age},"${m.phone}","${m.address}","${m.status}","${m.kinName}","${m.kinPhone}"');
      }
    } else if (category == 'savings') {
      sb.writeln('Member ID,Full Name,Total Savings,5% Interest,Loan Capacity (3x)');
      for (final m in members) {
        sb.writeln(
            '"${m.memberId}","${m.fullName}",${m.savings},${m.savingsInterest5Percent},${m.loanCapacity3x}');
      }
    } else if (category == 'shares') {
      sb.writeln('Member ID,Full Name,Total Shares,Share Count (1000 ETB)');
      for (final m in members) {
        sb.writeln('"${m.memberId}","${m.fullName}",${m.shares},${(m.shares / 1000).floor()}');
      }
    } else if (category == 'loans') {
      sb.writeln('Member ID,Full Name,Loan Taken,Loan Paid,Remaining Loan');
      for (final m in members) {
        sb.writeln('"${m.memberId}","${m.fullName}",${m.loanTaken},${m.loanPaid},${m.remainingLoan}');
      }
    } else {
      sb.writeln('Member ID,Full Name,Savings,Shares,Dividend');
      for (final m in members) {
        sb.writeln('"${m.memberId}","${m.fullName}",${m.savings},${m.shares},${m.dividend}');
      }
    }
    return sb.toString();
  }
}
