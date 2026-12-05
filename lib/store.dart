import 'dart:convert';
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
  bool faydaVerified;
  String pin;
  String status;

  String kinName;
  String kinRel;
  String kinDob;
  int kinAge;
  String kinGender;
  String kinFaydaId;
  String kinPhone;
  String kinFaydaFrontPhoto;
  String kinFaydaBackPhoto;

  double savings;
  double shares;
  double monthlyPlan;
  double loanTaken;
  double loanPaid;
  double dividend;
  int savingMonthsCount;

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
    this.faydaFrontPhoto = '',
    this.faydaBackPhoto = '',
    this.faydaVerified = true,
    required this.pin,
    this.status = 'Active',
    required this.kinName,
    required this.kinRel,
    required this.kinDob,
    required this.kinAge,
    required this.kinGender,
    required this.kinFaydaId,
    required this.kinPhone,
    this.kinFaydaFrontPhoto = '',
    this.kinFaydaBackPhoto = '',
    this.savings = 0,
    this.shares = 0,
    this.monthlyPlan = 500,
    this.loanTaken = 0,
    this.loanPaid = 0,
    this.dividend = 0,
    this.savingMonthsCount = 6,
  });

  double get savingsInterest5Percent => savings * 0.05;
  double get loanCapacity => savings * 3.0;
  double get remainingLoan => (loanTaken - loanPaid) > 0 ? (loanTaken - loanPaid) : 0;
  double get totalWealth => savings + shares + savingsInterest5Percent + dividend;
}

class PaymentReceipt {
  final String id;
  final String memberId;
  final String memberName;
  final String type;
  final double amount;
  final String receiptNumber;
  final String paymentDate;
  final String photoPath;
  String status;

  PaymentReceipt({
    required this.id,
    required this.memberId,
    required this.memberName,
    required this.type,
    required this.amount,
    required this.receiptNumber,
    required this.paymentDate,
    this.photoPath = '',
    this.status = 'Pending',
  });
}

class LoanRequestModel {
  final String id;
  final String memberId;
  final String memberName;
  final double amount;
  final int durationMonths;
  final String purpose;
  final String collateralType;
  final String guarantorId;
  final String guarantorName;
  String guarantorStatus;
  String adminStatus;
  final String createdAt;

  LoanRequestModel({
    required this.id,
    required this.memberId,
    required this.memberName,
    required this.amount,
    required this.durationMonths,
    required this.purpose,
    required this.collateralType,
    this.guarantorId = '',
    this.guarantorName = '',
    this.guarantorStatus = 'Not Required',
    this.adminStatus = 'Pending',
    required this.createdAt,
  });

  double get principal => amount;
  int get months => durationMonths;
}

class SocietyExpense {
  final String id;
  final String reason;
  final double amount;
  final String date;

  SocietyExpense({
    required this.id,
    required this.reason,
    required this.amount,
    required this.date,
  });
}

class AppStore extends ChangeNotifier {
  AppStore._internal() {
    _seedInitialData();
  }
  static final AppStore instance = AppStore._internal();

  bool isAmharic = true;
  bool hideBalances = false;
  bool isAdminLoggedIn = false;
  String? currentMemberId;

  final List<MemberModel> members = [];
  final List<PaymentReceipt> receipts = [];
  final List<LoanRequestModel> loanRequests = [];
  final List<SocietyExpense> expenses = [];
  final List<Map<String, String>> announcements = [];
  final Map<String, String> uploadedPdfs = {};

