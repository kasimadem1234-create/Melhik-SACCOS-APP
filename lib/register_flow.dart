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
  int _step = 0;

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

  final _otpController = TextEditingController();
  String _generatedOtp = '';
  bool _otpSent = false;
  bool _otpVerified = false;

  final _kinFaydaController = TextEditingController();
  final _kinNameController = TextEditingController();
  final _kinDobController = TextEditingController();
  final _kinAgeController = TextEditingController();
  String _kinGender = 'ሴት';
  String _kinRel = 'እህት';
  final _kinPhoneController = TextEditingController(text: '+2519');
  bool _kinFaydaVerified = false;

  final _sharesController = TextEditingController(text: '1000');
  final _savingsController = TextEditingController(text: '500');
  final _receiptNoController = TextEditingController();
  final _paymentDateController = TextEditingController(
    text: DateTime.now().toString().split(' ').first,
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
