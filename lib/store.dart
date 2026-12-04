import 'package:flutter/material.dart';

class Member {
  String memberId, name, gender, dob, address, faydaId, phone, jobSector, kinName, kinPhone, pin, status;
  bool faydaVerified, initialPaymentVerified, hideBalances;
  double monthlyPlan, regFeePaid, regSav, loanTaken, loanPaid, loanInterestPaid, dividendEarned;
  int shares;

  Member({
    required this.memberId,
    required this.name,
    this.gender = 'ወ',
    this.dob = '',
    this.address = 'አዲስ አበባ',
    this.faydaId = '',
    this.faydaVerified = false,
    this.phone = '',
    this.jobSector = 'የመንግስት',
    this.kinName = '',
    this.kinPhone = '',
    this.pin = '1234',
    this.status = 'Active',
    this.initialPaymentVerified = true,
    this.hideBalances = false,
    this.monthlyPlan = 500,
    this.regFeePaid = 0,
    this.regSav = 0,
    this.shares = 0,
    this.loanTaken = 0,
    this.loanPaid = 0,
    this.loanInterestPaid = 0,
    this.dividendEarned = 0,
  });

  double get loanBal => (loanTaken - loanPaid).clamp(0, 999999999);
  double get savingsInterest5 => regSav * 0.05;
  double get totalWithInterest => regSav + savingsInterest5;
  double get shareValue => shares * 1000.0;
  double get loanCapacity => regSav * 3.0;
  bool get isEligibleGuarantor => status == 'Active' && regSav >= 1000 && loanBal == 0;
}

class TxItem {
  String memberId, memberName, phone, category, refId, status;
  double savingAmount, serviceFee;
  TxItem({
    required this.memberId,
    required this.memberName,
    required this.phone,
    required this.category,
    required this.savingAmount,
    this.serviceFee = 0,
    required this.refId,
    this.status = 'Pending',
  });
}

class OrgExpenseItem {
  String reason, spentBy, date;
  double amount;
  OrgExpenseItem({required this.reason, required this.amount, required this.spentBy, required this.date});
}

class LoanReq {
  String appId, memberName, memberId, phone, loanType, purpose, guarantorId, guarantorName, status;
  double amount;
  int months;
  LoanReq({
    required this.appId,
    required this.memberName,
    required this.memberId,
    required this.phone,
    required this.loanType,
    required this.amount,
    required this.months,
    required this.purpose,
    required this.guarantorId,
    required this.guarantorName,
    this.status = 'Pending',
  });
}

class AppStore {
  static final ValueNotifier<bool> isAmharic = ValueNotifier<bool>(true);
  static String t(String am, String en) => isAmharic.value ? am : en;

  static String bylawText =
      "አንቀጽ 1፡ የማኅበሩ ስም መልህቅ የገንዘብ ቁጠባና ብድር ኃላፊነቱ የተወሰነ መሠረታዊ ኅብረት ሥራ ማኅበር ነው።\n\n"
      "አንቀጽ 2፡ እያንዳንዱ አባል በየወሩ መደበኛ ቁጠባ (ዝቅተኛ 500 ብር) የመቆጠብ ግዴታ አለበት።\n\n"
      "አንቀጽ 3፡ የአንድ ዕጣ ዋጋ 1,000 ብር ሲሆን አባላት ከጠቅላላ ዕጣ 10% በላይ መያዝ አይችሉም።";

  static String savingsPolicyText =
      "1. መደበኛ ቁጠባ በየወሩ እስከ 10ኛው ቀን ድረስ መግባት አለበት።\n\n"
      "2. ለመደበኛ ቁጠባ በዓመት 5% ወለድ ይታሰባል።\n\n"
      "3. ቁጠባን ማውጣት የሚቻለው ከአባልነት ሲሰናበቱ ብቻ ነው።";