  void _seedInitialData() {
    members.addAll([
      MemberModel(
        memberId: 'MLK/SAV/00001',
        fullName: '釆犪墵釅� 釆ㄡ墵釈� 釄炨垕',
        dob: '15/Mar/1992',
        age: 34,
        gender: '釈堘姇釈�',
        nationality: '釆⑨壍釈尩釈媻 (Ethiopian)',
        faydaId: '4589-2310-8874',
        phone: '+251911223344',
        address: '釆犪嫴釄� 釆犪墵釅ａ崳 釅︶垖 釆�/釆ㄡ壈釄�',
        jobSector: '釈ㄡ實釄� 釄メ埆',
        faydaVerified: true,
        pin: '1234',
        status: 'Active',
        kinName: '釅滇實釄滇壍 釆ㄡ墵釈� 釄炨垕',
        kinRel: '釆メ垍釅�',
        kinDob: '22/Oct/1996',
        kinAge: 30,
        kinGender: '釄瘁壍',
        kinFaydaId: '7741-9023-1145',
        kinPhone: '+251922334455',
        savings: 15000,
        shares: 5000,
        monthlyPlan: 1500,
        loanTaken: 10000,
        loanPaid: 4000,
        dividend: 850,
        savingMonthsCount: 10,
      ),
      MemberModel(
        memberId: 'MLK/SAV/00002',
        fullName: '釄搬垕釄涐媻釅� 釅翅嫲釄� 釋堘墺釄�',
        dob: '08/Jul/1994',
        age: 32,
        gender: '釄瘁壍',
        nationality: '釆⑨壍釈尩釈媻 (Ethiopian)',
        faydaId: '8821-5409-3312',
        phone: '+251912345678',
        address: '釆犪嫴釄� 釆犪墵釅ａ崳 釈ㄡ姭 釆�/釆ㄡ壈釄�',
        jobSector: '釈ㄡ垬釆曖實釄メ壍 釄犪埆釅搬姏',
        faydaVerified: true,
        pin: '2222',
        status: 'Active',
        kinName: '釈翅媻釅� 釅翅嫲釄� 釋堘墺釄�',
        kinRel: '釈堘姇釈滇垵',
        kinDob: '12/Jan/1990',
        kinAge: 36,
        kinGender: '釈堘姇釈�',
        kinFaydaId: '3319-7845-6620',
        kinPhone: '+251913456789',
        savings: 24000,
        shares: 8000,
        monthlyPlan: 2000,
        loanTaken: 0,
        loanPaid: 0,
        dividend: 1200,
        savingMonthsCount: 12,
      ),
    ]);

    receipts.addAll([
      PaymentReceipt(
        id: 'REC-1001',
        memberId: 'MLK/SAV/00001',
        memberName: '釆犪墵釅� 釆ㄡ墵釈� 釄炨垕',
        type: 'Regular Savings',
        amount: 1500,
        receiptNumber: 'FT260918821',
        paymentDate: '2026-11-28',
        status: 'Approved',
      ),
      PaymentReceipt(
        id: 'REC-1002',
        memberId: 'MLK/SAV/00001',
        memberName: '釆犪墵釅� 釆ㄡ墵釈� 釄炨垕',
        type: 'Buy Shares',
        amount: 2000,
        receiptNumber: 'FT260919942',
        paymentDate: '2026-12-01',
        status: 'Approved',
      ),
    ]);

    announcements.add({
      'title': '釋犪墔釄嬦垕 釋夅墸釆� 釆メ姄 釈ㄡ壍釄崓 釆崓釐嶀垗 釄涐埖釅翅媹釅傖嫬',
      'date': '2026-12-05',
      'body': '釈嶀嫷 釈ㄡ垬釄嶀垥釅� 釅佱尃釅ａ姄 釅メ嫷釄� 釄涐妳釅犪埈 釆犪墸釄嬦壍釐� 釈ㄡ嫇釄樶壉 釈ㄡ壍釄崓 釈滇埈釄� 釄滇垖釅� 釅搬尃釆撫墔釅� 釅犪嫧釆犪墸釄嬦壍 釄傖埑釅� 釋堘墷 釄樶嫲釄ㄡ寜釆� 釆メ姄釄翅媿釅冡垐釆曖崲',
    });
  }

  String tr(String am, String en) => isAmharic ? am : en;

  void toggleLanguage() {
    isAmharic = !isAmharic;
    notifyListeners();
  }

  void toggleHideBalances() {
    hideBalances = !hideBalances;
    notifyListeners();
  }

  MemberModel? get currentMember {
    if (currentMemberId == null) return null;
    try {
      return members.firstWhere((m) => m.memberId == currentMemberId);
    } catch (_) {
      return members.isNotEmpty ? members.first : null;
    }
  }

  List<MemberModel> get activeMembers =>
      members.where((m) => m.status == 'Active').toList();

  List<MemberModel> get pendingMembers =>
      members.where((m) => m.status == 'Pending').toList();

  double get totalSocietySavings =>
      members.fold(0.0, (sum, m) => sum + m.savings);

  double get totalSocietyShares =>
      members.fold(0.0, (sum, m) => sum + m.shares);

  double get totalServiceFeeIncome =>
      members.fold(0.0, (sum, m) => sum + (m.savingMonthsCount * 30.0));

  double get totalDistributedLoans =>
      members.fold(0.0, (sum, m) => sum + m.remainingLoan);

