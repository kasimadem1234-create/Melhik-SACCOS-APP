import 'package:flutter/material.dart';

class Member {
  String memberId, name, gender, fatherName, motherName, dob, email, region, subCity, woreda;
  String idType, faydaId, phone, joinDate, eduLevel, eduField, incomeSource, kinName, kinPhone, status, ecYear;
  String pin;
  bool faydaVerified;
  double regFeePaid, monthlyPlan, regSav, loanBal;
  int shares;
  List<double> monthlyDeposits;

  String get orgName => incomeSource;
  String get beneficiaryName => kinName;

  Member({
    required this.memberId, required this.name, this.gender = 'ወንድ', this.fatherName = '',
    this.motherName = '', this.dob = '', this.email = '', this.region = 'አዲስ አበባ',
    this.subCity = '', this.woreda = '', this.idType = 'ፋይዳ (Fayda)', this.faydaId = '',
    this.faydaVerified = false, required this.phone, this.joinDate = '2019 ዓ.ም',
    this.eduLevel = '', this.eduField = '', this.incomeSource = '', this.kinName = '',
    this.kinPhone = '', required this.pin, this.status = 'Active', this.ecYear = '2019 E.C.',
    this.regFeePaid = 1000, this.monthlyPlan = 500, this.regSav = 0, this.shares = 0, this.loanBal = 0,
    List<double>? months,
  }) : monthlyDeposits = months ?? List.filled(12, 0.0);

  double get savingsInterest5 => regSav * 0.05;
  double get totalWithInterest => regSav + savingsInterest5;
  double get shareValue => shares * 1000.0;
}

class TxItem {
  String memberName, phone, category, savingType, refId, screenshotPath, status, date;
  int monthIndex;
  double savingAmount, serviceFee;

  String get type => category;
  double get amount => savingAmount;

  TxItem({
    required this.memberName, required this.phone, required this.category,
    this.savingType = 'መደበኛ ቁጠባ', this.monthIndex = 0, required this.savingAmount,
    this.serviceFee = 0, required this.refId, this.screenshotPath = '',
    this.status = 'Pending', this.date = '2019 ዓ.ም',
  });
}

class LoanReq {
  String appId, memberName, memberId, phone, loanType, purpose, guarantor, collateral, status;
  double amount, monthlyIncome, monthlyExpense;
  int months;

  double get repaymentCapacity => monthlyIncome - monthlyExpense;

  LoanReq({
    required this.appId, required this.memberName, required this.memberId, required this.phone,
    this.loanType = 'መደበኛ ብድር', required this.amount, required this.months,
    required this.purpose, this.monthlyIncome = 0, this.monthlyExpense = 0,
    required this.guarantor, this.collateral = 'የአባል ዋስትና', this.status = 'Pending',
  });
}

class AppStore {
  static final ValueNotifier<bool> isAmharic = ValueNotifier<bool>(true);

  static const List<String> ethMonths = [
    "መስከረም", "ጥቅምት", "ኅዳር", "ታኅሳስ", "ጥር", "የካቲት",
    "መጋቢት", "ሚያዝያ", "ግንቦት", "ሰኔ", "ሐምሌ", "ነሐሴ"
  ];

  static int totalOrgMembers = 150;
  static double totalOrgCapital = 1250000;
  static double totalOrgSavings = 850000;
  static double totalOrgLoans = 600000;
  static double totalServiceFeesCollected = 0;

  static final List<Member> members = [
    Member(
      memberId: "MLK/SAV/00001", name: "መላክ ተካልኝ እንየው", gender: "ወንድ",
      fatherName: "ተካልኝ", motherName: "እናት", dob: "1988-05-12",
      region: "አዲስ አበባ", subCity: "ለሚ ኩራ", woreda: "ወረዳ 10",
      faydaId: "1234 5678 9012 3456", faydaVerified: true,
      phone: "+251920714309", pin: "1234", status: "Active",
    ),
  ];

  static final List<TxItem> txs = [];
  static final List<LoanReq> loans = [];
  static Member? currentUser;

  static bool isAdmin() => currentUser?.phone == "+251920714309";

  static int importFromCsv(String csvText) {
    int count = 0;
    for (var line in csvText.split('\n')) {
      final p = line.trim().split(',');
      if (p.length >= 13 && p.elementAt(0).contains('MLK')) {
        String ph = p.elementAt(12).trim();
        if (ph.startsWith('0')) ph = '+251${ph.substring(1)}';
        if (!ph.startsWith('+')) ph = '+251$ph';
        final fid = p.elementAt(11).trim();
        final idx = members.indexWhere((m) => m.phone == ph);
        final m = Member(
          memberId: p.elementAt(0).trim(), name: p.elementAt(1).trim(), gender: p.elementAt(2).trim(),
          fatherName: p.elementAt(3).trim(), motherName: p.elementAt(4).trim(), dob: p.elementAt(5).trim(),
          email: p.elementAt(6).trim(), region: p.elementAt(7).trim(), subCity: p.elementAt(8).trim(),
          woreda: p.elementAt(9).trim(), idType: p.elementAt(10).trim(), faydaId: fid,
          faydaVerified: fid.replaceAll(' ', '').length == 16, phone: ph,
          shares: p.length > 15 ? (int.tryParse(p.elementAt(15).trim()) ?? 0) : 0,
          regSav: p.length > 16 ? (double.tryParse(p.elementAt(16).trim()) ?? 0) : 0,
          pin: "1234", status: 'Active',
        );
        if (idx >= 0) { members.removeAt(idx); members.insert(idx, m); } else { members.add(m); }
        count++;
      }
    }
    return count;
  }
}
// END_STORE
