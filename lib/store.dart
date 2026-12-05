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
  String kinFaydaFrontPhoto;
  String kinFaydaBackPhoto;
  bool faydaVerified;
  String pin;
  String status; // Active, Pending, Suspended
  bool isAdmin;

  // Beneficiary / Kin
  String kinName;
  String kinRel;
  String kinDob;
  int kinAge;
  String kinGender;
  String kinFaydaId;
  String kinPhone;

  // Financials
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
    this.kinFaydaFrontPhoto = '',
    this.kinFaydaBackPhoto = '',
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
    this.savings = 0.0,
    this.shares = 0.0,
    this.monthlyPlan = 500.0,
    this.loanTaken = 0.0,
    this.loanPaid = 0.0,
    this.dividend = 0.0,
  });

  double get savingsInterest => savings * 0.05; // 5% annual saving interest
  double get loanCapacity => savings * 3.0; // 3x savings
  int get shareCount => (shares / 1000).floor();
  double get remainingLoanPrincipal =>
      (loanTaken - loanPaid) > 0 ? (loanTaken - loanPaid) : 0.0;
  double get remainingLoanWithInterest => remainingLoanPrincipal * 1.12;
}

class TransactionItem {
  final String id;
  final String memberId;
  final String titleAm;
  final String titleEn;
  final double amount;
  final String date;
  final bool isCredit;

  TransactionItem({
    required this.id,
    required this.memberId,
    required this.titleAm,
    required this.titleEn,
    required this.amount,
    required this.date,
    required this.isCredit,
  });
}

class PaymentReceipt {
  final String id;
  final String memberId;
  final String memberName;
  final String type; // Savings, Shares, Registration, Loan Repayment
  final double amount;
  final String receiptNumber;
  final String paymentDate;
  final String photoPath;
  String status; // Pending, Approved, Rejected

  PaymentReceipt({
    required this.id,
    required this.memberId,
    required this.memberName,
    required this.type,
    required this.amount,
    required this.receiptNumber,
    required this.paymentDate,
    required this.photoPath,
    this.status = 'Pending',
  });
}

class LoanApplication {
  final String id;
  final String memberId;
  final String memberName;
  final String loanType;
  final double amount;
  final int months;
  final double monthlyPayment;
  final double totalInterest;
  final double totalReturn;
  final String purpose;
  final String collateralType; // Member Guarantor, Salary, Property
  final String guarantorId;
  final String guarantorName;
  String guarantorStatus; // Pending, Approved, Rejected, NotRequired
  String adminStatus; // Pending, Approved, Rejected
  final String date;

  LoanApplication({
    required this.id,
    required this.memberId,
    required this.memberName,
    required this.loanType,
    required this.amount,
    required this.months,
    required this.monthlyPayment,
    required this.totalInterest,
    required this.totalReturn,
    required this.purpose,
    required this.collateralType,
    this.guarantorId = '',
    this.guarantorName = '',
    this.guarantorStatus = 'NotRequired',
    this.adminStatus = 'Pending',
    required this.date,
  });
}

class ExpenseItem {
  final String id;
  final String reason;
  final double amount;
  final String date;

  ExpenseItem({
    required this.id,
    required this.reason,
    required this.amount,
    required this.date,
  });
}

class PolicyDocument {
  final String key;
  final String titleAm;
  final String titleEn;
  String fileName;
  String filePath;
  String updatedAt;

  PolicyDocument({
    required this.key,
    required this.titleAm,
    required this.titleEn,
    this.fileName = '',
    this.filePath = '',
    this.updatedAt = '',
  });

  bool get isUploaded => fileName.isNotEmpty;
}

class AppStore extends ChangeNotifier {
  AppStore._internal() {
    _seedInitialData();
  }
  static final AppStore instance = AppStore._internal();

  bool isAmharic = true;
  bool hideBalances = false;
  MemberModel? currentUser;

  final List<MemberModel> members = [];
  final List<TransactionItem> transactions = [];
  final List<PaymentReceipt> receipts = [];
  final List<LoanApplication> loans = [];
  final List<ExpenseItem> expenses = [];
  final List<PolicyDocument> documents = [];
  double totalOperatingFeeCollected = 0.0;

