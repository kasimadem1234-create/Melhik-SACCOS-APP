import 'dart:math';
import 'package:flutter/material.dart';
import 'store.dart';
import 'home.dart';

class RegisterFlowScreen extends StatefulWidget {
  const RegisterFlowScreen({super.key});

  @override
  State<RegisterFlowScreen> createState() => _RegisterFlowScreenState();
}

class _RegisterFlowScreenState extends State<RegisterFlowScreen> {
  int _step = 0; // 0: Member Fayda, 1: Phone OTP, 2: Beneficiary Fayda, 3: Payment & PIN

  // ደረጃ 1፡ የአባል መረጃ
  final _faydaController = TextEditingController();
  final _nameController = TextEditingController();
  final _dobController = TextEditingController();
  final _ageController = TextEditingController();
  String _gender = 'ወንድ';
  final _phoneController = TextEditingController(text: '+2519');
  final _addressController = TextEditingController();
  String _jobSector = 'የግል ሥራ';
  bool _memberFaydaVerified = false;
  bool _passportUploaded = false;

  // ደረጃ 2፡ የስልክ OTP ማረጋገጫ
  final _otpController = TextEditingController();
  String _generatedOtp = '';
  bool _otpSent = false;
  bool _otpVerified = false;

  // ደረጃ 3፡ የሕጋዊ ወራሽ ሙሉ መረጃ
  final _kinFaydaController = TextEditingController();
  final _kinNameController = TextEditingController();
  final _kinDobController = TextEditingController();
  final _kinAgeController = TextEditingController();
  String _kinGender = 'ሴት';
  String _kinRel = 'እህት';
  final _kinPhoneController = TextEditingController(text: '+2519');
  bool _kinFaydaVerified = false;

  // ደረጃ 4፡ ክፍያ እና PIN
  final _sharesController = TextEditingController(text: '1000');
  final _savingsController = TextEditingController(text: '500');
  final _receiptNoController = TextEditingController();
  final _paymentDateController = TextEditingController(
    text: DateTime.now().toString().split(' ')[0],
  );
  bool _receiptPhotoUploaded = false;
  final _pinController = TextEditingController();
  final _confirmPinController = TextEditingController();

