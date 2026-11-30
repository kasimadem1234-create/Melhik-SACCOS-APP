class Member {
  String memberId, name, fatherName, grandName, gender, phone, altPhone, faydaId, job, nextOfKin, pin, status;
  double monthlyPlan, regSav, volSav, loanBal;
  int shares;

  Member({
    required this.memberId, required this.name, this.fatherName = '', this.grandName = '',
    this.gender = 'Male', required this.phone, this.altPhone = '', this.faydaId = '',
    this.job = '', this.nextOfKin = '', required this.pin, this.status = 'Active',
    this.monthlyPlan = 500, this.regSav = 0, this.volSav = 0, this.shares = 0, this.loanBal = 0,
  });
}

class TxItem {
  String memberName, phone, type, refId, status;
  double amount;
  TxItem(this.memberName, this.phone, this.type, this.amount, this.refId, {this.status = 'Pending'});
}

class LoanReq {
  String memberName, phone, guarantor, status;
  double amount;
  LoanReq(this.memberName, this.phone, this.amount, this.guarantor, {this.status = 'Pending'});
}

class AppStore {
  // የማኅበሩ አጠቃላይ መረጃ (በአድሚን የሚሻሻል)
  static int totalOrgMembers = 150;
  static double totalOrgCapital = 1250000;
  static double totalOrgSavings = 850000;
  static double totalOrgLoans = 600000;

  static final List<Member> members = [
    Member(memberId: "MLK-001", name: "መላክ", fatherName: "ተካልኝ", grandName: "እንየው", phone: "0920714309", pin: "1234", status: "Active"),
  ];

  static final List<TxItem> txs = [];
  static final List<LoanReq> loans = [];
  static Member? currentUser;

  static bool isAdmin() => currentUser?.phone == "0920714309";

  // ከExcel (CSV) የሚመጣ መረጃ መጫኛ (ቅርጸት: መለያ,ስም,ስልክ,PIN,ቁጠባ,ሼር,ብድር)
  static int importFromCsv(String csvText) {
    int count = 0;
    for (var line in csvText.split('\n')) {
      final p = line.trim().split(',');
      if (p.length >= 6 && p[2].startsWith('09')) {
        final idx = members.indexWhere((m) => m.phone == p[2].trim());
        final m = Member(
          memberId: p[0].trim(), name: p[1].trim(), phone: p[2].trim(), pin: p[3].trim(),
          regSav: double.tryParse(p[4].trim()) ?? 0,
          shares: int.tryParse(p[5].trim()) ?? 0,
          loanBal: p.length > 6 ? (double.tryParse(p[6].trim()) ?? 0) : 0,
          status: 'Active',
        );
        if (idx >= 0) members[idx] = m; else members.add(m);
        count++;
      }
    }
    return count;
  }
}
// END_STORE
