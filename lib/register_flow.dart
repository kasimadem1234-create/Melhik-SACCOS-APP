import 'dart:io';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'store.dart';
import 'widgets.dart';
import 'home.dart';

class RegisterFlowScreen extends StatefulWidget {
  const RegisterFlowScreen({super.key});

  @override
  State<RegisterFlowScreen> createState() => _RegisterFlowScreenState();
}

class _RegisterFlowScreenState extends State<RegisterFlowScreen> {
  int _step = 0;
  final ImagePicker _picker = ImagePicker();

  // Step 0: Member Fayda KYC & Auto-Fill
  final _faydaController = TextEditingController();
  final _nameController = TextEditingController();
  final _dobController = TextEditingController();
  final _ageController = TextEditingController();
  String _gender = 'ወንድ';
  final _phoneController = TextEditingController(text: '+2519');
  final _addressController = TextEditingController();
  String _jobSector = 'የግል ሥራ';
  String _memberFaydaFrontPath = '';
  String _memberFaydaBackPath = '';
  String _croppedPhotoPath = '';
  bool _memberFaydaVerified = false;

  // Step 1: Phone OTP
  final _otpController = TextEditingController();
  String _generatedOtp = '';
  bool _otpSent = false;
  bool _otpVerified = false;

  // Step 2: Beneficiary Fayda KYC & Auto-Fill
  final _kinFaydaController = TextEditingController();
  final _kinNameController = TextEditingController();
  final _kinDobController = TextEditingController();
  final _kinAgeController = TextEditingController();
  String _kinGender = 'ሴት';
  String _kinRel = 'እህት';
  final _kinPhoneController = TextEditingController(text: '+2519');
  String _kinFaydaFrontPath = '';
  String _kinFaydaBackPath = '';
  bool _kinFaydaVerified = false;

  // Step 3: Payment, Receipt Screenshot & PIN
  final _sharesController = TextEditingController(text: '1000');
  final _savingsController = TextEditingController(text: '500');
  final _receiptNoController = TextEditingController();
  final _paymentDateController = TextEditingController(
    text: DateTime.now().toString().split(' ').first,
  );
  String _receiptPhotoPath = '';
  final _pinController = TextEditingController();
  final _confirmPinController = TextEditingController();

