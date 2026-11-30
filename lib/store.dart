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
  // የአንተ የአድሚን አካውንት ብቻ (ምንም የምሳሌ ተጠቃሚ የለም)
  static final List<Member> members = [
    Member("መላክ ተካልኝ (Admin)", "0920714309", "1234", "ADMIN-01", status: "Active", regSav: 0, volSav: 0, shares: 0),
  ];

  static final List<TxItem> txs = [];
  static final List<LoanReq> loans = [];

  static Member? currentUser;
  static bool isAdmin() => currentUser?.phone == "0920714309";
}
