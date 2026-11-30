class Member {
  String memberId, name, fatherName, grandName, gender, phone, faydaId, job, nextOfKin, pin, status;
  bool faydaVerified;
  double monthlyPlan, regSav, volSav, loanBal;
  int shares;

  Member({
    required this.memberId, required this.name, this.fatherName = '', this.grandName = '',
    this.gender = 'ወንድ (Male)', required this.phone, this.faydaId = '', this.faydaVerified = false,
    this.job = '', this.nextOfKin = '', required this.pin, this.status = 'Active',
    this.monthlyPlan = 500, this.regSav = 0, this.volSav = 0, this.shares = 0, this.loanBal = 0,
  });
}

class TxItem {
  String memberName, phone, type, method, refId, status;
  double amount;
  TxItem(this.memberName, this.phone, this.type, this.amount, this.method, this.refId, {this.status = 'Pending'});
}

class LoanReq {
  String memberName, phone, guarantor, status;
  double amount;
  int months;
  LoanReq(this.memberName, this.phone, this.amount, this.months, this.guarantor, {this.status = 'Pending'});
}

class AppStore {
  static int totalOrgMembers = 150;
  static double totalOrgCapital = 1250000;
  static double totalOrgSavings = 850000;
  static double totalOrgLoans = 600000;

  static final List<Member> members = [
    Member(memberId: "MLK-001", name: "መላክ", fatherName: "ተካልኝ", grandName: "እንየው", gender: "ወንድ (Male)", phone: "+251920714309", faydaId: "1234567890123456", faydaVerified: true, pin: "1234", status: "Active"),
  ];

  static final List<TxItem> txs = [];
  static final List<LoanReq> loans = [];
  static Member? currentUser;

  static bool isAdmin() => currentUser?.phone == "+251920714309" || currentUser?.phone == "0920714309";

  // ቅርጸት: መለያ,ስም,ጾታ,ስልክ(+251...),ፋይዳ(16አሃዝ),PIN,ቁጠባ,ሼር,ብድር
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
          memberId: p.elementAt(0).trim(),
          name: p.elementAt(1).trim(),
          gender: p.elementAt(2).trim(),
          phone: ph,
          faydaId: fid,
          faydaVerified: fid.length == 16,
          pin: p.elementAt(5).trim(),
          regSav: double.tryParse(p.elementAt(6).trim()) ?? 0,
          shares: int.tryParse(p.elementAt(7).trim()) ?? 0,
          loanBal: p.length > 8 ? (double.tryParse(p.elementAt(8).trim()) ?? 0) : 0,
          status: 'Active',
        );
        if (idx >= 0) {
          members.removeAt(idx);
          members.insert(idx, m);
        } else {
          members.add(m);
        }
        count++;
      }
    }
    return count;
  }
}
// END_STORE
