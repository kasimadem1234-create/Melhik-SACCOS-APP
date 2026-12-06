import 'dart:convert';
import 'package:flutter/foundation.dart';

class MemberProfile {
  final String id;
  final String fullName;
  final String phone;
  final String faydaId;
  final String heirName;
  final String heirPhone;
  final String heirFaydaId;
  final String? memberPhotoPath;
  final String? faydaFrontPath;
  final String? faydaBackPath;
  final String? heirFaydaFrontPath;
  final String? heirFaydaBackPath;
  double savingsBalance;
  double shareCapital;
  double loanBalance;
  bool isApproved;
  DateTime joinedDate;

  MemberProfile({
    required this.id,
    required this.fullName,
    required this.phone,
    required this.faydaId,
    required this.heirName,
    required this.heirPhone,
    required this.heirFaydaId,
    this.memberPhotoPath,
    this.faydaFrontPath,
    this.faydaBackPath,
    this.heirFaydaFrontPath,
    this.heirFaydaBackPath,
    this.savingsBalance = 0.0,
    this.shareCapital = 0.0,
    this.loanBalance = 0.0,
    this.isApproved = false,
    DateTime? joinedDate,
  }) : joinedDate = joinedDate ?? DateTime.now();

  Map<String, dynamic> toJson() => {
        'id': id,
        'fullName': fullName,
        'phone': phone,
        'faydaId': faydaId,
        'heirName': heirName,
        'heirPhone': heirPhone,
        'heirFaydaId': heirFaydaId,
        'memberPhotoPath': memberPhotoPath,
        'faydaFrontPath': faydaFrontPath,
        'faydaBackPath': faydaBackPath,
        'heirFaydaFrontPath': heirFaydaFrontPath,
        'heirFaydaBackPath': heirFaydaBackPath,
        'savingsBalance': savingsBalance,
        'shareCapital': shareCapital,
        'loanBalance': loanBalance,
        'isApproved': isApproved,
        'joinedDate': joinedDate.toIso8601String(),
      };

  factory MemberProfile.fromJson(Map<String, dynamic> json) => MemberProfile(
        id: json['id'] ?? '',
        fullName: json['fullName'] ?? '',
        phone: json['phone'] ?? '',
        faydaId: json['faydaId'] ?? '',
        heirName: json['heirName'] ?? '',
        heirPhone: json['heirPhone'] ?? '',
        heirFaydaId: json['heirFaydaId'] ?? '',
        memberPhotoPath: json['memberPhotoPath'],
        faydaFrontPath: json['faydaFrontPath'],
        faydaBackPath: json['faydaBackPath'],
        heirFaydaFrontPath: json['heirFaydaFrontPath'],
        heirFaydaBackPath: json['heirFaydaBackPath'],
        savingsBalance: (json['savingsBalance'] ?? 0).toDouble(),
        shareCapital: (json['shareCapital'] ?? 0).toDouble(),
        loanBalance: (json['loanBalance'] ?? 0).toDouble(),
        isApproved: json['isApproved'] ?? false,
        joinedDate: DateTime.tryParse(json['joinedDate'] ?? '') ?? DateTime.now(),
      );
}

class LedgerTransaction {
  final String id;
  final String memberId;
  final String type; // Deposit, Share, LoanDisbursement, LoanRepayment
  final double amount;
  final DateTime date;
  final String reference;
  final String? receiptImagePath;
  bool verified;

  LedgerTransaction({
    required this.id,
    required this.memberId,
    required this.type,
    required this.amount,
    required this.date,
    required this.reference,
    this.receiptImagePath,
    this.verified = false,
  });
}

class LoanRequest {
  final String id;
  final String memberId;
  final String memberName;
  final double amount;
  final int termMonths;
  final String purpose;
  String status; // Pending, Approved, Rejected
  final DateTime createdAt;

