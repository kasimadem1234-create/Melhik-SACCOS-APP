import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class Member {
  String memberId, name, gender, fatherName, motherName, dob, region, subCity, woreda;
  String faydaId, phone, incomeSource, kinName, kinPhone, pin, status, ecYear;
  bool faydaVerified;
  double monthlyPlan, regSav, loanTaken, loanPaid, dividendEarned;
  int shares;

  String get orgName => incomeSource;
  String get beneficiaryName => kinName;

  Member({
    required this.memberId, required this.name, this.gender = 'ወንድ', this.fatherName = '',
    this.motherName = '', this.dob = '', this.region = 'አዲስ አበባ', this.subCity = '',
    this.woreda = '', this.faydaId = '', this.faydaVerified = false, required this.phone,
    this.incomeSource = '', this.kinName = '', this.kinPhone = '', required this.pin,
    this.status = 'Active', this.ecYear = '2019 E.C.', this.monthlyPlan = 500,
    this.regSav = 0, this.shares = 0, this.loanTaken = 0, this.loanPaid = 0, this.dividendEarned = 0,
  });

  double get loanBal => (loanTaken - loanPaid).clamp(0, 9999999);
  double get savingsInterest5 => regSav * 0.05;
  double get totalWithInterest => regSav + savingsInterest5;
  double get shareValue => shares * 1000.0;
  double get loanCapacity => ((regSav * 3) > 100000 ? 100000 : (regSav * 3)).toDouble();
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

class AppStore {
  static final ValueNotifier<bool> isAmharic = ValueNotifier<bool>(true);
  static String t(String amText, String enText) => isAmharic.value ? amText : enText;

  static int totalOrgMembers = 150;
  static double totalOrgCapital = 1250000;
  static double totalOrgSavings = 850000;
  static double totalOrgLoans = 600000;
  static double totalServiceFeesCollected = 0;

  // Online Cloud Sync Endpoint (ለቀጥታ የመስመር ላይ መረጃ ማሰራጫ)
  static String cloudSyncUrl = "https://jsonblob.com";
  static String lastSyncTime = "ያልተመሳሰለ (Local)";

  static final List<Member> members = [
    Member(
      memberId: "MLK/SAV/00001", name: "መላክ ተካልኝ እንየው", gender: "ወንድ",
      fatherName: "ተካልኝ", dob: "1988-05-12", region: "አዲስ አበባ", subCity: "ለሚ ኩራ",
      woreda: "ወረዳ 10", faydaId: "1234 5678 9012 3456", faydaVerified: true,
      phone: "+251920714309", pin: "1234", status: "Active",
    ),
  ];

  static final List<TxItem> txs = [];
  static final List<LoanReq> loans = [];
  static Member? currentUser;

  static bool isAdmin() => currentUser?.phone == "+251920714309";

  // ቅርጸት: መለያ,ሙሉ_ስም,ጾታ,ስልክ,ፋይዳ,ቁጠባ,ሼር_ብዛት,የተወሰደ_ብድር,የተከፈለ_ብድር,የትርፍ_ድርሻ
  static int importFromCsv(String csvText) {
    int count = 0;
    for (var line in csvText.split('\n')) {
      final p = line.trim().split(',');
      if (p.length >= 6 && p.elementAt(0).contains('MLK')) {
        String ph = p.elementAt(3).trim();
        if (ph.startsWith('0')) ph = '+251${ph.substring(1)}';
        if (!ph.startsWith('+')) ph = '+251$ph';
        final fid = p.elementAt(4).trim();
        final idx = members.indexWhere((m) => m.phone == ph);
        final m = Member(
          memberId: p.elementAt(0).trim(),
          name: p.elementAt(1).trim(),
          gender: p.elementAt(2).trim(),
          phone: ph,
          faydaId: fid,
          faydaVerified: fid.replaceAll(' ', '').length >= 12,
          regSav: double.tryParse(p.elementAt(5).trim()) ?? 0,
          shares: p.length > 6 ? (int.tryParse(p.elementAt(6).trim()) ?? 0) : 0,
          loanTaken: p.length > 7 ? (double.tryParse(p.elementAt(7).trim()) ?? 0) : 0,
          loanPaid: p.length > 8 ? (double.tryParse(p.elementAt(8).trim()) ?? 0) : 0,
          dividendEarned: p.length > 9 ? (double.tryParse(p.elementAt(9).trim()) ?? 0) : 0,
          pin: "1234",
          status: 'Active',
        );
        if (idx >= 0) { members.removeAt(idx); members.insert(idx, m); } else { members.add(m); }
        count++;
      }
    }
    return count;
  }

  static Future<bool> syncOnline() async {
    try {
      final payload = jsonEncode({
        "orgMembers": totalOrgMembers,
        "orgCapital": totalOrgCapital,
        "updatedAt": DateTime.now().toIso8601String(),
      });
      await http.post(Uri.parse(cloudSyncUrl), headers: {"Content-Type": "application/json"}, body: payload).timeout(const Duration(seconds: 6));
      lastSyncTime = "${DateTime.now().hour}:${DateTime.now().minute.toString().padLeft(2, '0')} (Online ✓)";
      return true;
    } catch (_) {
      lastSyncTime = "Offline Saved";
      return false;
    }
  }
}
// END_STORE
