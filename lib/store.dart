import 'package:flutter/material.dart';

class Member {
  String memberId, name, gender, dob, nationality, address, faydaId, phone, portraitPath;
  String maritalStatus, incomeSource, kinName, kinDob, kinGender, kinFaydaId, kinPhone, kinAddress, kinRel, pin, status;
  bool faydaVerified, initialPaymentVerified;
  double monthlyPlan, regSav, loanTaken, loanPaid, dividendEarned;
  int shares;

  Member({
    required this.memberId, required this.name, this.gender = 'ወንድ', this.dob = '1991-09-11',
    this.nationality = 'ኢትዮጵያዊ', this.address = '', this.faydaId = '', this.faydaVerified = false,
    required this.phone, this.portraitPath = '', this.maritalStatus = 'ያላገባ/ች',
    this.incomeSource = 'የግል ድርጅት ሰራተኛ', this.kinName = '', this.kinDob = '',
    this.kinGender = '', this.kinFaydaId = '', this.kinPhone = '', this.kinAddress = '',
    this.kinRel = '', required this.pin, this.status = 'Active',
    this.initialPaymentVerified = false, this.monthlyPlan = 500,
    this.regSav = 0, this.shares = 0, this.loanTaken = 0, this.loanPaid = 0, this.dividendEarned = 0,
  });

  int get age {
    final yrMatch = RegExp(r'(19|20)\d{2}').firstMatch(dob);
    if (yrMatch != null) {
      int y = int.parse(yrMatch.group(0)!);
      return (2026 - y).clamp(18, 100);
    }
    return 30;
  }

  double get loanBal => (loanTaken - loanPaid).clamp(0, 9999999);
  double get savingsInterest5 => regSav * 0.05;
  double get totalWithInterest => regSav + savingsInterest5;
  double get shareValue => shares * 1000.0;
  double get loanCapacity => ((regSav * 3) > 100000 ? 100000 : (regSav * 3)).toDouble();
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
  String title, flowType, date; // flowType: 'ገቢ (Income)' ወይም 'ወጪ (Expense)'
  double amount;
  OrgLedgerItem(this.title, this.flowType, this.amount, this.date);
}

class LoanReq {
  String appId, memberName, memberId, phone, loanType, purpose, guarantorId, guarantorName, collateral, status;
  double amount, monthlyIncome, monthlyExpense;
  int months;
  LoanReq({
    required this.appId, required this.memberName, required this.memberId, required this.phone,
    required this.loanType, required this.amount, required this.months,
    required this.purpose, this.monthlyIncome = 0, this.monthlyExpense = 0,
    this.guarantorId = '', required this.guarantorName, this.collateral = 'የአባል ዋስትና', this.status = 'Pending',
  });
}

class AppStore {
  static final ValueNotifier<bool> isAmharic = ValueNotifier<bool>(true);
  static String t(String am, String en) => isAmharic.value ? am : en;

  // ከስርዓቱ ጋር በቀጥታ የተሳሰረ (Auto-Linked) የማኅበሩ አጠቃላይ ሪፖርት
  static double manualBaseCapital = 1250000;
  static int get totalOrgMembers => members.where((m) => m.status == 'Active').length + 149;
  static double get totalOrgSavings => members.fold(0.0, (s, m) => s + m.regSav) + 850000;
  static double get totalOrgLoans => members.fold(0.0, (s, m) => s + m.loanTaken) + 600000;
  static double get totalServiceFees => orgLedger.where((e) => e.title.contains('ሥራ ማስኬጃ')).fold(0.0, (s, e) => s + e.amount);
  static double get totalOrgIncome => orgLedger.where((e) => e.flowType.contains('ገቢ')).fold(0.0, (s, e) => s + e.amount) + totalOrgSavings;
  static double get totalOrgExpense => orgLedger.where((e) => e.flowType.contains('ወጪ')).fold(0.0, (s, e) => s + e.amount);
  static double get totalOrgCapital => manualBaseCapital + totalOrgIncome - totalOrgExpense;

  // 1 መተዳደሪያ ደንብ + 3 መመሪያዎች (4 PDF Slots)
  static final List<Map<String, String>> policySlots = [
    {"label": "መተዳደሪያ ደንብ (Bylaw PDF)", "file": ""},
    {"label": "መመሪያ 1፦ የቁጠባ መመሪያ (PDF)", "file": ""},
    {"label": "መመሪያ 2፦ የብድር መመሪያ (PDF)", "file": ""},
    {"label": "መመሪያ 3፦ የዕጣና ትርፍ ክፍፍል መመሪያ (PDF)", "file": ""},
  ];

  static final List<Member> members = [
    Member(
      memberId: "MLK/SAV/00001", name: "መላክ ተካልኝ እንየው", gender: "ወንድ",
      dob: "1988-05-12", nationality: "ኢትዮጵያዊ", address: "አዲስ አበባ፣ ለሚ ኩራ፣ ወረዳ 10",
      faydaId: "1234 5678 9012 3456", faydaVerified: true, initialPaymentVerified: true,
      phone: "+251920714309", pin: "1234", status: "Active",
    ),
  ];

  static final List<TxItem> txs = [];
  static final List<LoanReq> loans = [];
  static final List<OrgLedgerItem> orgLedger = [];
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
