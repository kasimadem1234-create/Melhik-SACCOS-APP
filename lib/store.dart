class Member {
  String name, phone, pin, idNum, status;
  double regSav, volSav, loanBal;
  int shares;
  Member(this.name, this.phone, this.pin, this.idNum, {this.status = 'Active', this.regSav = 0, this.volSav = 0, this.shares = 0, this.loanBal = 0});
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
  static final List<Member> members = [
    Member("መላክ ተካልኝ (Admin)", "0920714309", "1234", "ID-001", status: "Active", regSav: 18500, volSav: 4000, shares: 5),
    Member("አበበ ከበደ", "0911223344", "1111", "ID-002", status: "Pending", regSav: 500, shares: 1),
  ];

  static final List<TxItem> txs = [
    TxItem("አበበ ከበደ", "0911223344", "መነሻ ክፍያ (2,530 ብር)", 2530, "Telebirr", "TXN987654", status: "Pending"),
  ];

  static final List<LoanReq> loans = [
    LoanReq("አበበ ከበደ", "0911223344", 15000, 12, "ዳዊት ኃይሉ (0912345678)", status: "Pending"),
  ];

  static Member? currentUser;
  static bool isAdmin() => currentUser?.phone == "0920714309";
}