  static String loanPolicyText =
      "1. አንድ አባል ብድር ለመውሰድ ቢያንስ ለ6 ተከታታይ ወራት መቆጠብ አለበት።\n\n"
      "2. የብድር መጠን ከአባሉ ጠቅላላ ቁጠባ እስከ 3 እጥፍ ድረስ ሊሰጥ ይችላል።\n\n"
      "3. ብድር ለመውሰድ ንቁ የሆነና ብድር የሌለበት ዋስ አባል ማቅረብ ግዴታ ነው።";

  static String shareDividendPolicyText =
      "1. የዓመቱ የተጣራ ትርፍ በጠቅላላ ጉባኤ ሲጸድቅ በአባላት የዕጣ ክብደት (ነጥብ) መሠረት ይከፋፈላል።\n\n"
      "2. 70% ለአባላት የትርፍ ድርሻ የሚከፋፈል ሲሆን 30% ለማኅበሩ መጠባበቂያ ይያዛል።";

  static double orgServiceFeeIncome = 0;
  static double orgOtherIncome = 0;
  static final List<OrgExpenseItem> orgExpenses = [];

  static double get orgExpenseTotal => orgExpenses.fold(0, (s, e) => s + e.amount);
  static double get totalRegFeeIncome => members.fold(0, (s, m) => s + m.regFeePaid);
  static double get totalLoanInterestIncome => members.fold(0, (s, m) => s + m.loanInterestPaid);
  static double get totalDividendAllocated => members.fold(0, (s, m) => s + m.dividendEarned);