  double get totalSocietyExpenses =>
      expenses.fold(0.0, (sum, e) => sum + e.amount);

  double get totalExpenses => totalSocietyExpenses;

  double get netSocietyCapital =>
      (totalSocietySavings + totalSocietyShares + totalServiceFeeIncome) -
      totalSocietyExpenses;

  bool login(String identifier, String pin) {
    final cleanId = identifier.trim();
    final cleanPin = pin.trim();

    if ((cleanId.toLowerCase() == 'admin' || cleanId == '0920714309') &&
        cleanPin == '0000') {
      isAdminLoggedIn = true;
      currentMemberId = members.isNotEmpty ? members.first.memberId : null;
      notifyListeners();
      return true;
    }

    for (final m in members) {
      if ((m.memberId.toLowerCase() == cleanId.toLowerCase() ||
              m.phone == cleanId ||
              m.phone.endsWith(cleanId)) &&
          m.pin == cleanPin) {
        isAdminLoggedIn = false;
        currentMemberId = m.memberId;
        notifyListeners();
        return true;
      }
    }
    return false;
  }

  void logout() {
    isAdminLoggedIn = false;
    currentMemberId = null;
    notifyListeners();
  }

  void registerMember(MemberModel member) {
    members.add(member);
    currentMemberId = member.memberId;
    isAdminLoggedIn = false;
    notifyListeners();
  }

