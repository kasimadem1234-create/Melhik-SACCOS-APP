import 'package:flutter/material.dart';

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
  bool faydaVerified;
  String pin;
  String status; // 'Pending', 'Active'

  // የሕጋዊ ወራሽ ሙሉ መረጃ (Beneficiary)
  String kinName;
  String kinRel;
  String kinDob;
  int kinAge;
  String kinGender;
  String kinFaydaId;
  String kinPhone;

  // የሒሳብ መረጃዎች
  double savings;
  double shares; // 1 ዕጣ = 1,000 ብር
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
    required this.nationality,
    required this.faydaId,
    required this.phone,
    required this.address,
    required this.jobSector,
    this.passportPhoto = '',
    this.faydaVerified = true,
    required this.pin,
    this.status = 'Active',
    required this.kinName,
    required this.kinRel,
    this.kinDob = '1999-05-12',
    this.kinAge = 27,
    this.kinGender = 'ሴት',
    required this.kinFaydaId,
    required this.kinPhone,
    this.savings = 25000.0,
    this.shares = 10000.0,
    this.monthlyPlan = 500.0,
    this.loanTaken = 0.0,
    this.loanPaid = 0.0,
    this.dividend = 0.0,
  });

  double get savingsInterest => savings * 0.05; // 5% የቁጠባ ወለድ
  double get loanCapacity => savings * 3.0; // እስከ 3x የብድር አቅም
  double get remainingLoan => (loanTaken - loanPaid) < 0 ? 0 : (loanTaken - loanPaid);
}

class PaymentReceipt {
  final String id;
  final String memberId;
  final String memberName;
  final String type; // 'Initial Registration', 'Monthly Savings', 'Share Purchase', 'Loan Repayment'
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
    required this.photoPath,
    this.status = 'Pending',
  });
}

class LoanRequestItem {
  final String id;
  final String memberId;
  final String memberName;
  final double amount;
  final int months;
  final String loanType;
  final String purpose;
  final String guarantorId;
  String status; // 'Pending', 'Approved', 'Rejected'

  LoanRequestItem({
    required this.id,
    required this.memberId,
    required this.memberName,
    required this.amount,
    required this.months,
    required this.loanType,
    required this.purpose,
    required this.guarantorId,
    this.status = 'Pending',
  });
}

class ExpenseItem {
  final String reason;
  final double amount;
  final String authorizedBy;
  final String date;

  ExpenseItem({
    required this.reason,
    required this.amount,
    required this.authorizedBy,
    required this.date,
  });
}

class AppStore extends ChangeNotifier {
  static final AppStore instance = AppStore._internal();

  AppStore._internal() {
    _seedInitialData();
  }

  // 1. ዓለም አቀፍ ቋንቋ መቆጣጠሪያ (Global Language State)
  bool _isAmharic = true;
  bool get isAmharic => _isAmharic;

  void toggleLanguage([bool? value]) {
    _isAmharic = value ?? !_isAmharic;
    notifyListeners();
  }

  String tr(String am, String en) => _isAmharic ? am : en;

  // 2. የግላዊነት ቅንብር (Privacy / Hide Balance)
  bool _hideBalance = false;
  bool get hideBalance => _hideBalance;

  void toggleHideBalance([bool? value]) {
    _hideBalance = value ?? !_hideBalance;
    notifyListeners();
  }

  String formatMoney(double amount) {
    if (_hideBalance) return '****';
    return 'ETB ${amount.toStringAsFixed(2)}';
  }

  String formatBirr(double amount) {
    if (_hideBalance) return '****';
    return '${amount.toStringAsFixed(2)} ${tr("ብር", "ETB")}';
  }

  // 3. የአባላት ዝርዝር (Members List)
  final List<MemberModel> members = [];
  MemberModel? currentUser;

  void _seedInitialData() {
    final m1 = MemberModel(
      memberId: 'MLK/SAV/00001',
      fullName: 'መልአክ ተካልኝ እንየው',
      dob: '12/May/1988',
      age: 38,
      gender: 'ወንድ',
      nationality: 'ኢትዮጵያዊ (Ethiopian)',
      faydaId: '492018374651',
      phone: '+251920714309',
      address: 'አዲስ አበባ፣ ለሚ ኩራ፣ ወረዳ 10',
      jobSector: 'የግል ሥራ',
      pin: '1234',
      status: 'Active',
      kinName: 'ሰላማዊት ተካልኝ እንየው',
      kinRel: 'እህት',
      kinDob: '14/Aug/1995',
      kinAge: 31,
      kinGender: 'ሴት',
      kinFaydaId: '285473403197',
      kinPhone: '+251912720531',
      savings: 25000.0,
      shares: 10000.0,
      monthlyPlan: 1000.0,
    );

    final m2 = MemberModel(
      memberId: 'MLK/SAV/00102',
      fullName: 'የፋይዳ አባል',
      dob: '11/Sep/1991',
      age: 34,
      gender: 'ሴት',
      nationality: 'ኢትዮጵያዊ (Ethiopian)',
      faydaId: '738291045612',
      phone: '+251911000000',
      address: 'አዲስ አበባ',
      jobSector: 'የግል ሥራ',
      pin: '1234',
      status: 'Active',
      kinName: 'የወራሽ ሙሉ ስም',
      kinRel: 'አባት',
      kinDob: '20/Jan/2001',
      kinAge: 25,
      kinGender: 'ሴት',
      kinFaydaId: '285473403197',
      kinPhone: '+251912000000',
      savings: 15000.0,
      shares: 5000.0,
      monthlyPlan: 500.0,
    );

    members.addAll([m1, m2]);
    currentUser = m1;
  }