  void _verifyMemberFayda() {
    final store = AppStore.instance;
    final fan = _faydaController.text.trim();
    if (fan.length < 10) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(store.tr('እባክዎ ትክክለኛ የፋይዳ ቁጥር (FAN) ያስገቡ!', 'Please enter a valid Fayda FAN!')),
        ),
      );
      return;
    }

    setState(() {
      _memberFaydaVerified = true;
      if (_nameController.text.trim().isEmpty) {
        _nameController.text = store.tr('አበበ ከበደ ሞላ', 'Abebe Kebede Mola');
      }
      _dobController.text = '15/Mar/1992';
      _ageController.text = '34';
      _gender = 'ወንድ';
      if (_addressController.text.trim().isEmpty) {
        _addressController.text = store.tr('አዲስ አበባ፣ ቦሌ ክ/ከተማ', 'Addis Ababa, Bole Sub-city');
      }
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: const Color(0xFF00794C),
        content: Text(
          store.tr('የፋይዳ መረጃ በተሳካ ሁኔታ ተረጋግጧል!', 'Fayda ID verified & auto-filled!'),
        ),
      ),
    );
  }

  void _sendOtpToPhone() {
    final store = AppStore.instance;
    final phone = _phoneController.text.trim();
    if (phone.length < 10) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(store.tr('እባክዎ ትክክለኛ ስልክ ቁጥር ያስገቡ!', 'Please enter a valid phone number!')),
        ),
      );
      return;
    }

    final code = (100000 + Random().nextInt(900000)).toString();
    setState(() {
      _generatedOtp = code;
      _otpSent = true;
      _otpVerified = false;
      _otpController.clear();
    });

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.sms, color: Color(0xFF00794C)),
            const SizedBox(width: 8),
            Text(store.tr('የማረጋገጫ ኮድ (SMS OTP)', 'Verification SMS OTP')),
          ],
        ),
        content: Text(
          store.tr(
            'ወደ ስልክ ቁጥርዎ ($phone) የማረጋገጫ ኮድ ተልኳል።\n\nየእርስዎ ኮድ: $code',
            'A verification code has been sent to ($phone).\n\nYour OTP Code: $code',
          ),
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              setState(() {
                _otpController.text = code;
              });
              Navigator.pop(ctx);
            },
            child: Text(store.tr('ኮዱን ሙላ (Auto-Fill)', 'Fill OTP')),
          ),
        ],
      ),
    );
  }

  void _verifyOtpCode() {
    final store = AppStore.instance;
    if (_otpController.text.trim() == _generatedOtp && _generatedOtp.isNotEmpty) {
      setState(() {
        _otpVerified = true;
        _step = 2;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: const Color(0xFF00794C),
          content: Text(store.tr('ስልክ ቁጥርዎ በተሳካ ሁኔታ ተረጋግጧል!', 'Phone number verified successfully!')),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red.shade700,
          content: Text(store.tr('የተሳሳተ የማረጋገጫ ኮድ (OTP) አስገብተዋል!', 'Invalid OTP code entered!')),
        ),
      );
    }
  }

  void _verifyKinFayda() {
    final store = AppStore.instance;
    final fan = _kinFaydaController.text.trim();
    if (fan.length < 10) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(store.tr('እባክዎ የወራሹን ትክክለኛ የፋይዳ ቁጥር ያስገቡ!', 'Enter valid beneficiary Fayda ID!')),
        ),
      );
      return;
    }

    setState(() {
      _kinFaydaVerified = true;
      if (_kinNameController.text.trim().isEmpty) {
        _kinNameController.text = store.tr('ትግስት ከበደ ሞላ', 'Tigist Kebede Mola');
      }
      _kinDobController.text = '22/Oct/1996';
      _kinAgeController.text = '30';
      _kinGender = 'ሴት';
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: const Color(0xFF00794C),
        content: Text(store.tr('የወራሹ የፋይዳ መረጃ ተረጋግጧል!', 'Beneficiary Fayda ID verified!')),
      ),
    );
  }

  void _completeRegistration() {
    final store = AppStore.instance;
    final shares = double.tryParse(_sharesController.text.trim()) ?? 0;
    final savings = double.tryParse(_savingsController.text.trim()) ?? 0;

    if (shares < 1000 || savings < 500) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red.shade700,
          content: Text(
            store.tr(
              'ዝቅተኛው የዕጣ መጠን 1,000 ብር እና ዝቅተኛው ቁጠባ 500 ብር መሆን አለበት!',
              'Minimum share is 1,000 ETB and minimum saving is 500 ETB!',
            ),
          ),
        ),
      );
      return;
    }

    if (_receiptNoController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(store.tr('እባክዎ የባንክ ደረሰኝ ቁጥር ያስገቡ!', 'Please enter bank receipt number!')),
        ),
      );
      return;
    }

    if (_pinController.text.trim().length != 4 ||
        _pinController.text.trim() != _confirmPinController.text.trim()) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red.shade700,
          content: Text(store.tr('ባለ 4-አሃዝ ፒን (PIN) በትክክል አልተመሳሰለም!', '4-digit PINs do not match!')),
        ),
      );
      return;
    }

    final nextIndex = store.members.length + 1;
    final generatedId = 'MLK/SAV/${nextIndex.toString().padLeft(5, '0')}';

    final newMember = MemberModel(
      memberId: generatedId,
      fullName: _nameController.text.trim(),
      dob: _dobController.text.trim().isEmpty ? '01/Jan/1995' : _dobController.text.trim(),
      age: int.tryParse(_ageController.text.trim()) ?? 31,
      gender: _gender,
      nationality: 'ኢትዮጵያዊ (Ethiopian)',
      faydaId: _faydaController.text.trim(),
      phone: _phoneController.text.trim(),
      address: _addressController.text.trim(),
      jobSector: _jobSector,
      passportPhoto: _passportUploaded ? 'uploaded_passport.jpg' : '',
      faydaVerified: true,
      pin: _pinController.text.trim(),
      status: 'Active',
      kinName: _kinNameController.text.trim(),
      kinRel: _kinRel,
      kinDob: _kinDobController.text.trim().isEmpty ? '01/Jan/1998' : _kinDobController.text.trim(),
      kinAge: int.tryParse(_kinAgeController.text.trim()) ?? 28,
      kinGender: _kinGender,
      kinFaydaId: _kinFaydaController.text.trim(),
      kinPhone: _kinPhoneController.text.trim(),
      savings: savings,
      shares: shares,
      monthlyPlan: savings,
    );

    store.registerMember(newMember);

    store.submitReceipt(
      PaymentReceipt(
        id: 'REC-${DateTime.now().millisecondsSinceEpoch}',
        memberId: generatedId,
        memberName: newMember.fullName,
        type: 'Initial Registration',
        amount: 1000 + 30 + shares + savings,
        receiptNumber: _receiptNoController.text.trim(),
        paymentDate: _paymentDateController.text.trim(),
        photoPath: _receiptPhotoUploaded ? 'receipt_photo.jpg' : 'no_photo',
        status: 'Approved',
      ),
    );

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const HomeScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = AppStore.instance;

    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final shares = double.tryParse(_sharesController.text) ?? 1000;
        final savings = double.tryParse(_savingsController.text) ?? 500;
        final totalInitial = 1000 + 30 + shares + savings;

        return Scaffold(
          appBar: AppBar(
            title: Text(store.tr('አዲስ አባልነት ምዝገባ', 'New Member Registration')),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: TextButton.icon(
onPressed: () => store.toggleLanguage(),
icon: const Icon(Icons.language, color: Colors.white, size: 18),
label: Text(
store.isAmharic ? 'English' : 'አማርኛ',
style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
),
),
),
],
),
body: Stepper(
type: StepperType.vertical,
currentStep: _step,
onStepContinue: () {
if (_step == 0) {
if (!_memberFaydaVerified || _nameController.text.trim().isEmpty) {
ScaffoldMessenger.of(context).showSnackBar(
SnackBar(
content: Text(store.tr('እባክዎ መጀመሪያ የፋይዳ መታወቂያዎን ያረጋግጡ!', 'Verify Fayda ID first!')),
),
);
return;
}
setState(() => _step = 1);
if (!_otpSent) _sendOtpToPhone();
} else if (_step == 1) {
_verifyOtpCode();
} else if (_step == 2) {
if (!_kinFaydaVerified || _kinNameController.text.trim().isEmpty) {
ScaffoldMessenger.of(context).showSnackBar(
SnackBar(
content: Text(store.tr('እባክዎ የወራሹን የፋይዳ መታወቂያ ያረጋግጡ!', 'Verify beneficiary Fayda ID!')),
),
);
return;
}
setState(() => _step = 3);
} else if (_step == 3) {
_completeRegistration();
}
},
onStepCancel: () {
if (_step > 0) {
setState(() => _step -= 1);
} else {
Navigator.pop(context);
}
},
steps: [
// ደረጃ 1፡ የአባል መረጃ በፋይዳ
Step(
isActive: _step >= 0,
state: _step > 0 ? StepState.complete : StepState.indexed,
title: Text(store.tr('1. የአባል ሙሉ መረጃ (በፋይዳ)', '1. Member Details (Fayda ID)')),
content: Column(
crossAxisAlignment: CrossAxisAlignment.stretch,
children: [
Row(
children: [
Expanded(
child: TextField(
controller: _faydaController,
keyboardType: TextInputType.number,
decoration: InputDecoration(
labelText: store.tr('ባለ 12-አሃዝ ፋይዳ (FAN)', '12-Digit Fayda FAN'),
border: const OutlineInputBorder(),
),
),
),
const SizedBox(width: 8),
ElevatedButton.icon(
onPressed: _verifyMemberFayda,
icon: const Icon(Icons.qr_code_scanner, size: 18),
label: Text(store.tr('አረጋግጥ', 'Verify')),
),
],
),
const SizedBox(height: 12),
TextField(
controller: _nameController,
decoration: InputDecoration(
labelText: store.tr('ሙሉ ስም (እስከ አያት)', 'Full Name'),
border: const OutlineInputBorder(),
),
),
const SizedBox(height: 12),
Row(
children: [
Expanded(
child: TextField(
controller: _dobController,
decoration: InputDecoration(
labelText: store.tr('የልደት ቀን', 'Date of Birth'),
border: const OutlineInputBorder(),
),
),
),
const SizedBox(width: 8),
SizedBox(
width: 90,
child: TextField(
controller: _ageController,
keyboardType: TextInputType.number,
decoration: InputDecoration(
labelText: store.tr('ዕድሜ', 'Age'),
border: const OutlineInputBorder(),
),
),
),
],
),
const SizedBox(height: 12),
DropdownButtonFormField(
initialValue: _gender,
decoration: InputDecoration(
labelText: store.tr('ጾታ', 'Gender'),
border: const OutlineInputBorder(),
),
items: ['ወንድ', 'ሴት']
.map((g) => DropdownMenuItem(value: g, child: Text(g)))
.toList(),
onChanged: (v) => setState(() => _gender = v ?? 'ወንድ'),
),
const SizedBox(height: 12),
TextField(
controller: _phoneController,
keyboardType: TextInputType.phone,
decoration: InputDecoration(
labelText: store.tr('ስልክ ቁጥር (OTP የሚላክበት)', 'Phone Number (For OTP)'),
prefixIcon: const Icon(Icons.phone),
border: const OutlineInputBorder(),
),
),
const SizedBox(height: 12),
TextField(
controller: _addressController,
decoration: InputDecoration(
labelText: store.tr('መኖሪያ አድራሻ', 'Address'),
border: const OutlineInputBorder(),
),
),
const SizedBox(height: 12),
DropdownButtonFormField(
initialValue: _jobSector,
decoration: InputDecoration(
labelText: store.tr('የሥራ መስክ', 'Job Sector'),
border: const OutlineInputBorder(),
),
items: ['የመንግስት ሠራተኛ', 'የግል ሥራ', 'ንግድ', 'ተማሪ', 'ሌላ']
.map((s) => DropdownMenuItem(value: s, child: Text(s)))
.toList(),
onChanged: (v) => setState(() => _jobSector = v ?? 'የግል ሥራ'),
),
const SizedBox(height: 12),
OutlinedButton.icon(
onPressed: () => setState(() => _passportUploaded = true),
icon: Icon(
_passportUploaded ? Icons.check_circle : Icons.camera_alt,
color: const Color(0xFF00794C),
),
label: Text(
_passportUploaded
? store.tr('ፓስፖርት ፎቶ ተጭኗል ✓', 'Passport Photo Uploaded ✓')
: store.tr('ፓስፖርት ፎቶ አንሳ / ጫን', 'Upload Passport Photo'),
),
),
],
),
),
// ደረጃ 2፡ የስልክ OTP ማረጋገጫ
Step(
isActive: _step >= 1,
state: _otpVerified ? StepState.complete : StepState.indexed,
title: Text(store.tr('2. የስልክ ቁጥር OTP ማረጋገጫ', '2. Phone Number OTP Verification')),
content: Column(
crossAxisAlignment: CrossAxisAlignment.stretch,
children: [
Text(
store.tr(
'ወደ ${_phoneController.text} የተላከውን ባለ 6-አሃዝ የማረጋገጫ ኮድ ያስገቡ፦',
'Enter the 6-digit verification code sent to ${_phoneController.text}:',
),
),
const SizedBox(height: 12),
TextField(
controller: _otpController,
keyboardType: TextInputType.number,
maxLength: 6,
decoration: InputDecoration(
labelText: store.tr('የማረጋገጫ ኮድ (OTP)', 'Verification Code (OTP)'),
prefixIcon: const Icon(Icons.sms_outlined),
border: const OutlineInputBorder(),
),
),
Row(
mainAxisAlignment: MainAxisAlignment.spaceBetween,
children: [
TextButton.icon(
onPressed: _sendOtpToPhone,
icon: const Icon(Icons.refresh),
label: Text(store.tr('ኮዱን በድጋሚ ላክ', 'Resend OTP')),
),
ElevatedButton(
onPressed: _verifyOtpCode,
child: Text(store.tr('ኮዱን አረጋግጥ', 'Verify OTP')),
),
],
),
],
),
),
// ደረጃ 3፡ የሕጋዊ ወራሽ ሙሉ መረጃ
Step(
isActive: _step >= 2,
state: _step > 2 ? StepState.complete : StepState.indexed,
title: Text(store.tr('3. የሕጋዊ ወራሽ ሙሉ መረጃ (በፋይዳ)', '3. Legal Beneficiary (Fayda ID)')),
content: Column(
crossAxisAlignment: CrossAxisAlignment.stretch,
children: [
Row(
children: [
Expanded(
child: TextField(
controller: _kinFaydaController,
keyboardType: TextInputType.number,
decoration: InputDecoration(
labelText: store.tr('የወራሽ ፋይዳ ቁጥር (FAN)', 'Beneficiary Fayda FAN'),
border: const OutlineInputBorder(),
),
),
),
const SizedBox(width: 8),
ElevatedButton.icon(
onPressed: _verifyKinFayda,
icon: const Icon(Icons.verified_user, size: 18),
label: Text(store.tr('አረጋግጥ', 'Verify')),
),
],
),
const SizedBox(height: 12),
TextField(
controller: _kinNameController,
decoration: InputDecoration(
labelText: store.tr('የወራሽ ሙሉ ስም', 'Beneficiary Full Name'),
border: const OutlineInputBorder(),
),
),
const SizedBox(height: 12),
Row(
children: [
Expanded(
child: TextField(
controller: _kinDobController,
decoration: InputDecoration(
labelText: store.tr('የወራሽ ልደት ቀን', 'Beneficiary DOB'),
border: const OutlineInputBorder(),
),
),
),
const SizedBox(width: 8),
SizedBox(
width: 90,
child: TextField(
controller: _kinAgeController,
keyboardType: TextInputType.number,
decoration: InputDecoration(
labelText: store.tr('ዕድሜ', 'Age'),
border: const OutlineInputBorder(),
),
),
),
],
),
const SizedBox(height: 12),
Row(
children: [
Expanded(
child: DropdownButtonFormField(
initialValue: _kinGender,
decoration: InputDecoration(
labelText: store.tr('የወራሽ ጾታ', 'Gender'),
border: const OutlineInputBorder(),
),
items: ['ወንድ', 'ሴት']
.map((g) => DropdownMenuItem(value: g, child: Text(g)))
.toList(),
onChanged: (v) => setState(() => _kinGender = v ?? 'ሴት'),
),
),
const SizedBox(width: 8),
Expanded(
child: DropdownButtonFormField(
initialValue: _kinRel,
decoration: InputDecoration(
labelText: store.tr('ዝምድና', 'Relationship'),
border: const OutlineInputBorder(),
),
items: ['የትዳር አጋር', 'ልጅ', 'እናት', 'አባት', 'ወንድም', 'እህት']
.map((r) => DropdownMenuItem(value: r, child: Text(r)))
.toList(),
onChanged: (v) => setState(() => _kinRel = v ?? 'እህት'),
),
),
],
),
const SizedBox(height: 12),
TextField(
controller: _kinPhoneController,
keyboardType: TextInputType.phone,
decoration: InputDecoration(
labelText: store.tr('የወራሽ ስልክ ቁጥር', 'Beneficiary Phone'),
border: const OutlineInputBorder(),
),
),
],
),
),
// ደረጃ 4፡ ክፍያ እና ፒን (PIN)
Step(
isActive: _step >= 3,
title: Text(store.tr('4. የመጀመሪያ ክፍያ እና ፒን (PIN)', '4. Initial Payment & PIN')),
content: Column(
crossAxisAlignment: CrossAxisAlignment.stretch,
children: [
Container(
padding: const EdgeInsets.all(12),
decoration: BoxDecoration(
color: const Color(0xFF00794C).withValues(alpha: 0.08),
borderRadius: BorderRadius.circular(12),
border: Border.all(color: const Color(0xFF00794C)),
),
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
Text(
store.tr('የመመዝገቢያ ሂሳብ ዝርዝር፦', 'Registration Breakdown:'),
style: const TextStyle(fontWeight: FontWeight.bold),
),
const SizedBox(height: 4),
Text(store.tr('• የመመዝገቢያ ክፍያ፡ 1,000.00 ብር', '• Registration Fee: 1,000.00 ETB')),
Text(store.tr('• የአገልግሎት ክፍያ፡ 30.00 ብር', '• Service Charge: 30.00 ETB')),
Text(
store.tr(
'• ጠቅላላ መከፈል ያለበት፡ ${totalInitial.toStringAsFixed(2)} ብር',
'• Total Payable: ${totalInitial.toStringAsFixed(2)} ETB',
),
style: const TextStyle(
fontWeight: FontWeight.bold,
color: Color(0xFF00794C),
),
),
],
),
),
const SizedBox(height: 12),
TextField(
controller: sharesController,
keyboardType: TextInputType.number,
onChanged: () => setState(() {}),
decoration: InputDecoration(
labelText: store.tr('የዕጣ (Share) መጠን (ዝቅተኛ 1,000 ብር)', 'Share Amount (Min 1,000)'),
border: const OutlineInputBorder(),
),
),
const SizedBox(height: 12),
TextField(
controller: savingsController,
keyboardType: TextInputType.number,
onChanged: () => setState(() {}),
decoration: InputDecoration(
labelText: store.tr('የመጀመሪያ ቁጠባ (ዝቅተኛ 500 ብር - ያለ ጣሪያ)', 'Initial Saving (Min 500 - No Cap)'),
border: const OutlineInputBorder(),
),
),
const SizedBox(height: 12),
TextField(
controller: _receiptNoController,
decoration: InputDecoration(
labelText: store.tr('የባንክ ደረሰኝ ቁጥር (Receipt/Ref No.)', 'Bank Receipt / Ref No.'),
border: const OutlineInputBorder(),
),
),
const SizedBox(height: 12),
TextField(
controller: _paymentDateController,
decoration: InputDecoration(
labelText: store.tr('የተከፈለበት ቀን', 'Payment Date'),
border: const OutlineInputBorder(),
),
),
const SizedBox(height: 12),
OutlinedButton.icon(
onPressed: () => setState(() => _receiptPhotoUploaded = true),
icon: Icon(
_receiptPhotoUploaded ? Icons.check_circle : Icons.receipt_long,
color: const Color(0xFF00794C),
),
label: Text(
_receiptPhotoUploaded
? store.tr('የደረሰኝ ፎቶ ተያይዟል ✓', 'Receipt Photo Attached ✓')
: store.tr('ቀኑና ቁጥሩ የሚታይበት ደረሰኝ ፎቶ ጫን', 'Upload Receipt Photo'),
),
),
const SizedBox(height: 12),
TextField(
controller: _pinController,
obscureText: true,
maxLength: 4,
keyboardType: TextInputType.number,
decoration: InputDecoration(
labelText: store.tr('ባለ 4-አሃዝ ፒን (PIN) ይፍጠሩ', 'Create 4-Digit PIN'),
border: const OutlineInputBorder(),
),
),
TextField(
controller: _confirmPinController,
obscureText: true,
maxLength: 4,
keyboardType: TextInputType.number,
decoration: InputDecoration(
labelText: store.tr('ፒን (PIN) በድጋሚ ያረጋግጡ', 'Confirm 4-Digit PIN'),
border: const OutlineInputBorder(),
),
),
],
),
),
],
),
);
},
);
}
}
// === END OF register_flow.dart ===