  String tr(String am, String en) => isAmharic ? am : en;

  void toggleLanguage() {
    isAmharic = !isAmharic;
    notifyListeners();
  }

  void setLanguage(bool amharic) {
    isAmharic = amharic;
    notifyListeners();
  }

  void toggleHideBalances() {
    hideBalances = !hideBalances;
    notifyListeners();
  }

  void _seedInitialData() {
    members.addAll([
      MemberModel(
        memberId: 'MLK/SAV/00001',
        fullName: 'መልአክ ተካልኝ አንያው',
        dob: '12/May/1988',
        age: 38,
        gender: 'ወንድ',
        faydaId: '849201746291',
        phone: '+251920714309',
        address: 'አዲስ አበባ፣ ቦሌ ክ/ከተማ',
        jobSector: 'የግል ሥራ',
        pin: '1234',
        status: 'Active',
        isAdmin: true,
        kinName: 'ሰላማዊት ተካልኝ አንያው',
        kinRel: 'እህት',
        kinDob: '04/Aug/1993',
        kinAge: 33,
        kinGender: 'ሴት',
        kinFaydaId: '738291046512',
        kinPhone: '+251912720531',
        savings: 25000.0,
        shares: 10000.0,
        monthlyPlan: 2000.0,
        loanTaken: 0.0,
        loanPaid: 0.0,
        dividend: 1500.0,
      ),
      MemberModel(
        memberId: 'MLK/SAV/00002',
        fullName: 'ፋይዳ አባል ታደሰ',
        dob: '11/Sep/1991',
        age: 34,
        gender: 'ሴት',
        faydaId: '285473403197',
        phone: '+251911000000',
        address: 'አዲስ አበባ፣ የካ ክ/ከተማ',
        jobSector: 'የመንግስት ሠራተኛ',
        pin: '1234',
        status: 'Active',
        isAdmin: false,
        kinName: 'ትግስት አባል ታደሰ',
        kinRel: 'እህት',
        kinDob: '19/Feb/1998',
        kinAge: 28,
        kinGender: 'ሴት',
        kinFaydaId: '918273645019',
        kinPhone: '+251912000000',
        savings: 15000.0,
        shares: 5000.0,
        monthlyPlan: 1000.0,
        loanTaken: 0.0,
        loanPaid: 0.0,
        dividend: 750.0,
      ),
    ]);

    totalOperatingFeeCollected = 360.0;

    transactions.addAll([
      TransactionItem(
        id: 'TX-001',
        memberId: 'MLK/SAV/00001',
        titleAm: 'ወርሐዊ መደበኛ ቁጠባ',
        titleEn: 'Monthly Regular Savings',
        amount: 25000.0,
        date: '2026-11-28',
        isCredit: true,
      ),
      TransactionItem(
        id: 'TX-002',
        memberId: 'MLK/SAV/00001',
        titleAm: 'የዕጣ (ሼር) ግዢ - 10 ዕጣዎች',
        titleEn: 'Share Purchase - 10 Shares',
        amount: 10000.0,
        date: '2026-11-28',
        isCredit: true,
      ),
      TransactionItem(
        id: 'TX-003',
        memberId: 'MLK/SAV/00002',
        titleAm: 'ወርሐዊ መደበኛ ቁጠባ',
        titleEn: 'Monthly Regular Savings',
        amount: 15000.0,
        date: '2026-11-29',
        isCredit: true,
      ),
    ]);

    documents.addAll([
      PolicyDocument(
        key: 'bylaw',
        titleAm: 'መተዳደሪያ ደንብ (Bylaw PDF)',
        titleEn: 'Society Bylaw (PDF)',
      ),
      PolicyDocument(
        key: 'policy1',
        titleAm: 'መመሪያ 1 - የቁጠባና ሼር መመሪያ (Policy 1 PDF)',
        titleEn: 'Policy 1 - Savings & Shares Policy (PDF)',
      ),
      PolicyDocument(
        key: 'policy2',
        titleAm: 'መመሪያ 2 - የብድር አሰጣጥና አመላለስ መመሪያ (Policy 2 PDF)',
        titleEn: 'Policy 2 - Loan & Repayment Policy (PDF)',
      ),
      PolicyDocument(
        key: 'policy3',
        titleAm: 'መመሪያ 3 - የትርፍ ክፍፍልና ሥነ-ምግባር መመሪያ (Policy 3 PDF)',
        titleEn: 'Policy 3 - Dividend & Conduct Policy (PDF)',
      ),
    ]);
  }

