import 'package:flutter/material.dart';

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
  AppStore._internal();

  // 1. ቋንቋ መቆጣጠሪያ (Global Language State)
  bool _isAmharic = true;
  bool get isAmharic => _isAmharic;

  void toggleLanguage(bool value) {
    _isAmharic = value;
    notifyListeners();
  }

  String tr(String am, String en) => _isAmharic ? am : en;

  // 2. የግላዊነት ቅንብር (Privacy / Hide Balance)
  bool _hideBalance = false;
  bool get hideBalance => _hideBalance;

  void toggleHideBalance(bool value) {
    _hideBalance = value;
    notifyListeners();
  }

  String formatMoney(double amount) {
    if (_hideBalance) return '****';
    return '${amount.toStringAsFixed(2)} ${tr("ብር", "ETB")}';
  }

  // 3. የአባል መረጃ እና PIN
  String memberName = 'ካሲም አደም';
  String memberId = 'MS-0142';
  String memberPhone = '+251 911 00 00 00';
  String memberPin = '1234';
  double memberSavings = 45000.0;
  double memberShares = 15000.0;
  double memberLoan = 20000.0;

  bool changePin(String oldPin, String newPin) {
    if (oldPin == memberPin && newPin.length >= 4) {
      memberPin = newPin;
      notifyListeners();
      return true;
    }
    return false;
  }

  // 4. የማኅበሩ አጠቃላይ ካፒታል ዝርዝር
  double registrationFee = 45000.0;
  double disbursedLoans = 8200000.0;
  double repaidLoans = 4150000.0;
  double collectedInterest = 680000.0;
  double otherIncome = 32000.0;
  double profitDividend = 590000.0;

  double get totalCapital =>
      registrationFee + repaidLoans + collectedInterest + otherIncome + profitDividend;

  // 5. የማኅበሩ ወጪዎች ዝርዝር (Expense List)
  final List<ExpenseItem> expenses = [
    ExpenseItem(
      reason: 'የቢሮ ኪራይ (Office Rent)',
      amount: 15000.0,
      authorizedBy: 'ሥራ አስኪያጅ',
      date: '2026-12-01',
    ),
  ];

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
}