  bool login(String phone, String pin) {
    final found = members.where((m) => m.phone == phone && m.pin == pin).toList();
    if (found.isNotEmpty) {
      currentUser = found.first;
      notifyListeners();
      return true;
    }
    return false;
  }

  void registerMember(MemberModel newMember) {
    members.add(newMember);
    currentUser = newMember;
    notifyListeners();
  }

  bool changePin(String oldPin, String newPin) {
    if (currentUser != null && currentUser!.pin == oldPin && newPin.length == 4) {
      currentUser!.pin = newPin;
      notifyListeners();
      return true;
    }
    return false;
  }

  // 4. የወለድ ንጽጽር ማስያ (Declining Balance 12% vs Flat Rate 12%)
  Map<String, double> calculateLoanComparison(double principal, int months) {
    if (principal <= 0 || months <= 0) {
      return {
        'monthly': 0,
        'decliningInterest': 0,
        'decliningTotal': 0,
        'flatInterest': 0,
        'flatTotal': 0,
        'savedBirr': 0,
        'savedPercent': 0,
      };
    }

    // በቀሪ ሒሳብ (Declining Balance 12% ዓመታዊ = 1% ወርሃዊ)
    const double r = 0.12 / 12.0;
    double power = 1.0;
    for (int i = 0; i < months; i++) {
      power *= (1.0 + r);
    }
    final double monthlyPayment = principal * (r * power) / (power - 1.0);
    final double decliningTotal = monthlyPayment * months;
    final double decliningInterest = decliningTotal - principal;

    // በዋናው ገንዘብ (Flat Rate 12% ዓመታዊ)
    final double flatInterest = principal * 0.12 * (months / 12.0);
    final double flatTotal = principal + flatInterest;

    // የአባሉ ጥቅም / ቁጠባ
    final double savedBirr = flatInterest - decliningInterest;
    final double savedPercent = flatInterest > 0 ? (savedBirr / flatInterest) * 100.0 : 0.0;

    return {
      'monthly': monthlyPayment,
      'decliningInterest': decliningInterest,
      'decliningTotal': decliningTotal,
      'flatInterest': flatInterest,
      'flatTotal': flatTotal,
      'savedBirr': savedBirr,
      'savedPercent': savedPercent,
    };
  }

  // 5. የክፍያ ደረሰኞች (Payment Receipts with Date & Receipt No.)
  final List<PaymentReceipt> receipts = [];

  void submitReceipt(PaymentReceipt receipt) {
    receipts.insert(0, receipt);
    notifyListeners();
  }

  void approveReceipt(String id) {
    final idx = receipts.indexWhere((r) => r.id == id);
    if (idx != -1 && receipts[idx].status == 'Pending') {
      receipts[idx].status = 'Approved';
      final mIdx = members.indexWhere((m) => m.memberId == receipts[idx].memberId);
      if (mIdx != -1) {
        if (receipts[idx].type == 'Share Purchase') {
          members[mIdx].shares += receipts[idx].amount;
        } else if (receipts[idx].type == 'Loan Repayment') {
          members[mIdx].loanPaid += receipts[idx].amount;
        } else {
          members[mIdx].savings += receipts[idx].amount;
        }
      }
      notifyListeners();
    }
  }

  // 6. የብድር ጥያቄዎች (Loan Requests)
  final List<LoanRequestItem> loanRequests = [];

  void submitLoanRequest(LoanRequestItem req) {
    loanRequests.insert(0, req);
    notifyListeners();
  }

  void approveLoan(String id) {
    final idx = loanRequests.indexWhere((r) => r.id == id);
    if (idx != -1 && loanRequests[idx].status == 'Pending') {
      loanRequests[idx].status = 'Approved';
      final mIdx = members.indexWhere((m) => m.memberId == loanRequests[idx].memberId);
      if (mIdx != -1) {
        members[mIdx].loanTaken += loanRequests[idx].amount;
      }
      notifyListeners();
    }
  }

  // 7. የማኅበሩ አጠቃላይ ካፒታል እና ወጪዎች
  final List<ExpenseItem> expenses = [];
  String? bylawPdfName;
  String? policy1PdfName;
  String? policy2PdfName;
  String? policy3PdfName;

  void addExpense(String reason, double amount, String authorizedBy) {
    expenses.insert(
      0,
      ExpenseItem(
        reason: reason,
        amount: amount,
        authorizedBy: authorizedBy,
        date: DateTime.now().toString().split(' ')[0],
      ),
    );
    notifyListeners();
  }

  int get activeMembersCount => members.where((m) => m.status == 'Active').length;
  double get totalMemberSavings => members.fold(0.0, (sum, m) => sum + m.savings);
  double get totalMemberShares => members.fold(0.0, (sum, m) => sum + m.shares);
  double get totalServiceFees => members.length * 30.0;
  double get totalRegistrationFees => members.length * 1000.0;
  double get totalExpenses => expenses.fold(0.0, (sum, e) => sum + e.amount);

  double get netTotalCapital =>
totalMemberSavings + totalMemberShares + totalServiceFees + totalRegistrationFees - totalExpenses;
}
