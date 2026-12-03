import 'package:flutter/material.dart';

class Member {
  String memberId, name, gender, dob, nationality, address, faydaId, phone, passportPhoto;
  String jobSector, kinName, kinDob, kinGender, kinFaydaId, kinPhone, kinRel, pin, status;
  bool faydaVerified, initialPaymentVerified, hideBalances;
  double monthlyPlan, regSav, loanTaken, loanPaid, dividendEarned;
  int shares, age, kinAge;

  Member({
    required this.memberId, required this.name, this.gender = 'ወንድ', this.dob = '1988-05-12',
    this.age = 30, this.nationality = 'ኢትዮጵያዊ (Ethiopian)', this.address = '',
    this.faydaId = '', this.faydaVerified = false, required this.phone, this.passportPhoto = '',
    this.jobSector = 'የግል ድርጅት ሠራተኛ', this.kinName = '', this.kinDob = '', this.kinAge = 25,
    this.kinGender = 'ሴት', this.kinFaydaId = '', this.kinPhone = '', this.kinRel = '',
    required this.pin, this.status = 'Active', this.initialPaymentVerified = false,
    this.hideBalances = false, this.monthlyPlan = 500, this.regSav = 0, this.shares = 0,
    this.loanTaken = 0, this.loanPaid = 0, this.dividendEarned = 0,
  });

  double get loanBal => (loanTaken - loanPaid).clamp(0, 999999999);
  double get savingsInterest5 => regSav * 0.05;
  double get totalWithInterest => regSav + savingsInterest5;
  double get shareValue => shares * 1000.0;
  // የ100,000 ገደብ ተነስቷል — ከቁጠባው 3 እጥፍ (3x) ድረስ ብቻ
  double get loanCapacity => regSav * 3.0;
  bool get isEligibleGuarantor => status == 'Active' && regSav >= 2000 && loanBal == 0;
}

class TxItem {
  String memberName, phone, category, refId, screenshotPath, status;
  double savingAmount, serviceFee;
  String get type => category;
  double get amount => savingAmount;

  TxItem({
    required this.memberName, required this.phone, required this.category,
    required this.savingAmount, this.serviceFee = 0, required this.refId,
    this.screenshotPath = '', this.status = 'Pending',
  });
}

class OrgLedgerItem {
  String title, type;
  double amount;
  String get kind => type;
  OrgLedgerItem(this.title, this.type, this.amount);
}

class LoanReq {
  String appId, memberName, memberId, phone, loanType, purpose, guarantorId, guarantorName;
  String guarantorConsent; // Pending, Accepted, Declined
  String status;
  double amount;
  int months;
  String get guarantorInfo => "$guarantorName ($guarantorId) - ዋስትና: $guarantorConsent";

  LoanReq({
    required this.appId, required this.memberName, required this.memberId, required this.phone,
    required this.loanType, required this.amount, required this.months,
    required this.purpose, required this.guarantorId, required this.guarantorName,
    this.guarantorConsent = 'Pending', this.status = 'Pending',
  });
}

class AppStore {
  static final ValueNotifier<bool> isAmharic = ValueNotifier<bool>(true);
  static String t(String am, String en) => isAmharic.value ? am : en;

  static String bylawPdf = "";
  static String policy1Pdf = "";
  static String policy2Pdf = "";
  static String policy3Pdf = "";

  static double orgServiceFeeIncome = 0;
  static double get serviceFeeIncome => orgServiceFeeIncome;
  static set serviceFeeIncome(double v) => orgServiceFeeIncome = v;

  static double orgExpenseTotal = 0;
  static final List<OrgLedgerItem> orgLedger = [];

  static final List<Member> members = [
    Member(
      memberId: "MLK/SAV/00001", name: "መላክ ተካልኝ እንየው", gender: "ወንድ",
      dob: "1988-05-12", age: 38, address: "አዲስ አበባ፣ ለሚ ኩራ፣ ወረዳ 10",
      faydaId: "1234 5678 9012 3456", faydaVerified: true, initialPaymentVerified: true,
      phone: "+251920714309", pin: "1234", status: "Active", regSav: 25000, shares: 10,
    ),
    Member(
      memberId: "MLK/SAV/00002", name: "አበበ ከበደ ታደሰ", gender: "ወንድ",
      dob: "1990-02-10", age: 36, address: "አዲስ አበባ፣ ቦሌ",
      faydaId: "9876 5432 1098 7654", faydaVerified: true, initialPaymentVerified: true,
      phone: "+251912720531", pin: "1234", status: "Active", regSav: 15000, shares: 5,
    ),
  ];

  static int get activeMembersCount => members.where((m) => m.status == 'Active').length;
  static double get linkedTotalSavings => members.fold(0, (s, m) => s + m.regSav);
  static double get linkedTotalShares => members.fold(0, (s, m) => s + m.shareValue);
  static double get linkedTotalLoans => members.fold(0, (s, m) => s + m.loanBal);
  static double get linkedTotalCapital => linkedTotalSavings + linkedTotalShares + orgServiceFeeIncome - orgExpenseTotal;

  static final List<TxItem> txs = [];
  static final List<LoanReq> loans = [];
  static Member? currentUser;

  static bool isAdmin() => currentUser?.phone == "+251920714309";

  static int importSheetCsv(String csvText, String sheetType) {
    int count = 0;
    for (var line in csvText.split('\n')) {
      final p = line.trim().split(',');
      if (p.length < 2 || !p.elementAt(0).contains('MLK')) continue;
      final id = p.elementAt(0).trim();
      final idx = members.indexWhere((m) => m.memberId == id);
      if (sheetType == 'members' && p.length >= 5) {
        String ph = p.elementAt(3).trim();
        if (ph.startsWith('0')) ph = '+251${ph.substring(1)}';
        final m = Member(memberId: id, name: p.elementAt(1).trim(), gender: p.elementAt(2).trim(), phone: ph, faydaId: p.elementAt(4).trim(), faydaVerified: true, initialPaymentVerified: true, pin: "1234", status: "Active");
        if (idx >= 0) members[idx] = m; else members.add(m);
        count++;
      } else if (idx >= 0) {
        final m = members[idx];
        double val = double.tryParse(p.elementAt(1).trim()) ?? 0;
        if (sheetType == 'savings') m.regSav = val;
        if (sheetType == 'shares') m.shares = val.toInt();
        if (sheetType == 'loans') { m.loanTaken = val; if (p.length > 2) m.loanPaid = double.tryParse(p.elementAt(2).trim()) ?? 0; }
        if (sheetType == 'dividend') m.dividendEarned = val;
        count++;
      }
    }
    return count;
  }
}
// END_STORE