  void approveMember(String memberId) {
    final idx = members.indexWhere((m) => m.memberId == memberId);
    if (idx != -1) {
      members[idx].status = 'Active';
      notifyListeners();
    }
  }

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
    required double savings,
    required double shares,
    required double dividend,
    required String kinName,
    required String kinRel,
    required String kinPhone,
  }) {
    final idx = members.indexWhere((m) => m.memberId == memberId);
    if (idx != -1) {
      final m = members[idx];
      m.fullName = fullName;
      m.phone = phone;
      m.address = address;
      m.gender = gender;
      m.age = age;
      m.jobSector = jobSector;
      m.status = status;
      m.pin = pin;
      m.savings = savings;
      m.shares = shares;
      m.dividend = dividend;
      m.kinName = kinName;
      m.kinRel = kinRel;
      m.kinPhone = kinPhone;
      notifyListeners();
    }
  }

  void changeMemberPin(String memberId, String newPin) {
    final idx = members.indexWhere((m) => m.memberId == memberId);
    if (idx != -1) {
      members[idx].pin = newPin;
      notifyListeners();
    }
  }

  void submitReceipt(PaymentReceipt receipt) {
    receipts.insert(0, receipt);
    notifyListeners();
  }

  void approveReceipt(String receiptId) {
    final rIdx = receipts.indexWhere((r) => r.id == receiptId);
    if (rIdx == -1) return;
    final r = receipts[rIdx];
    if (r.status == 'Approved') return;
    r.status = 'Approved';

    final mIdx = members.indexWhere((m) => m.memberId == r.memberId);
    if (mIdx != -1) {
      final m = members[mIdx];
      final t = r.type.toLowerCase();
      if (t.contains('saving') || t.contains('釅佱尃釅�')) {
        m.savings += r.amount;
        m.savingMonthsCount += 1;
      } else if (t.contains('share') || t.contains('釄坚埈') || t.contains('釈曖專')) {
        m.shares += r.amount;
      } else if (t.contains('loan') || t.contains('釅メ嫷釄�')) {
        m.loanPaid += r.amount;
      }
    }
    notifyListeners();
  }

  void rejectReceipt(String receiptId) {
    final rIdx = receipts.indexWhere((r) => r.id == receiptId);
    if (rIdx != -1) {
      receipts[rIdx].status = 'Rejected';
      notifyListeners();
    }
  }

  void submitLoanRequest(LoanRequestModel req) {
    loanRequests.insert(0, req);
    notifyListeners();
  }

  void respondToGuarantorRequest(String loanId, bool accept) {
    final idx = loanRequests.indexWhere((l) => l.id == loanId);
    if (idx != -1) {
      loanRequests[idx].guarantorStatus = accept ? 'Approved' : 'Rejected';
      if (!accept) {
        loanRequests[idx].adminStatus = 'Rejected by Guarantor';
      }
      notifyListeners();
    }
  }

  void approveLoanByAdmin(String loanId) {
    final idx = loanRequests.indexWhere((l) => l.id == loanId);
    if (idx == -1) return;
    final loan = loanRequests[idx];
    if (loan.adminStatus == 'Approved') return;
    loan.adminStatus = 'Approved';

    final mIdx = members.indexWhere((m) => m.memberId == loan.memberId);
    if (mIdx != -1) {
      members[mIdx].loanTaken += loan.amount;
    }
    notifyListeners();
  }

  void approveLoan(String loanId) => approveLoanByAdmin(loanId);

  void rejectLoanByAdmin(String loanId) {
    final idx = loanRequests.indexWhere((l) => l.id == loanId);
    if (idx != -1) {
      loanRequests[idx].adminStatus = 'Rejected';
      notifyListeners();
    }
  }

  void rejectLoan(String loanId) => rejectLoanByAdmin(loanId);

  void addSocietyExpense(String reason, double amount) {
    expenses.insert(
      0,
      SocietyExpense(
        id: 'EXP-${DateTime.now().millisecondsSinceEpoch}',
        reason: reason,
        amount: amount,
        date: DateTime.now().toString().split(' ').first,
      ),
    );
    notifyListeners();
  }

  void recordSocietyExpense(String reason, double amount) =>
      addSocietyExpense(reason, amount);

  void addAnnouncement(String title, String body) {
    announcements.insert(0, {
      'title': title,
      'date': DateTime.now().toString().split(' ').first,
      'body': body,
    });
    notifyListeners();
  }

  void postAnnouncement(String title, [String body = '']) =>
      addAnnouncement(title, body.isEmpty ? title : body);

  void uploadPdfDocument(String docKey, String fileName) {
    uploadedPdfs[docKey] = fileName;
    notifyListeners();
  }

  String importExcelAndSync(List<int> bytes) {
    int updatedCount = 0;
    try {
      final excel = Excel.decodeBytes(bytes);
      for (final table in excel.tables.keys) {
        final sheet = excel.tables[table];
        if (sheet == null) continue;
        for (int rowIndex = 1; rowIndex < sheet.maxRows; rowIndex++) {
          final row = sheet.rows[rowIndex];
          if (row.isEmpty) continue;
          final idVal = row[0]?.value?.toString().trim() ?? '';
          if (idVal.isEmpty) continue;

          final mIdx = members.indexWhere(
            (m) => m.memberId.toLowerCase() == idVal.toLowerCase(),
          );
          if (mIdx != -1) {
            final m = members[mIdx];
            if (row.length > 2 && row[2]?.value != null) {
              final sav = double.tryParse(row[2]!.value.toString());
              if (sav != null) m.savings = sav;
            }
            if (row.length > 3 && row[3]?.value != null) {
              final shr = double.tryParse(row[3]!.value.toString());
              if (shr != null) m.shares = shr;
            }
            if (row.length > 4 && row[4]?.value != null) {
              final ln = double.tryParse(row[4]!.value.toString());
              if (ln != null) m.loanTaken = ln;
            }
            if (row.length > 5 && row[5]?.value != null) {
              final div = double.tryParse(row[5]!.value.toString());
              if (div != null) m.dividend = div;
            }
            updatedCount++;
          }
        }
      }
      notifyListeners();
      return tr(
        '釈‥xcel 釄樶埁釋� 釅搬姁釅メ墻 釈�$updatedCount 釆犪墸釄嬦壍 釄傖埑釅� 釆メ姄 釈ㄡ垱釆呩墵釄� 釆崚釅翅垗 釅搬嫎釄濁姉釄�!',
        'Excel synced! Updated $updatedCount members & society capital.',
      );
    } catch (e) {
      return tr(
        '釈‥xcel 釐嬦嫮釄夅姇 釄涐姇釅犪墺 釆犪垗釅搬壔釄堘垵釐� 釅滇姯釆垐釆� .xlsx/.xlsm 釄樶垎釆戓姇 釈埁釋嬦實釋♂崲',
        'Could not parse Excel file. Ensure valid .xlsx/.xlsm format.',
      );
    }
  }

  String generateCsvReport(String category) {
    final buffer = StringBuffer();
    buffer.writeln('MemberID,FullName,Phone,Savings,Shares,LoanTaken,LoanPaid,Dividend');
    for (final m in members) {
      buffer.writeln(
        '${m.memberId},"${m.fullName}",${m.phone},${m.savings},${m.shares},${m.loanTaken},${m.loanPaid},${m.dividend}',
      );
    }
    return base64Encode(utf8.encode(buffer.toString()));
  }
}
