import 'package:flutter/material.dart';

class Member {
  String memberId, name, dob, gender, maritalStatus, phone, faydaId, region, subCity, woreda;
  String orgName, jobTitle, beneficiaryName, beneficiaryRel, pin, status;
  bool faydaVerified;
  double monthlyIncome, monthlyPlan, regSav, volSav, childSav, loanBal;
  int shares;

  Member({
    required this.memberId, required this.name, this.dob = '', this.gender = 'ወንድ',
    this.maritalStatus = 'ያላገባ/ች', required this.phone, this.faydaId = '', this.faydaVerified = false,
    this.region = 'አዲስ አበባ', this.subCity = '', this.woreda = '',
    this.orgName = '', this.jobTitle = '', this.beneficiaryName = '', this.beneficiaryRel = '',
    required this.pin, this.status = 'Active', this.monthlyIncome = 0,
    this.monthlyPlan = 500, this.regSav = 0, this.volSav = 0, this.childSav = 0, this.shares = 0, this.loanBal = 0,
  });
}

class TxItem {
  String memberName, phone, category, savingType, refId, screenshotPath, status, date;
  double savingAmount, serviceFee;

  String get type => category;
  double get amount => savingAmount;

  TxItem({
    required this.memberName, required this.phone, required this.category,
    this.savingType = 'መደበኛ ቁጠባ', required this.savingAmount, this.serviceFee = 0,
    required this.refId, this.screenshotPath = '', this.status = 'Pending', this.date = '2019 ዓ.ም',
  });
}

class LoanReq {
  String memberName, memberId, phone, jobType, housingType, purpose, guarantor, hasOtherDebt, status;
  double amount, netSalary;
  int months;
  LoanReq({
    required this.memberName, required this.memberId, required this.phone,
    required this.amount, required this.months, required this.purpose,
    required this.guarantor, this.jobType = 'የግል ድርጅት', this.housingType = 'የኪራይ',
    this.netSalary = 0, this.hasOtherDebt = 'የለም', this.status = 'Pending',
  });
}

class AppStore {
  static final ValueNotifier<bool> isAmharic = ValueNotifier<bool>(true);

  static int totalOrgMembers = 150;
  static double totalOrgCapital = 1250000;
  static double totalOrgSavings = 850000;
  static double totalOrgLoans = 600000;
  static double totalServiceFeesCollected = 0;

  static final List<Member> members = [
    Member(
      memberId: "MLK-001", name: "መላክ ተካልኝ እንየው", dob: "1988-05-12", gender: "ወንድ",
      phone: "+251920714309", faydaId: "1234 5678 9012 3456", faydaVerified: true,
      region: "አዲስ አበባ", subCity: "ለሚ ኩራ", woreda: "ወረዳ 10",
      orgName: "መልሕቅ SACCO", jobTitle: "አስተዳዳሪ", beneficiaryName: "ቤተሰብ",
      beneficiaryRel: "ወላጅ", pin: "1234", status: "Active",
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
      if (p.length >= 8) {
        String ph = p.elementAt(3).trim();
        if (ph.startsWith('0')) ph = '+251${ph.substring(1)}';
        final fid = p.elementAt(4).trim();
        final idx = members.indexWhere((m) => m.phone == ph);
        final m = Member(
          memberId: p.elementAt(0).trim(), name: p.elementAt(1).trim(), gender: p.elementAt(2).trim(),
          phone: ph, faydaId: fid, faydaVerified: fid.replaceAll(' ', '').length == 16, pin: p.elementAt(5).trim(),
          regSav: double.tryParse(p.elementAt(6).trim()) ?? 0,
          shares: int.tryParse(p.elementAt(7).trim()) ?? 0,
          loanBal: p.length > 8 ? (double.tryParse(p.elementAt(8).trim()) ?? 0) : 0,
          status: 'Active',
        );
        if (idx >= 0) { members.removeAt(idx); members.insert(idx, m); } else { members.add(m); }
        count++;
      }
    }
    return count;
  }
}
// END_STORE