  // Login & Session
  MemberModel? login(String idOrPhone, String pin) {
    final query = idOrPhone.trim().toLowerCase();
    for (final m in members) {
      if ((m.memberId.toLowerCase() == query ||
              m.phone.toLowerCase() == query ||
              m.faydaId.toLowerCase() == query) &&
          m.pin == pin.trim()) {
        currentUser = m;
        notifyListeners();
        return m;
      }
    }
    return null;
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

  // Registration
  void registerMember(MemberModel member) {
    members.add(member);
    currentUser = member;
    notifyListeners();
  }

  // Admin Edit Member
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
    required String kinName,
    required String kinRel,
    required String kinPhone,
    required double savings,
    required double shares,
    required double loanTaken,
    required double loanPaid,
    required double dividend,
  }) {
    final idx = members.indexWhere((m) => m.memberId == memberId);
    if (idx == -1) return;
    final m = members[idx];
    m.fullName = fullName;
    m.phone = phone;
    m.address = address;
    m.gender = gender;
    m.age = age;
    m.jobSector = jobSector;
    m.status = status;
    m.pin = pin;
    m.kinName = kinName;
    m.kinRel = kinRel;
    m.kinPhone = kinPhone;
    m.savings = savings;
    m.shares = shares;
    m.loanTaken = loanTaken;
    m.loanPaid = loanPaid;
    m.dividend = dividend;
    notifyListeners();
  }

  void approveMember(String memberId) {
    final idx = members.indexWhere((m) => m.memberId == memberId);
    if (idx != -1) {
      members[idx].status = 'Active';
      notifyListeners();
    }
  }

  // Receipts & Payments
  void submitReceipt(PaymentReceipt receipt) {
    receipts.insert(0, receipt);
    notifyListeners();
  }

  void approveReceipt(String receiptId) {
    final idx = receipts.indexWhere((r) => r.id == receiptId);
    if (idx == -1) return;
    final rec = receipts[idx];
    if (rec.status == 'Approved') return;
    rec.status = 'Approved';

    final mIdx = members.indexWhere((m) => m.memberId == rec.memberId);
    if (mIdx != -1) {
      final m = members[mIdx];
      if (rec.type == 'Savings') {
        m.savings += rec.amount;
        totalOperatingFeeCollected += 30.0;
      } else if (rec.type == 'Shares') {
        m.shares += rec.amount;
      } else if (rec.type == 'Loan Repayment') {
        m.loanPaid += rec.amount;
      } else if (rec.type == 'Registration') {
        m.status = 'Active';
        totalOperatingFeeCollected += 30.0;
      }

      transactions.insert(
        0,
        TransactionItem(
          id: 'TX-${DateTime.now().millisecondsSinceEpoch}',
          memberId: m.memberId,
          titleAm: '${rec.type} ክፍያ ጸድቋል (#${rec.receiptNumber})',
          titleEn: '${rec.type} Payment Approved (#${rec.receiptNumber})',
          amount: rec.amount,
          date: rec.paymentDate,
          isCredit: true,
        ),
      );
    }
    notifyListeners();
  }

  void rejectReceipt(String receiptId) {
    final idx = receipts.indexWhere((r) => r.id == receiptId);
    if (idx != -1) {
      receipts[idx].status = 'Rejected';
      notifyListeners();
    }
  }

  // Loans & Guarantor Workflow
  void submitLoanApplication(LoanApplication loan) {
    loans.insert(0, loan);
    notifyListeners();
  }

  void respondAsGuarantor(String loanId, bool approved) {
    final idx = loans.indexWhere((l) => l.id == loanId);
    if (idx == -1) return;
    loans[idx].guarantorStatus = approved ? 'Approved' : 'Rejected';
    if (!approved) {
      loans[idx].adminStatus = 'Rejected';
    }
    notifyListeners();
  }

  void approveLoanByAdmin(String loanId) {
    final idx = loans.indexWhere((l) => l.id == loanId);
    if (idx == -1) return;
    final loan = loans[idx];
    if (loan.adminStatus == 'Approved') return;
    loan.adminStatus = 'Approved';

    final mIdx = members.indexWhere((m) => m.memberId == loan.memberId);
    if (mIdx != -1) {
      members[mIdx].loanTaken += loan.amount;
      transactions.insert(
        0,
        TransactionItem(
          id: 'TX-${DateTime.now().millisecondsSinceEpoch}',
          memberId: loan.memberId,
          titleAm: 'የብድር ክፍያ ተለቋል (${loan.loanType})',
          titleEn: 'Loan Disbursed (${loan.loanType})',
          amount: loan.amount,
          date: loan.date,
          isCredit: true,
        ),
      );
    }
    notifyListeners();
  }

  void rejectLoanByAdmin(String loanId) {
    final idx = loans.indexWhere((l) => l.id == loanId);
    if (idx != -1) {
      loans[idx].adminStatus = 'Rejected';
      notifyListeners();
    }
  }

  // Expenses
  void addExpense(String reason, double amount) {
    if (reason.trim().isEmpty || amount <= 0) return;
    expenses.insert(
      0,
      ExpenseItem(
        id: 'EXP-${DateTime.now().millisecondsSinceEpoch}',
        reason: reason.trim(),
        amount: amount,
        date: DateTime.now().toString().split(' ').first,
      ),
    );
    notifyListeners();
  }

  // PDF Policy Upload
  void uploadPolicyDocument(String key, String fileName, String filePath) {
    final idx = documents.indexWhere((d) => d.key == key);
    if (idx != -1) {
      documents[idx].fileName = fileName;
      documents[idx].filePath = filePath;
      documents[idx].updatedAt = DateTime.now().toString().split(' ').first;
      notifyListeners();
    }
  }

  // Excel (.xlsx / .xlsm) Import & Auto-Update All Linked Metrics
  String importExcelAndSync(Uint8List bytes) {
    try {
      final excel = Excel.decodeBytes(bytes);
      int updatedMembers = 0;

      for (final table in excel.tables.keys) {
        final sheet = excel.tables[table];
        if (sheet == null || sheet.rows.length < 2) continue;

        for (int r = 1; r < sheet.rows.length; r++) {
          final row = sheet.rows[r];
          if (row.isEmpty) continue;
          final idVal = row[0]?.value?.toString().trim() ?? '';
          if (idVal.isEmpty) continue;

          final nameVal = row.length > 1
              ? (row[1]?.value?.toString().trim() ?? 'አባል $idVal')
              : 'አባል $idVal';
          final savingsVal = row.length > 2
              ? double.tryParse(row[2]?.value?.toString().trim() ?? '') ?? 0.0
              : 0.0;
          final sharesVal = row.length > 3
              ? double.tryParse(row[3]?.value?.toString().trim() ?? '') ?? 0.0
              : 0.0;
          final loanVal = row.length > 4
              ? double.tryParse(row[4]?.value?.toString().trim() ?? '') ?? 0.0
              : 0.0;
          final paidVal = row.length > 5
              ? double.tryParse(row[5]?.value?.toString().trim() ?? '') ?? 0.0
              : 0.0;
          final dividendVal = row.length > 6
              ? double.tryParse(row[6]?.value?.toString().trim() ?? '') ?? 0.0
              : 0.0;

          final existingIdx = members.indexWhere(
            (m) => m.memberId.toLowerCase() == idVal.toLowerCase(),
          );

          if (existingIdx != -1) {
            final m = members[existingIdx];
            if (nameVal.isNotEmpty) m.fullName = nameVal;
            if (savingsVal > 0) m.savings = savingsVal;
            if (sharesVal > 0) m.shares = sharesVal;
            if (loanVal >= 0) m.loanTaken = loanVal;
            if (paidVal >= 0) m.loanPaid = paidVal;
            if (dividendVal >= 0) m.dividend = dividendVal;
            updatedMembers++;
          } else {
            members.add(
              MemberModel(
                memberId: idVal,
                fullName: nameVal,
                dob: '01/Jan/1992',
                age: 34,
                gender: 'ወንድ',
                faydaId: '90000000000$r',
                phone: '+2519110000$r',
                address: 'አዲስ አበባ',
                pin: '1234',
                status: 'Active',
                kinName: 'የወራሽ ስም',
                kinRel: 'ቤተሰብ',
                kinFaydaId: '80000000000$r',
                kinPhone: '+2519120000$r',
                savings: savingsVal,
                shares: sharesVal,
                loanTaken: loanVal,
                loanPaid: paidVal,
                dividend: dividendVal,
              ),
            );
            updatedMembers++;
          }
        }
      }

      notifyListeners();
      return tr(
        'የExcel መረጃ በተሳካ ሁኔታ ተጭኗል! ($updatedMembers አባላት እና የማኅበሩ ካፒታል ተዘምነዋል)',
        'Excel synced successfully! ($updatedMembers members & society capital updated)',
      );
    } catch (e) {
      return tr(
        'የExcel ፋይሉን ማንበብ አልተቻለም፤ ትክክለኛ .xlsx ወይም .xlsm ፋይል ይምረጡ።',
        'Could not parse Excel file; please select a valid .xlsx or .xlsm file.',
      );
    }
  }

  // Generate CSV Export Data for 5 Sheets
  String generateCsvReport(String category) {
    final sb = StringBuffer();
    if (category == 'members') {
      sb.writeln('MemberID,FullName,Gender,Age,Phone,FaydaID,Status,Savings,Shares');
      for (final m in members) {
        sb.writeln(
          '${m.memberId},"${m.fullName}",${m.gender},${m.age},${m.phone},${m.faydaId},${m.status},${m.savings},${m.shares}',
        );
      }
    } else if (category == 'savings') {
      sb.writeln('MemberID,FullName,RegularSavings,Interest5Percent,MonthlyPlan');
      for (final m in members) {
        sb.writeln(
          '${m.memberId},"${m.fullName}",${m.savings},${m.savingsInterest},${m.monthlyPlan}',
        );
      }
    } else if (category == 'shares') {
      sb.writeln('MemberID,FullName,ShareCount,ShareCapitalETB');
      for (final m in members) {
        sb.writeln('${m.memberId},"${m.fullName}",${m.shareCount},${m.shares}');
      }
    } else if (category == 'loans') {
      sb.writeln('MemberID,FullName,LoanCapacity3x,LoanTaken,LoanPaid,RemainingPrincipal');
      for (final m in members) {
        sb.writeln(
          '${m.memberId},"${m.fullName}",${m.loanCapacity},${m.loanTaken},${m.loanPaid},${m.remainingLoanPrincipal}',
        );
      }
    } else {
      sb.writeln('MemberID,FullName,ShareCapital,AnnualDividend');
      for (final m in members) {
        sb.writeln('${m.memberId},"${m.fullName}",${m.shares},${m.dividend}');
      }
    }
    return utf8.decode(utf8.encode(sb.toString()));
  }

  // Aggregate Society Metrics (Auto-Linked)
  int get activeMemberCount =>
      members.where((m) => m.status == 'Active').length;
  double get totalSocietySavings =>
      members.fold(0.0, (sum, m) => sum + m.savings);
  double get totalSocietyShares =>
      members.fold(0.0, (sum, m) => sum + m.shares);
  double get totalExpenses =>
      expenses.fold(0.0, (sum, e) => sum + e.amount);
  double get totalDisbursedRemainingLoan =>
      members.fold(0.0, (sum, m) => sum + m.remainingLoanPrincipal);
  double get netSocietyCapital =>
      (totalSocietySavings +
          totalSocietyShares +
          totalOperatingFeeCollected -
          totalExpenses -
          totalDisbursedRemainingLoan) >
              0
          ? (totalSocietySavings +
              totalSocietyShares +
              totalOperatingFeeCollected -
              totalExpenses -
              totalDisbursedRemainingLoan)
          : 0.0;
}
