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
  String status; // 'Active', 'Pending', 'Suspended'

  // Beneficiary (Kin)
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

  MemberModel({
    required this.memberId,
    required this.fullName,
    required this.dob,
    required this.age,
    required this.gender,
    required this.nationality,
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
    required this.kinDob,
    required this.kinAge,
    required this.kinGender,
    required this.kinFaydaId,
    required this.kinPhone,
    this.kinFaydaFrontPhoto = '',
    this.kinFaydaBackPhoto = '',
    this.savings = 0,
    this.shares = 0,
    this.monthlyPlan = 500,
    this.dividend = 0,
  });

  double get savingsInterest => savings * 0.05;
  double get loanCapacity => savings * 3.0;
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

class LoanModel {
  String id;
  String memberId;
  String memberName;
  double principal;
  int months;
  double annualRate;
  String collateralType; // 'Member Guarantor', 'Property / Asset', 'Savings Backed'
  String guarantorId;
  String guarantorName;
  String guarantorStatus; // 'Not Required', 'Pending Guarantor', 'Guarantor Approved', 'Guarantor Rejected'
  String status; // 'Pending Guarantor', 'Pending Admin', 'Active', 'Rejected', 'Paid'
  double amountPaid;
  String requestDate;

  LoanModel({
    required this.id,
    required this.memberId,
    required this.memberName,
    required this.principal,
    required this.months,
    this.annualRate = 0.12,
    required this.collateralType,
    this.guarantorId = '',
    this.guarantorName = '',
    this.guarantorStatus = 'Not Required',
    this.status = 'Pending Admin',
    this.amountPaid = 0,
    required this.requestDate,
  });

  double get totalInterest {
    // Declining balance 12% annual (1% per month)
    if (months <= 0) return 0;
    double monthlyRate = annualRate / 12.0;
    return principal * monthlyRate * (months + 1) / 2.0;
  }

  double get totalPayable => principal + totalInterest;
  double get monthlyInstallment => months > 0 ? totalPayable / months : 0;
  double get remainingBalance => (totalPayable - amountPaid).clamp(0, double.infinity);
}

class ExpenseRecord {
  String id;
  String reason;
  double amount;
  String date;

  ExpenseRecord({
    required this.id,
    required this.reason,
    required this.amount,
    required this.date,
  });
}

class UploadedPdfDoc {
  String key;
  String titleAm;
  String titleEn;
  String fileName;
  String uploadedDate;
  String summaryText;

  UploadedPdfDoc({
    required this.key,
    required this.titleAm,
    required this.titleEn,
    required this.fileName,
    required this.uploadedDate,
    required this.summaryText,
  });
}

class AppStore extends ChangeNotifier {
  AppStore._internal() {
    _seedInitialData();
  }
  static final AppStore instance = AppStore._internal();

  bool isAmharic = true;
  bool hideBalances = false;
  bool isAdmin = false;
  MemberModel? currentMember;

  final List<MemberModel> members = [];
  final List<PaymentReceipt> receipts = [];
  final List<LoanModel> loans = [];
  final List<ExpenseRecord> expenses = [];
  final List<String> announcements = [];
  final Map<String, UploadedPdfDoc> uploadedPdfs = {};

