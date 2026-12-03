import 'package:flutter/material.dart';

class Member {
  String memberId, name, gender, dob, nationality, region, address, faydaId, phone, photoPath;
  String incomeSource, kinName, kinFaydaId, kinPhone, kinRel, pin, status;
  bool faydaVerified, initialPaymentVerified;
  double monthlyPlan, regSav, loanTaken, loanPaid, dividendEarned;
  int shares;

  Member({
    required this.memberId, required this.name, this.gender = 'ወንድ', this.dob = '',
    this.nationality = 'ኢትዮጵያዊ (Ethiopian)', this.region = 'አዲስ አበባ', this.address = '',
    this.faydaId = '', this.faydaVerified = false, required this.phone, this.photoPath = '',
    this.incomeSource = '', this.kinName = '', this.kinFaydaId = '', this.kinPhone = '',
    this.kinRel = '', required this.pin, this.status = 'Active',
    this.initialPaymentVerified = false, this.monthlyPlan = 500,
    this.regSav = 0, this.shares = 0, this.loanTaken = 0, this.loanPaid = 0, this.dividendEarned = 0,
  });

  double get loanBal => (loanTaken - loanPaid).clamp(0, 9999999);
  double get savingsInterest5 => regSav * 0.05;
  double get totalWithInterest => regSav + savingsInterest5;
  double get shareValue => shares * 1000.0;
  double get loanCapacity => ((regSav * 3) > 100000 ? 100000 : (regSav * 3)).toDouble();
}

class TxItem {
  String memberName, phone, category, savingType, refId, screenshotPath, status;
  double savingAmount, serviceFee;
  String get type => category;
  double get amount => savingAmount;

  TxItem({
    required this.memberName, required this.phone, required this.category,
    this.savingType = 'መደበኛ ቁጠባ', required this.savingAmount, this.serviceFee = 0,
    required this.refId, this.screenshotPath = '', this.status = 'Pending',
  });
}

class LoanReq {
  String appId, memberName, memberId, phone, loanType, purpose, guarantor, collateral, status;
  double amount, monthlyIncome, monthlyExpense;
  int months;
  LoanReq({
    required this.appId, required this.memberName, required this.memberId, required this.phone,
    this.loanType = 'መደበኛ ብድር', required this.amount, required this.months,
    required this.purpose, this.monthlyIncome = 0, this.monthlyExpense = 0,
    required this.guarantor, this.collateral = 'የአባል ዋስትና', this.status = 'Pending',
  });
}

class DocItem {
  String title, filePath;
  DocItem(this.title, this.filePath);
}

class AppStore {
  static final ValueNotifier<bool> isAmharic = ValueNotifier<bool>(true);
  static String t(String am, String en) => isAmharic.value ? am : en;

  static int totalOrgMembers = 150;
  static double totalOrgCapital = 1250000;
  static double totalOrgSavings = 850000;
  static double totalOrgLoans = 600000;
  static String lastUpdated = "ዛሬ (Published)";

  static final List<DocItem> policies = [];

  static final List<Member> members = [
    Member(
      memberId: "MLK/SAV/00001", name: "መላክ ተካልኝ እንየው", gender: "ወንድ",
      dob: "1988-05-12", nationality: "ኢትዮጵያዊ (Ethiopian)",
      address: "አዲስ አበባ፣ ለሚ ኩራ፣ ወረዳ 10", faydaId: "1234 5678 9012 3456",
      faydaVerified: true, initialPaymentVerified: true,
      phone: "+251920714309", pin: "1234", status: "Active",
    ),
  ];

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