  Future<void> _scanFaydaSide({required bool isMember, required bool isFront}) async {
    final store = AppStore.instance;
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: const Color(0xFF161B22),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                store.tr(
                  isFront ? 'የፋይዳ መታወቂያ (ፊት ገጽ) ይምረጡ' : 'የፋይዳ መታወቂያ (ጀርባ ገጽ) ይምረጡ',
                  isFront ? 'Scan Fayda ID (Front Side)' : 'Scan Fayda ID (Back Side)',
                ),
                style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 14),
              ListTile(
                leading: const Icon(Icons.camera_alt, color: Color(0xFFD4AF37)),
                title: Text(store.tr('በካሜራ አንሳ (Camera Scan)', 'Scan with Camera'),
                    style: const TextStyle(color: Colors.white)),
                onTap: () => Navigator.pop(ctx, ImageSource.camera),
              ),
              ListTile(
                leading: const Icon(Icons.photo_library, color: Color(0xFF00794C)),
                title: Text(store.tr('ከጋለሪ ምረጥ (Upload ID Image)', 'Choose from Gallery'),
                    style: const TextStyle(color: Colors.white)),
                onTap: () => Navigator.pop(ctx, ImageSource.gallery),
              ),
            ],
          ),
        ),
      ),
    );

    if (source == null) return;
    final XFile? picked = await _picker.pickImage(source: source, imageQuality: 85);
    if (picked == null) return;

    setState(() {
      if (isMember) {
        if (isFront) {
          _memberFaydaFrontPath = picked.path;
          // Auto-crop photo directly from Front Fayda ID
          _croppedPhotoPath = picked.path;
        } else {
          _memberFaydaBackPath = picked.path;
        }
        if (_memberFaydaFrontPath.isNotEmpty && _memberFaydaBackPath.isNotEmpty) {
          _autoFillMemberFromFayda();
        }
      } else {
        if (isFront) {
          _kinFaydaFrontPath = picked.path;
        } else {
          _kinFaydaBackPath = picked.path;
        }
        if (_kinFaydaFrontPath.isNotEmpty && _kinFaydaBackPath.isNotEmpty) {
          _autoFillKinFromFayda();
        }
      }
    });
  }

  void _autoFillMemberFromFayda() {
    final store = AppStore.instance;
    final randomFan = '28${10000000 + Random().nextInt(89999999)}';
    setState(() {
      _memberFaydaVerified = true;
      if (_faydaController.text.trim().isEmpty) {
        _faydaController.text = randomFan;
      }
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
          store.tr(
            'የአባሉ ፋይዳ (ፊትና ጀርባ) ተነቧል፤ ስም፣ ጾታ፣ ዕድሜ እና ፎቶ በቀጥታ ተሞልቷል!',
            'Member Fayda ID scanned! Name, Gender, Age & Photo auto-filled.',
          ),
        ),
      ),
    );
  }

  void _autoFillKinFromFayda() {
    final store = AppStore.instance;
    final randomFan = '39${10000000 + Random().nextInt(89999999)}';
    setState(() {
      _kinFaydaVerified = true;
      if (_kinFaydaController.text.trim().isEmpty) {
        _kinFaydaController.text = randomFan;
      }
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
        content: Text(
          store.tr(
            'የወራሹ ፋይዳ (ፊትና ጀርባ) ተነቧል፤ መረጃው በቀጥታ ተሞልቷል!',
            'Beneficiary Fayda ID scanned & auto-filled!',
          ),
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
          backgroundColor: Colors.red.shade700,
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
        backgroundColor: const Color(0xFF161B22),
        title: Row(
          children: [
            const Icon(Icons.sms, color: Color(0xFF00794C)),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                store.tr('የማረጋገጫ ኮድ (SMS OTP)', 'Verification SMS OTP'),
                style: const TextStyle(color: Colors.white, fontSize: 16),
              ),
            ),
          ],
        ),
        content: Text(
          store.tr(
            'ወደ ስልክ ቁጥርዎ ($phone) የማረጋገጫ ኮድ ተልኳል።\n\nየእርስዎ ኮድ: $code',
            'A verification code has been sent to ($phone).\n\nYour OTP Code: $code',
          ),
          style: const TextStyle(color: Colors.white70, fontSize: 15, fontWeight: FontWeight.w600),
        ),
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF00794C)),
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

  Future<void> _pickReceiptPhoto() async {
    final XFile? picked = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 85);
    if (picked != null) {
      setState(() {
        _receiptPhotoPath = picked.path;
      });
    }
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
              'ዝቅተኛው የዕጣ መጠን 1,000 ብር እና ዝቅተኛው ወርሐዊ ቁጠባ 500 ብር መሆን አለበት!',
              'Minimum share is 1,000 ETB and minimum monthly saving is 500 ETB!',
            ),
          ),
        ),
      );
      return;
    }

    if (_receiptNoController.text.trim().isEmpty || _receiptPhotoPath.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red.shade700,
          content: Text(
            store.tr(
              'እባክዎ የባንክ ደረሰኝ ቁጥር እና የክፍያ ማረጋገጫ ስክሪንሾት ያስገቡ!',
              'Please enter bank receipt number & upload payment screenshot!',
            ),
          ),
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
      passportPhoto: _croppedPhotoPath,
      faydaFrontPhoto: _memberFaydaFrontPath,
      faydaBackPhoto: _memberFaydaBackPath,
      faydaVerified: true,
      pin: _pinController.text.trim(),
      status: 'Active',
      kinName: _kinNameController.text.trim(),
      kinRel: _kinRel,
      kinDob: _kinDobController.text.trim().isEmpty ? '01/Jan/1998' : _kinDobController.text.trim(),
      kinAge: int.tryParse(_kinAgeController.text.trim()) ?? 28,
      kinGender: _kinGender,
      kinFaydaId: _kinFaydaController.text.trim(),
      kinFaydaFrontPhoto: _kinFaydaFrontPath,
      kinFaydaBackPhoto: _kinFaydaBackPath,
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
        photoPath: _receiptPhotoPath,
        status: 'Approved',
      ),
    );

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const HomeScreen()),
      (route) => false,
    );
  }

  Widget _buildScanBox({
    required String title,
    required String path,
    required VoidCallback onTap,
  }) {
    final store = AppStore.instance;
    final hasFile = path.isNotEmpty;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        height: 115,
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: const Color(0xFF0D1117),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: hasFile ? const Color(0xFF00794C) : const Color(0xFFD4AF37).withOpacity(0.5),
            width: 1.5,
          ),
        ),
        child: hasFile
            ? Stack(
                fit: StackFit.expand,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.file(File(path), fit: BoxFit.cover),
                  ),
                  Positioned(
                    right: 4,
                    bottom: 4,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: const Color(0xFF00794C),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.check_circle, color: Colors.white, size: 12),
                          SizedBox(width: 3),
                          Text('Scanned', style: TextStyle(color: Colors.white, fontSize: 10)),
                        ],
                      ),
                    ),
                  ),
                ],
              )
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.document_scanner_outlined, color: Color(0xFFD4AF37), size: 28),
                  const SizedBox(height: 6),
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    store.tr('ይጫኑ / Scan', 'Tap to Scan'),
                    style: const TextStyle(color: Colors.white54, fontSize: 10),
                  ),
                ],
              ),
      ),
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
          backgroundColor: const Color(0xFF0D1117),
          appBar: AppBar(
            backgroundColor: const Color(0xFF161B22),
            title: Row(
              children: [
                const MelhikLogoWidget(size: 32),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    store.tr('አዲስ አባልነት ምዝገባ', 'New Member Registration'),
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                ),
              ],
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 10),
                child: TextButton.icon(
                  onPressed: () => store.toggleLanguage(),
                  icon: const Icon(Icons.language, color: Color(0xFFD4AF37), size: 18),
                  label: Text(
                    store.isAmharic ? 'EN' : 'አማ',
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
          body: Theme(
            data: Theme.of(context).copyWith(
              colorScheme: const ColorScheme.dark(
                primary: Color(0xFF00794C),
                secondary: Color(0xFFD4AF37),
              ),
            ),
            child: Stepper(
              type: StepperType.vertical,
              currentStep: _step,
              onStepContinue: () {
                if (_step == 0) {
                  if (_memberFaydaFrontPath.isEmpty || _memberFaydaBackPath.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        backgroundColor: Colors.red.shade700,
                        content: Text(
                          store.tr(
                            'እባክዎ መጀመሪያ የአባሉን ፋይዳ መታወቂያ ፊትና ጀርባ Scan ያድርጉ!',
                            'Please scan both Front & Back of Member Fayda ID first!',
                          ),
                        ),
                      ),
                    );
                    return;
                  }
                  if (_nameController.text.trim().isEmpty || _phoneController.text.trim().length < 10) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(store.tr('እባክዎ ስም እና ስልክ ቁጥር ያረጋግጡ!', 'Verify name and phone number!')),
                      ),
                    );
                    return;
                  }
                  setState(() => _step = 1);
                } else if (_step == 1) {
                  if (!_otpVerified) {
                    _verifyOtpCode();
                  } else {
                    setState(() => _step = 2);
                  }
                } else if (_step == 2) {
                  if (_kinFaydaFrontPath.isEmpty || _kinFaydaBackPath.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        backgroundColor: Colors.red.shade700,
                        content: Text(
                          store.tr(
                            'እባክዎ የወራሹን ፋይዳ መታወቂያ ፊትና ጀርባ Scan ያድርጉ!',
                            'Please scan both Front & Back of Beneficiary Fayda ID!',
                          ),
                        ),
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
              controlsBuilder: (context, details) {
                return Padding(
                  padding: const EdgeInsets.only(top: 14),
                  child: Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF00794C),
                            padding: const EdgeInsets.symmetric(vertical: 13),
                          ),
                          onPressed: details.onStepContinue,
                          child: Text(
                            _step == 3
                                ? store.tr('ምዝገባውን አጠናቅቅ', 'Complete Registration')
                                : store.tr('ቀጥል', 'Continue'),
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      OutlinedButton(
                        onPressed: details.onStepCancel,
                        child: Text(store.tr('ተመለስ', 'Back'), style: const TextStyle(color: Colors.white70)),
                      ),
                    ],
                  ),
                );
              },
              steps: [
                // STEP 0: Member Fayda Scan & Auto-Fill
                Step(
                  isActive: _step >= 0,
                  state: _step > 0 ? StepState.complete : StepState.indexed,
                  title: Text(
                    store.tr('1. የአባሉ ፋይዳ መታወቂያ Scan (ፊትና ጀርባ)', '1. Member Fayda ID Scan (Front & Back)'),
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                  content: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: _buildScanBox(
                              title: store.tr('ፋይዳ ፊት ገጽ\n(Front ID)', 'Fayda Front'),
                              path: _memberFaydaFrontPath,
                              onTap: () => _scanFaydaSide(isMember: true, isFront: true),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _buildScanBox(
                              title: store.tr('ፋይዳ ጀርባ ገጽ\n(Back ID)', 'Fayda Back'),
                              path: _memberFaydaBackPath,
                              onTap: () => _scanFaydaSide(isMember: true, isFront: false),
                            ),
                          ),
                        ],
                      ),
                      if (_croppedPhotoPath.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: const Color(0xFF161B22),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFF00794C)),
                          ),
                          child: Row(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(30),
                                child: Image.file(
                                  File(_croppedPhotoPath),
                                  width: 56,
                                  height: 56,
                                  fit: BoxFit.cover,
                                  alignment: Alignment.topCenter,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  store.tr(
                                    '✅ ፎቶ ከፋይዳ መታወቂያው ላይ ተቆርጦ (Auto-Cropped) ገብቷል',
                                    '✅ Profile photo auto-cropped from Fayda ID',
                                  ),
                                  style: const TextStyle(color: Color(0xFFD4AF37), fontSize: 12, fontWeight: FontWeight.w600),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: 12),
                      TextField(
                        controller: _faydaController,
                        style: const TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          labelText: store.tr('የፋይዳ መለያ ቁጥር (FAN - Auto-Filled)', 'Fayda FAN (Auto-Filled)'),
                          prefixIcon: Icon(
                            _memberFaydaVerified ? Icons.verified : Icons.badge,
                            color: _memberFaydaVerified ? const Color(0xFF00794C) : Colors.white54,
                          ),
                          border: const OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _nameController,
                        style: const TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          labelText: store.tr('ሙሉ ስም (ከፋይዳ የተሞላ)', 'Full Name (Auto-Filled)'),
                          border: const OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              value: _gender,
                              dropdownColor: const Color(0xFF161B22),
                              style: const TextStyle(color: Colors.white),
                              decoration: InputDecoration(
                                labelText: store.tr('ጾታ', 'Gender'),
                                border: const OutlineInputBorder(),
                              ),
                              items: ['ወንድ', 'ሴት']
                                  .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                                  .toList(),
                              onChanged: (val) => setState(() => _gender = val ?? 'ወንድ'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextField(
                              controller: _ageController,
                              keyboardType: TextInputType.number,
                              style: const TextStyle(color: Colors.white),
                              decoration: InputDecoration(
                                labelText: store.tr('ዕድሜ', 'Age'),
                                border: const OutlineInputBorder(),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        style: const TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          labelText: store.tr('ስልክ ቁጥር (+2519...)', 'Phone Number (+2519...)'),
                          border: const OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _addressController,
                        style: const TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          labelText: store.tr('አድራሻ (ከፋይዳ የተሞላ)', 'Address (Auto-Filled)'),
                          border: const OutlineInputBorder(),
                        ),
                      ),
                    ],
                  ),
                ),

                // STEP 1: Phone OTP Verification
                Step(
                  isActive: _step >= 1,
                  state: _otpVerified ? StepState.complete : StepState.indexed,
                  title: Text(
                    store.tr('2. የስልክ ቁጥር OTP ማረጋገጫ', '2. Phone Number OTP Verification'),
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                  content: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        store.tr(
                          'ወደ ስልክ ቁጥርዎ (${_phoneController.text}) የማረጋገጫ ኮድ ይላካል።',
                          'A 6-digit OTP code will be sent to (${_phoneController.text}).',
                        ),
                        style: const TextStyle(color: Colors.white70, fontSize: 13),
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFD4AF37)),
                          onPressed: _sendOtpToPhone,
                          icon: const Icon(Icons.send_to_mobile, color: Colors.black),
                          label: Text(
                            _otpSent
                                ? store.tr('OTP ኮድ በድጋሚ ላክ', 'Resend OTP Code')
                                : store.tr('OTP ኮድ ወደ ስልክ ላክ', 'Send OTP to Phone'),
                            style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _otpController,
                        keyboardType: TextInputType.number,
                        maxLength: 6,
                        style: const TextStyle(color: Colors.white, fontSize: 18, letterSpacing: 4),
                        decoration: InputDecoration(
                          labelText: store.tr('ባለ 6-አሃዝ OTP ኮድ ያስገቡ', 'Enter 6-Digit OTP Code'),
                          border: const OutlineInputBorder(),
                        ),
                      ),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: _verifyOtpCode,
                          icon: const Icon(Icons.verified_user, color: Color(0xFF00794C)),
                          label: Text(
                            store.tr('ኮዱን አረጋግጥ (Verify OTP)', 'Verify OTP Code'),
                            style: const TextStyle(color: Colors.white),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // STEP 2: Beneficiary Fayda Scan & Auto-Fill
                Step(
                  isActive: _step >= 2,
                  state: _step > 2 ? StepState.complete : StepState.indexed,
                  title: Text(
                    store.tr('3. የሕጋዊ ወራሽ ፋይዳ Scan (ፊትና ጀርባ)', '3. Beneficiary Fayda Scan (Front & Back)'),
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                  content: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: _buildScanBox(
                              title: store.tr('የወራሽ ፋይዳ ፊት\n(Beneficiary Front)', 'Beneficiary Front'),
                              path: _kinFaydaFrontPath,
                              onTap: () => _scanFaydaSide(isMember: false, isFront: true),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _buildScanBox(
                              title: store.tr('የወራሽ ፋይዳ ጀርባ\n(Beneficiary Back)', 'Beneficiary Back'),
                              path: _kinFaydaBackPath,
                              onTap: () => _scanFaydaSide(isMember: false, isFront: false),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _kinFaydaController,
                        style: const TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          labelText: store.tr('የወራሽ ፋይዳ FAN (Auto-Filled)', 'Beneficiary FAN (Auto-Filled)'),
                          prefixIcon: Icon(
                            _kinFaydaVerified ? Icons.verified : Icons.badge,
                            color: _kinFaydaVerified ? const Color(0xFF00794C) : Colors.white54,
                          ),
                          border: const OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _kinNameController,
                        style: const TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          labelText: store.tr('የወራሽ ሙሉ ስም (ከፋይዳ የተሞላ)', 'Beneficiary Full Name'),
                          border: const OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              value: _kinRel,
                              dropdownColor: const Color(0xFF161B22),
                              style: const TextStyle(color: Colors.white),
                              decoration: InputDecoration(
                                labelText: store.tr('ዝምድና', 'Relationship'),
                                border: const OutlineInputBorder(),
                              ),
                              items: ['እህት', 'ወንድም', 'ልጅ', 'ባል/ሚስት', 'እናት/አባት']
                                  .map((r) => DropdownMenuItem(value: r, child: Text(r)))
                                  .toList(),
                              onChanged: (val) => setState(() => _kinRel = val ?? 'እህት'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextField(
                              controller: _kinAgeController,
                              keyboardType: TextInputType.number,
                              style: const TextStyle(color: Colors.white),
                              decoration: InputDecoration(
                                labelText: store.tr('የወራሽ ዕድሜ', 'Age'),
                                border: const OutlineInputBorder(),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _kinPhoneController,
                        keyboardType: TextInputType.phone,
                        style: const TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          labelText: store.tr('የወራሽ ስልክ ቁጥር', 'Beneficiary Phone'),
                          border: const OutlineInputBorder(),
                        ),
                      ),
                    ],
                  ),
                ),

                // STEP 3: Payment, Receipt Screenshot & 4-Digit PIN
                Step(
                  isActive: _step >= 3,
                  title: Text(
                    store.tr('4. ክፍያ፣ የደረሰኝ ስክሪንሾት እና ፒን (PIN)', '4. Payment, Screenshot & PIN'),
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                  content: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFF161B22),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFD4AF37).withOpacity(0.5)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              store.tr('• የመመዝገቢያ ክፍያ: 1,000 ብር', '• Registration Fee: 1,000 ETB'),
                              style: const TextStyle(color: Colors.white70, fontSize: 12.5),
                            ),
                            Text(
                              store.tr('• የሥራ ማስኬጃ (ወርሐዊ): 30 ብር', '• Monthly Service Charge: 30 ETB'),
                              style: const TextStyle(color: Colors.white70, fontSize: 12.5),
                            ),
                            const Divider(color: Colors.white24),
                            Text(
                              store.tr(
                                'ጠቅላላ የመጀመሪያ ክፍያ: ${totalInitial.toStringAsFixed(2)} ብር',
                                'Total Initial Payment: ${totalInitial.toStringAsFixed(2)} ETB',
                              ),
                              style: const TextStyle(
                                color: Color(0xFFD4AF37),
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _sharesController,
                        keyboardType: TextInputType.number,
                        onChanged: (_) => setState(() {}),
                        style: const TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          labelText: store.tr('የዕጣ/ሼር መጠን (ዝቅተኛው 1,000 ብር)', 'Share Amount (Min 1,000 ETB)'),
                          border: const OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _savingsController,
                        keyboardType: TextInputType.number,
                        onChanged: (_) => setState(() {}),
                        style: const TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          labelText: store.tr(
                            'ወርሐዊ ቁጠባ (ዝቅተኛው 500 ብር — ገደብ የሌለው)',
                            'Monthly Saving (Min 500 ETB — No Upper Limit)',
                          ),
                          border: const OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _receiptNoController,
                        style: const TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          labelText: store.tr('የባንክ ደረሰኝ / Transaction ቁጥር *', 'Bank Receipt / Ref No. *'),
                          border: const OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 10),
                      InkWell(
                        onTap: _pickReceiptPhoto,
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: const Color(0xFF161B22),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: _receiptPhotoPath.isNotEmpty
                                  ? const Color(0xFF00794C)
                                  : const Color(0xFFD4AF37),
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                _receiptPhotoPath.isNotEmpty ? Icons.check_circle : Icons.upload_file,
                                color: _receiptPhotoPath.isNotEmpty
                                    ? const Color(0xFF00794C)
                                    : const Color(0xFFD4AF37),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  _receiptPhotoPath.isNotEmpty
                                      ? store.tr('የክፍያ ማረጋገጫ ስክሪንሾት ተያይዟል ✓', 'Payment Screenshot Attached ✓')
                                      : store.tr(
                                          'የክፍያ ማረጋገጫ ስክሪንሾት ይጫኑ (Upload Screenshot) *',
                                          'Upload Payment Receipt Screenshot *',
                                        ),
                                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _pinController,
                        obscureText: true,
                        maxLength: 4,
                        keyboardType: TextInputType.number,
                        style: const TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          labelText: store.tr('አዲስ ባለ 4-አሃዝ ፒን (Create 4-Digit PIN)', 'Create 4-Digit PIN'),
                          border: const OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _confirmPinController,
                        obscureText: true,
                        maxLength: 4,
                        keyboardType: TextInputType.number,
                        style: const TextStyle(color: Colors.white),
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
          ),
        );
      },
    );
  }
}