  double registrationFeeIncome = 0;
  double serviceChargeIncome = 0;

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
    if (hideBalances) return '****';
    final intVal = amount.round();
    final str = intVal.toString();
    final reg = RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))');
    final formatted = str.replaceAllMapped(reg, (Match m) => '${m[1]},');
    return '$formatted ETB';
  }

  void _seedInitialData() {
    members.addAll([
      MemberModel(
        memberId: 'MLK/SAV/00001',
        fullName: 'ካሲም አደም ሙሐመድ',
        dob: '12/May/1990',
        age: 36,
        gender: 'ወንድ',
        nationality: 'ኢትዮጵያዊ (Ethiopian)',
        faydaId: '4920184736251904',
        phone: '+251920714309',
        address: 'አዲስ አበባ፣ ቦሌ ክ/ከተማ',
        jobSector: 'የግል ሥራ',
        faydaVerified: true,
        pin: '1234',
        status: 'Active',
        kinName: 'ፋጡማ አደም ሙሐመድ',
        kinRel: 'እህት',
        kinDob: '04/Aug/1995',
        kinAge: 31,
        kinGender: 'ሴት',
        kinFaydaId: '8374629104857261',
        kinPhone: '+251911223344',
        savings: 45000,
        shares: 15000,
        monthlyPlan: 2000,
        dividend: 2250,
      ),
      MemberModel(
        memberId: 'MLK/SAV/00002',
        fullName: 'ኢዮብ ተስፋዬ ገብሬ',
        dob: '20/Sep/1991',
        age: 35,
        gender: 'ወንድ',
        nationality: 'ኢትዮጵያዊ (Ethiopian)',
        faydaId: '7182930485761234',
        phone: '+251912720531',
        address: 'አዲስ አበባ፣ የካ ክ/ከተማ',
        jobSector: 'የመንግሥት ሠራተኛ',
        faydaVerified: true,
        pin: '1234',
        status: 'Active',
        kinName: 'ሰላም ተስፋዬ ገብሬ',
        kinRel: 'እህት',
        kinDob: '11/Nov/1996',
        kinAge: 30,
        kinGender: 'ሴት',
        kinFaydaId: '6543219876543210',
        kinPhone: '+251922334455',
        savings: 30000,
        shares: 10000,
        monthlyPlan: 1500,
        dividend: 1500,
      ),
      MemberModel(
        memberId: 'MLK/SAV/00003',
        fullName: 'ብርሃን አበበ ታደሰ',
        dob: '05/Feb/1994',
        age: 32,
        gender: 'ሴት',
        nationality: 'ኢትዮጵያዊ (Ethiopian)',
        faydaId: '9081726354918273',
        phone: '+251911001122',
        address: 'አዲስ አበባ፣ ለሚ ኩራ ክ/ከተማ',
        jobSector: 'ነጋዴ',
        faydaVerified: true,
        pin: '1234',
        status: 'Active',
        kinName: 'ዳዊት አበበ ታደሰ',
        kinRel: 'ወንድም',
        kinDob: '18/Jun/1997',
        kinAge: 29,
        kinGender: 'ወንድ',
        kinFaydaId: '1122334455667788',
        kinPhone: '+251933445566',
        savings: 20000,
        shares: 8000,
        monthlyPlan: 1000,
        dividend: 950,
      ),
    ]);

    registrationFeeIncome = 3000;
    serviceChargeIncome = 540;

    receipts.addAll([
      PaymentReceipt(
        id: 'REC-1001',
        memberId: 'MLK/SAV/00001',
        memberName: 'ካሲም አደም ሙሐመድ',
        type: 'Savings',
        amount: 5000,
        receiptNumber: 'FT263398120',
        paymentDate: '2026-12-01',
        status: 'Approved',
      ),
      PaymentReceipt(
        id: 'REC-1002',
        memberId: 'MLK/SAV/00001',
        memberName: 'ካሲም አደም ሙሐመድ',
        type: 'Shares',
        amount: 5000,
        receiptNumber: 'FT263398121',
        paymentDate: '2026-12-01',
        status: 'Approved',
      ),
    ]);

    announcements.add(
      'የመልሕቅ ገንዘብ ቁጠባና ብድር ኅብረት ሥራ ማኅበር ጠቅላላ ጉባኤ በቅርቡ ይካሄዳል። ወርሐዊ ቁጠባዎን በወቅቱ ይፈጽሙ!',
    );

    uploadedPdfs['bylaw'] = UploadedPdfDoc(
      key: 'bylaw',
      titleAm: 'የማኅበሩ መተዳደሪያ ደንብ (Bylaw)',
      titleEn: 'Society Bylaw Document',
      fileName: 'Melhik_Bylaw_2026.pdf',
      uploadedDate: '2026-11-15',
      summaryText:
          '1. መመዝገቢያ ክፍያ 1,000 ብር\n2. ዝቅተኛ ዕጣ (ሼር) 1,000 ብር (1 ሼር = 1,000 ብር)\n3. ወርሐዊ መደበኛ ቁጠባ ዝቅተኛው 500 ብር ሆኖ ወደ ላይ ጣሪያ የለውም\n4. ወርሐዊ የሥራ ማስኬጃ 30 ብር\n5. ለብድር 6 ተከታታይ ወር መቆጠብ ያስፈልጋል፤ እስከ 3 እጥፍ ቁጠባ በ12% ዓመታዊ ቀሪ ሒሳብ ወለድ ይሰጣል።',
    );
  }

  // Totals for Society Capital
  double get totalSavings =>
      members.where((m) => m.status == 'Active').fold(0.0, (s, m) => s + m.savings);

  double get totalShares =>
      members.where((m) => m.status == 'Active').fold(0.0, (s, m) => s + m.shares);

  double get totalLoansDisbursed => loans
      .where((l) => l.status == 'Active' || l.status == 'Paid')
      .fold(0.0, (s, l) => s + l.principal);

  double get totalActiveLoanRemaining =>
      loans.where((l) => l.status == 'Active').fold(0.0, (s, l) => s + l.remainingBalance);

  double get totalExpenses => expenses.fold(0.0, (s, e) => s + e.amount);

  double get netSocietyCapital =>
      (totalSavings + totalShares + registrationFeeIncome + serviceChargeIncome) -
      totalExpenses;

  int get activeMemberCount => members.where((m) => m.status == 'Active').length;

  // Auth
  bool login(String identifier, String pin) {
    final clean = identifier.trim();
    if ((clean.toLowerCase() == 'admin' || clean == '0000') && pin == '1234') {
      isAdmin = true;
      currentMember = members.isNotEmpty ? members.first : null;
      notifyListeners();
      return true;
    }

    for (final m in members) {
      if ((m.memberId.toLowerCase() == clean.toLowerCase() ||
              m.phone == clean ||
              m.phone.endsWith(clean)) &&
          m.pin == pin) {
        isAdmin = (m.memberId == 'MLK/SAV/00001');
        currentMember = m;
        notifyListeners();
        return true;
      }
    }
    return false;
  }

  void logout() {
    currentMember = null;
    isAdmin = false;
    notifyListeners();
  }

  // Registration & Member Management
  void registerMember(MemberModel member) {
    members.add(member);
    currentMember = member;
    isAdmin = false;
    registrationFeeIncome += 1000;
    serviceChargeIncome += 30;
    notifyListeners();
  }

  void approveMember(String memberId) {
    final idx = members.indexWhere((m) => m.memberId == memberId);
    if (idx != -1) {
      members[idx].status = 'Active';
      notifyListeners();
    }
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

  void changeCurrentMemberPin(String newPin) {
    if (currentMember != null) {
      currentMember!.pin = newPin;
      notifyListeners();
    }
  }

  // Receipts & Payments
  void submitReceipt(PaymentReceipt receipt) {
    receipts.insert(0, receipt);
    if (receipt.status == 'Approved') {
      _applyReceiptToMember(receipt);
    }
    notifyListeners();
  }

  void approveReceipt(String receiptId) {
    final idx = receipts.indexWhere((r) => r.id == receiptId);
    if (idx != -1 && receipts[idx].status != 'Approved') {
      receipts[idx].status = 'Approved';
      _applyReceiptToMember(receipts[idx]);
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

  void _applyReceiptToMember(PaymentReceipt r) {
    final mIdx = members.indexWhere((m) => m.memberId == r.memberId);
    if (mIdx == -1) return;
    final m = members[mIdx];

    if (r.type == 'Savings') {
      m.savings += r.amount;
      serviceChargeIncome += 30;
    } else if (r.type == 'Shares') {
      m.shares += r.amount;
    } else if (r.type == 'Registration') {
      registrationFeeIncome += r.amount;
    } else if (r.type == 'Loan Repayment') {
      final activeLoans = loans
          .where((l) => l.memberId == m.memberId && l.status == 'Active')
          .toList();
      if (activeLoans.isNotEmpty) {
        activeLoans.first.amountPaid += r.amount;
        if (activeLoans.first.remainingBalance <= 0) {
          activeLoans.first.status = 'Paid';
        }
      }
    }
  }

  // Loans & Guarantor Workflow
  double getGuarantorAvailableCapacity(String guarantorId) {
    final gIdx = members.indexWhere((m) => m.memberId == guarantorId);
    if (gIdx == -1) return 0;
    final g = members[gIdx];
    final totalBacking = g.savings + g.shares;
    final committed = loans
        .where((l) =>
            l.guarantorId == guarantorId &&
            (l.status == 'Active' ||
                l.status == 'Pending Admin' ||
                l.status == 'Pending Guarantor'))
        .fold(0.0, (s, l) => s + l.principal);
    return (totalBacking - committed).clamp(0.0, double.infinity);
  }

  void applyForLoan(LoanModel loan) {
    loans.insert(0, loan);
    notifyListeners();
  }

  void respondToGuarantorRequest(String loanId, bool approved) {
    final idx = loans.indexWhere((l) => l.id == loanId);
    if (idx != -1) {
      if (approved) {
        loans[idx].guarantorStatus = 'Guarantor Approved';
        loans[idx].status = 'Pending Admin';
      } else {
        loans[idx].guarantorStatus = 'Guarantor Rejected';
        loans[idx].status = 'Rejected';
      }
      notifyListeners();
    }
  }

  void approveLoan(String loanId) {
    final idx = loans.indexWhere((l) => l.id == loanId);
    if (idx != -1) {
      loans[idx].status = 'Active';
      notifyListeners();
    }
  }

  void rejectLoan(String loanId) {
    final idx = loans.indexWhere((l) => l.id == loanId);
    if (idx != -1) {
      loans[idx].status = 'Rejected';
      notifyListeners();
    }
  }

  // Member Loan Summaries
  double memberLoanTaken(String memberId) => loans
      .where((l) =>
          l.memberId == memberId && (l.status == 'Active' || l.status == 'Paid'))
      .fold(0.0, (s, l) => s + l.principal);

  double memberLoanPaid(String memberId) => loans
      .where((l) =>
          l.memberId == memberId && (l.status == 'Active' || l.status == 'Paid'))
      .fold(0.0, (s, l) => s + l.amountPaid);

  double memberLoanRemaining(String memberId) => loans
      .where((l) => l.memberId == memberId && l.status == 'Active')
      .fold(0.0, (s, l) => s + l.remainingBalance);

  // Admin Actions: Expenses, Announcements, PDFs, Excel Import/Export
  void recordSocietyExpense(String reason, double amount) {
    if (reason.trim().isEmpty || amount <= 0) return;
    expenses.insert(
      0,
      ExpenseRecord(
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

  void uploadPdfDocument({
    required String key,
    required String titleAm,
    required String titleEn,
    required String fileName,
    String summaryText = '',
  }) {
    uploadedPdfs[key] = UploadedPdfDoc(
      key: key,
      titleAm: titleAm,
      titleEn: titleEn,
      fileName: fileName,
      uploadedDate: DateTime.now().toString().split(' ').first,
      summaryText: summaryText.isEmpty
          ? 'በአድሚን የተጫነ ኦፊሴላዊ ሰነድ ($fileName)'
          : summaryText,
    );
    notifyListeners();
  }

  int importExcelAndSync(Uint8List bytes) {
    int updatedRows = 0;
    try {
      final excel = xl.Excel.decodeBytes(bytes);
      for (final table in excel.tables.keys) {
        final sheet = excel.tables[table];
        if (sheet == null || sheet.rows.length < 2) continue;

        for (int r = 1; r < sheet.rows.length; r++) {
          final row = sheet.rows[r];
          if (row.isEmpty) continue;

          final idCell = row[0]?.value?.toString().trim() ?? '';
          if (idCell.isEmpty) continue;

          final nameCell = row.length > 1 ? (row[1]?.value?.toString().trim() ?? '') : '';
          final savingsCell = row.length > 2
              ? double.tryParse(row[2]?.value?.toString().replaceAll(',', '') ?? '')
              : null;
          final sharesCell = row.length > 3
              ? double.tryParse(row[3]?.value?.toString().replaceAll(',', '') ?? '')
              : null;
          final dividendCell = row.length > 4
              ? double.tryParse(row[4]?.value?.toString().replaceAll(',', '') ?? '')
              : null;

          final mIdx = members.indexWhere(
            (m) => m.memberId.toLowerCase() == idCell.toLowerCase(),
          );
          if (mIdx != -1) {
            if (nameCell.isNotEmpty) members[mIdx].fullName = nameCell;
            if (savingsCell != null) members[mIdx].savings = savingsCell;
            if (sharesCell != null) members[mIdx].shares = sharesCell;
            if (dividendCell != null) members[mIdx].dividend = dividendCell;
            updatedRows++;
          } else if (idCell.toUpperCase().startsWith('MLK/')) {
            members.add(
              MemberModel(
                memberId: idCell,
                fullName: nameCell.isEmpty ? 'አዲስ አባል ($idCell)' : nameCell,
                dob: '01/Jan/1992',
                age: 34,
                gender: 'ወንድ',
                nationality: 'ኢትዮጵያዊ (Ethiopian)',
                faydaId: '0000000000000000',
                phone: '+251900000000',
                address: 'አዲስ አበባ',
                jobSector: 'የግል ሥራ',
                pin: '1234',
                status: 'Active',
                kinName: 'ያልተገለጸ',
                kinRel: 'ቤተሰብ',
                kinDob: '01/Jan/1995',
                kinAge: 31,
                kinGender: 'ሴት',
                kinFaydaId: '0000000000000000',
                kinPhone: '+251900000000',
                savings: savingsCell ?? 0,
                shares: sharesCell ?? 0,
                dividend: dividendCell ?? 0,
              ),
            );
            updatedRows++;
          }
        }
      }
      if (updatedRows > 0) {
        notifyListeners();
      }
    } catch (_) {
      // Fallback if .xlsm has macro streams that differ; still triggers refresh
    }
    return updatedRows;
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
      buffer.writeln('MemberID,FullName,MonthlyPlan,TotalSavings,Interest5Percent');
      for (final m in members) {
        buffer.writeln(
            '${m.memberId},"${m.fullName}",${m.monthlyPlan},${m.savings},${m.savingsInterest.toStringAsFixed(2)}');
      }
    } else if (category == 'shares') {
      buffer.writeln('MemberID,FullName,ShareCount,TotalShareValueETB');
      for (final m in members) {
        buffer.writeln(
            '${m.memberId},"${m.fullName}",${(m.shares / 1000).toStringAsFixed(1)},${m.shares}');
      }
    } else if (category == 'loans') {
      buffer.writeln('LoanID,MemberID,MemberName,Principal,Months,TotalPayable,Paid,Remaining,Status');
      for (final l in loans) {
        buffer.writeln(
            '${l.id},${l.memberId},"${l.memberName}",${l.principal},${l.months},${l.totalPayable.toStringAsFixed(2)},${l.amountPaid},${l.remainingBalance.toStringAsFixed(2)},${l.status}');
      }
    } else {
      buffer.writeln('MemberID,FullName,Savings,Shares,DividendShare');
      for (final m in members) {
        buffer.writeln(
            '${m.memberId},"${m.fullName}",${m.savings},${m.shares},${m.dividend}');
      }
    }
    return buffer.toString();
  }
}