  static final List<Member> members = [
    Member(memberId: "MLK/SAV/00001", name: "መላክ ተካልኝ እንየው", gender: "ወ", dob: "15/01/1985", address: "አዲስ አበባ፣ ለሚኩራ፣ ወረዳ 2", faydaId: "5645839731671840", faydaVerified: true, phone: "+251912851179", jobSector: "የመንግስት", kinName: "ሔሜን ካህሳይ", kinPhone: "+251912956112", regFeePaid: 0, shares: 5, regSav: 1000, dividendEarned: 428.57),
    Member(memberId: "MLK/SAV/00002", name: "መሰረት ካሰኝ ማሞዬ", gender: "ሴ", phone: "+251912075413", regFeePaid: 0, shares: 5, regSav: 1000, dividendEarned: 428.57),
    Member(memberId: "MLK/SAV/00003", name: "መስፍን አበበ ይመር", gender: "ወ", phone: "+251914717796", jobSector: "ግል", kinName: "ኤልሳቤጥ ታደሰ", regFeePaid: 0, shares: 5, regSav: 1000, dividendEarned: 428.57),
    Member(memberId: "MLK/SAV/00004", name: "ሳሙኤል መተና ጌና", gender: "ወ", phone: "+251923242101", regFeePaid: 0, shares: 5, regSav: 1000, dividendEarned: 428.57),
    Member(memberId: "MLK/SAV/00005", name: "ሸዋንግዢው ስሜ በቀለ", gender: "ሴ", phone: "+2519132076931", regFeePaid: 0, shares: 5, regSav: 1000, dividendEarned: 428.57),
    Member(memberId: "MLK/SAV/00006", name: "በየነ ወርቁ መንግስቱ", gender: "ወ", phone: "+251917401343", regFeePaid: 0, shares: 5, regSav: 1000, dividendEarned: 428.57),
    Member(memberId: "MLK/SAV/00007", name: "ባይህ መከሩ ጓድይሁን", gender: "ወ", phone: "+251927436040", regFeePaid: 0, shares: 5, regSav: 1000, dividendEarned: 428.57),
    Member(memberId: "MLK/SAV/00008", name: "ቤተልሔም ጎሳዬ ነሪ", gender: "ሴ", phone: "+251911194792", regFeePaid: 0, shares: 5, regSav: 1000, dividendEarned: 428.57),
    Member(memberId: "MLK/SAV/00009", name: "ተሰማ ዜና ፍስሐ", gender: "ወ", phone: "+251920513809", regFeePaid: 0, shares: 5, regSav: 1000, dividendEarned: 428.57),
    Member(memberId: "MLK/SAV/00010", name: "ተሾመ በቀለ ኡርጌ", gender: "ወ", phone: "+251978709781", regFeePaid: 0, shares: 5, regSav: 1000, dividendEarned: 428.57),
    Member(memberId: "MLK/SAV/00011", name: "ታደሰ ገ/ጻዲቅ ካሳዬ", gender: "ወ", phone: "+251913733634", regFeePaid: 0, shares: 5, regSav: 1000, dividendEarned: 428.57),
    Member(memberId: "MLK/SAV/00012", name: "አሳመነች ያለው መለሰ", gender: "ሴ", phone: "+251910584575", regFeePaid: 0, shares: 5, regSav: 1000, dividendEarned: 428.57),
    Member(memberId: "MLK/SAV/00013", name: "እመቤት አጎናፍር ወልድ ጊዮርጊስ", gender: "ሴ", phone: "+251973407341", regFeePaid: 0, shares: 5, regSav: 1000, dividendEarned: 428.57),
    Member(memberId: "MLK/SAV/00014", name: "እዮብ ማሞ ጉደታ", gender: "ወ", phone: "+251912720531", regFeePaid: 0, shares: 5, regSav: 1000, dividendEarned: 428.57),
    Member(memberId: "MLK/SAV/00015", name: "ዝናሽ ደሜ", gender: "ሴ", phone: "+251913565562", regFeePaid: 0, shares: 5, regSav: 1000, dividendEarned: 428.57),
    Member(memberId: "MLK/SAV/00016", name: "ዮርዳኖስ ሰኢድ በላይ", gender: "ሴ", phone: "+251911836002", regFeePaid: 0, shares: 5, regSav: 1000, dividendEarned: 428.57),
    Member(memberId: "MLK/SAV/00017", name: "ደማ ጸጋዬ ባይሳ", gender: "ሴ", phone: "+251913564192", regFeePaid: 0, shares: 5, regSav: 1000, dividendEarned: 428.57),
    Member(memberId: "MLK/SAV/00018", name: "ዳንኤል እሸቱ እንግዳወርቅ", gender: "ወ", phone: "+251946338637", regFeePaid: 0, shares: 5, regSav: 1000, dividendEarned: 428.57),
    Member(memberId: "MLK/SAV/00019", name: "ጌታቸው መገርሳ ሙለታ", gender: "ወ", phone: "+251910060507", regFeePaid: 0, shares: 5, regSav: 1000, dividendEarned: 428.57),
    Member(memberId: "MLK/SAV/00020", name: "ፈቃደ ብርሃኑ ኃይሉ", gender: "ሴ", phone: "", regFeePaid: 0, shares: 5, regSav: 1000, dividendEarned: 428.57),
    Member(memberId: "MLK/SAV/00021", name: "ፍጹም ግርማ ጂማ", gender: "ሴ", phone: "+251913480311", regFeePaid: 0, shares: 5, regSav: 1000, dividendEarned: 428.57),
    Member(memberId: "MLK/SAV/00022", name: "ሔሜን ካህሳይ ገብሩ", gender: "ሴ", dob: "02/07/1987", address: "አዲስ አበባ፣ ለሚኩራ፣ ወረዳ 2", faydaId: "2483071957027430", faydaVerified: true, phone: "+251912956112", jobSector: "ግል", kinName: "መላክ ተካልኝ", kinPhone: "+251912851179", regFeePaid: 1000, shares: 1, regSav: 1000, dividendEarned: 85.71),
    Member(memberId: "MLK/SAV/00023", name: "አቢጊያ መስፍን አበበ", gender: "ሴ", address: "አዲስ አበባ፣ አቃቂ ቃሊቲ፣ ወረዳ 7", phone: "", jobSector: "ተማሪ", kinName: "መስፍን አበበ", kinPhone: "+251914717796", regFeePaid: 1000, shares: 1, regSav: 1000, dividendEarned: 85.71),
    Member(memberId: "MLK/SAV/00024", name: "መከሩ ጓድይሁን", gender: "ወ", regFeePaid: 1000, shares: 1, regSav: 0, dividendEarned: 85.71),
    Member(memberId: "MLK/SAV/00025", name: "ሰናይት ዜና ፍስሐ", gender: "ሴ", regFeePaid: 1000, shares: 1, regSav: 0, dividendEarned: 85.71),
    Member(memberId: "MLK/SAV/00026", name: "የአብሥራ ታደሰ ገ/ጻዲቅ", gender: "ወ", regFeePaid: 1000, shares: 1, regSav: 0, dividendEarned: 85.71),
    Member(memberId: "MLK/SAV/00027", name: "ካሰኝ ማሞዬ", gender: "ሴ", regFeePaid: 1000, shares: 1, regSav: 0, dividendEarned: 85.71),
    Member(memberId: "MLK/SAV/00028", name: "መተና ጌና", gender: "ሴ", regFeePaid: 1000, shares: 1, regSav: 0, dividendEarned: 85.71),
    Member(memberId: "MLK/SAV/00029", name: "ስሜ በቀለ", gender: "ወ", regFeePaid: 1000, shares: 1, regSav: 0, dividendEarned: 85.71),
    Member(memberId: "MLK/SAV/00030", name: "ወርቁ መንግስቱ", gender: "ወ", regFeePaid: 1000, shares: 1, regSav: 0, dividendEarned: 85.71),
    Member(memberId: "MLK/SAV/00031", name: "ጎሳዬ ነሪ", gender: "ወ", regFeePaid: 1000, shares: 1, regSav: 0, dividendEarned: 85.71),
    Member(memberId: "MLK/SAV/00032", name: "በቀለ ኡርጌ", gender: "ወ", regFeePaid: 1000, shares: 1, regSav: 0, dividendEarned: 85.71),
    Member(memberId: "MLK/SAV/00033", name: "ያለው መለሰ", gender: "ወ", regFeePaid: 1000, shares: 1, regSav: 0, dividendEarned: 85.71),
    Member(memberId: "MLK/SAV/00034", name: "አጎናፍር ወልድ ጊዮርጊስ", gender: "ወ", regFeePaid: 1000, shares: 1, regSav: 0, dividendEarned: 85.71),
    Member(memberId: "MLK/SAV/00035", name: "ማሞ ጉደታ", gender: "ወ", regFeePaid: 1000, shares: 1, regSav: 0, dividendEarned: 85.71),
    Member(memberId: "MLK/SAV/00036", name: "ደሜ", gender: "ወ", regFeePaid: 1000, shares: 1, regSav: 0, dividendEarned: 85.71),
    Member(memberId: "MLK/SAV/00037", name: "ሰኢድ በላይ", gender: "ወ", regFeePaid: 1000, shares: 1, regSav: 0, dividendEarned: 85.71),
status: 'Active',
);
if (idx >= 0) {
m.regSav = members[idx].regSav;
m.dividendEarned = members[idx].dividendEarned;
members[idx] = m;
} else {
members.add(m);
}
count++;
} else if (idx >= 0) {
final m = members[idx];
if (sheetType == 'savings') {
if (p.length >= 16) {
m.regSav = double.tryParse(p[15].trim()) ?? m.regSav;
} else {
m.regSav = double.tryParse(p[1].trim()) ?? m.regSav;
}
count++;
} else if (sheetType == 'shares') {
m.shares = (double.tryParse(p[1].trim()) ?? m.shares.toDouble()).toInt();
count++;
} else if (sheetType == 'loans') {
m.loanTaken = double.tryParse(p[1].trim()) ?? m.loanTaken;
if (p.length > 2) m.loanPaid = double.tryParse(p[2].trim()) ?? m.loanPaid;
if (p.length > 3) m.loanInterestPaid = double.tryParse(p[3].trim()) ?? m.loanInterestPaid;
count++;
} else if (sheetType == 'dividend') {
if (p.length >= 11) {
m.dividendEarned = double.tryParse(p[10].trim()) ?? m.dividendEarned;
} else {
m.dividendEarned = double.tryParse(p[1].trim()) ?? m.dividendEarned;
}
count++;
}
}
}
return count;
}
}
// END_STORE