  LoanRequest({
    required this.id,
    required this.memberId,
    required this.memberName,
    required this.amount,
    required this.termMonths,
    required this.purpose,
    this.status = 'Pending',
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();
}

class AppStore extends ChangeNotifier {
  static final AppStore instance = AppStore._internal();
  AppStore._internal() {
    _seedInitialData();
  }

  final List<MemberProfile> _members = [];
  final List<LedgerTransaction> _transactions = [];
  final List<LoanRequest> _loanRequests = [];

  MemberProfile? _currentUser;
  bool _isAdmin = false;
  String _lastSyncSource = 'No file synced yet';
  DateTime? _lastSyncTime;

  List<MemberProfile> get members => List.unmodifiable(_members);
  List<LedgerTransaction> get transactions => List.unmodifiable(_transactions);
  List<LoanRequest> get loanRequests => List.unmodifiable(_loanRequests);
  MemberProfile? get currentUser => _currentUser;
  bool get isAdmin => _isAdmin;
  String get lastSyncSource => _lastSyncSource;
  DateTime? get lastSyncTime => _lastSyncTime;

  void _seedInitialData() {
    final demoMember = MemberProfile(
      id: 'MEM-1001',
      fullName: '釆犪墵釅� 釆ㄡ墵釈� (Abebe Kebede)',
      phone: '0911223344',
      faydaId: '1234-5678-9012-3456',
      heirName: '釅滇嫊釋嶀埖釅� 釆ㄡ墵釈�',
      heirPhone: '0911556677',
      heirFaydaId: '9876-5432-1098-7654',
      savingsBalance: 45000.0,
      shareCapital: 15000.0,
      loanBalance: 10000.0,
      isApproved: true,
    );
    _members.add(demoMember);
    _transactions.addAll([
      LedgerTransaction(
        id: 'TX-001',
        memberId: 'MEM-1001',
        type: 'Deposit',
        amount: 25000.0,
        date: DateTime.now().subtract(const Duration(days: 30)),
        reference: 'CBE-FT24019283',
        verified: true,
      ),
      LedgerTransaction(
        id: 'TX-002',
        memberId: 'MEM-1001',
        type: 'Share',
        amount: 15000.0,
        date: DateTime.now().subtract(const Duration(days: 15)),
        reference: 'CBE-FT24098123',
        verified: true,
      ),
    ]);
  }

  bool login(String phoneOrId, String password) {
    if (phoneOrId.trim().toLowerCase() == 'admin' && password == 'admin123') {
      _isAdmin = true;
      _currentUser = _members.first;
      notifyListeners();
      return true;
    }
    final clean = phoneOrId.trim();
    final found = _members.where((m) => m.phone == clean || m.id == clean).toList();
    if (found.isNotEmpty) {
      _isAdmin = false;
      _currentUser = found.first;
      notifyListeners();
      return true;
    }
    return false;
  }

  void logout() {
    _currentUser = null;
    _isAdmin = false;
    notifyListeners();
  }

  MemberProfile registerMember({
    required String fullName,
    required String phone,
    required String faydaId,
    required String heirName,
    required String heirPhone,
    required String heirFaydaId,
    String? memberPhotoPath,
    String? faydaFrontPath,
    String? faydaBackPath,
    String? heirFaydaFrontPath,
    String? heirFaydaBackPath,
  }) {
    final newId = 'MEM-${1000 + _members.length + 1}';
    final member = MemberProfile(
      id: newId,
      fullName: fullName,
      phone: phone,
      faydaId: faydaId,
      heirName: heirName,
      heirPhone: heirPhone,
      heirFaydaId: heirFaydaId,
      memberPhotoPath: memberPhotoPath,
      faydaFrontPath: faydaFrontPath,
      faydaBackPath: faydaBackPath,
      heirFaydaFrontPath: heirFaydaFrontPath,
      heirFaydaBackPath: heirFaydaBackPath,
      savingsBalance: 0.0,
      shareCapital: 0.0,
      loanBalance: 0.0,
      isApproved: false,
    );
    _members.add(member);
    _currentUser = member;
    _isAdmin = false;
    notifyListeners();
    return member;
  }

  void submitPaymentReceipt({
    required String memberId,
    required String type,
    required double amount,
    required String reference,
    String? receiptImagePath,
  }) {
    _transactions.insert(
      0,
      LedgerTransaction(
        id: 'TX-${DateTime.now().millisecondsSinceEpoch}',
        memberId: memberId,
        type: type,
        amount: amount,
        date: DateTime.now(),
        reference: reference,
        receiptImagePath: receiptImagePath,
        verified: false,
      ),
    );
    notifyListeners();
  }

  void verifyTransaction(String txId) {
    final idx = _transactions.indexWhere((t) => t.id == txId);
    if (idx == -1) return;
    final tx = _transactions[idx];
    if (tx.verified) return;
    tx.verified = true;

    final mIdx = _members.indexWhere((m) => m.id == tx.memberId);
    if (mIdx != -1) {
      final m = _members[mIdx];
      if (tx.type == 'Deposit') {
        m.savingsBalance += tx.amount;
      } else if (tx.type == 'Share') {
        m.shareCapital += tx.amount;
      } else if (tx.type == 'LoanRepayment') {
        m.loanBalance = (m.loanBalance - tx.amount).clamp(0.0, double.infinity);
      }
    }
    notifyListeners();
  }

  void submitLoanRequest({
    required String memberId,
    required double amount,
    required int termMonths,
    required String purpose,
  }) {
    final member = _members.firstWhere((m) => m.id == memberId);
    _loanRequests.insert(
      0,
      LoanRequest(
        id: 'LN-${DateTime.now().millisecondsSinceEpoch}',
        memberId: memberId,
        memberName: member.fullName,
        amount: amount,
        termMonths: termMonths,
        purpose: purpose,
      ),
    );
    notifyListeners();
  }

  void updateLoanStatus(String loanId, String status) {
    final idx = _loanRequests.indexWhere((l) => l.id == loanId);
    if (idx == -1) return;
    final req = _loanRequests[idx];
    req.status = status;
    if (status == 'Approved') {
      final mIdx = _members.indexWhere((m) => m.id == req.memberId);
      if (mIdx != -1) {
        _members[mIdx].loanBalance += req.amount;
      }
    }
    notifyListeners();
  }

  void updateMemberBalances({
    required String memberId,
    double? savings,
    double? shares,
    double? loan,
    bool? isApproved,
  }) {
    final idx = _members.indexWhere((m) => m.id == memberId);
    if (idx == -1) return;
    if (savings != null) _members[idx].savingsBalance = savings;
    if (shares != null) _members[idx].shareCapital = shares;
    if (loan != null) _members[idx].loanBalance = loan;
    if (isApproved != null) _members[idx].isApproved = isApproved;
    notifyListeners();
  }

  /// Auto-Sync parser for imported Excel (.xlsx / .xlsm) or PDF ledger rows
  int syncFromImportedRows(String fileName, List<Map<String, dynamic>> rows) {
    int updatedCount = 0;
    for (final row in rows) {
      final id = (row['id'] ?? row['memberId'] ?? '').toString().trim();
      final phone = (row['phone'] ?? '').toString().trim();
      final idx = _members.indexWhere((m) => m.id == id || (phone.isNotEmpty && m.phone == phone));
      if (idx != -1) {
        if (row.containsKey('savings')) {
          _members[idx].savingsBalance = double.tryParse(row['savings'].toString()) ?? _members[idx].savingsBalance;
        }
        if (row.containsKey('shares')) {
          _members[idx].shareCapital = double.tryParse(row['shares'].toString()) ?? _members[idx].shareCapital;
        }
        if (row.containsKey('loan')) {
          _members[idx].loanBalance = double.tryParse(row['loan'].toString()) ?? _members[idx].loanBalance;
        }
        updatedCount++;
      } else if (id.isNotEmpty && row['fullName'] != null) {
        _members.add(
          MemberProfile(
            id: id,
            fullName: row['fullName'].toString(),
            phone: phone,
            faydaId: (row['faydaId'] ?? '').toString(),
            heirName: (row['heirName'] ?? '').toString(),
            heirPhone: (row['heirPhone'] ?? '').toString(),
            heirFaydaId: (row['heirFaydaId'] ?? '').toString(),
            savingsBalance: double.tryParse((row['savings'] ?? '0').toString()) ?? 0.0,
            shareCapital: double.tryParse((row['shares'] ?? '0').toString()) ?? 0.0,
            loanBalance: double.tryParse((row['loan'] ?? '0').toString()) ?? 0.0,
            isApproved: true,
          ),
        );
        updatedCount++;
      }
    }
    _lastSyncSource = fileName;
    _lastSyncTime = DateTime.now();
    notifyListeners();
    return updatedCount;
  }

  String exportLedgerJson() {
    return jsonEncode(_members.map((m) => m.toJson()).toList());
  }

  List<LedgerTransaction> transactionsForMember(String memberId) {
    return _transactions.where((t) => t.memberId == memberId).toList();
  }
}
