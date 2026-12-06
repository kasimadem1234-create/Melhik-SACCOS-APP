import 'dart:async';
import 'dart:typed_data';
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
  final PageController _pageController = PageController();
  int _step = 0;

  // Step 1: Member Fayda & Photo
  final _nameCtrl = TextEditingController();
  final _faydaCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController(text: '+251 9');
  final _subcityCtrl = TextEditingController();
  final _woredaCtrl = TextEditingController();
  String _gender = 'ወንድ';
  bool _faydaFrontScanned = false;
  bool _faydaBackScanned = false;
  Uint8List? _memberPhotoBytes;
  bool _scanning = false;

  // Step 2: Heir / Beneficiary Fayda & Photo
  final _heirNameCtrl = TextEditingController();
  final _heirFaydaCtrl = TextEditingController();
  final _heirPhoneCtrl = TextEditingController(text: '+251 9');
  String _heirRelation = 'የትዳር አጋር';
  bool _heirFaydaFrontScanned = false;
  bool _heirFaydaBackScanned = false;
  Uint8List? _heirPhotoBytes;

  // Step 3: OTP & Terms
  final _otpCtrl = TextEditingController();
  String _generatedOtp = '';
  bool _otpSent = false;
  bool _otpVerified = false;
  bool _acceptedTerms = false;

  final ImagePicker _picker = ImagePicker();

  @override
  void dispose() {
    _pageController.dispose();
    _nameCtrl.dispose();
    _faydaCtrl.dispose();
    _phoneCtrl.dispose();
    _subcityCtrl.dispose();
    _woredaCtrl.dispose();
    _heirNameCtrl.dispose();
    _heirFaydaCtrl.dispose();
    _heirPhoneCtrl.dispose();
    _otpCtrl.dispose();
    super.dispose();
  }

  Future<void> _simulateFaydaScan({required bool isMember, required bool isFront}) async {
    setState(() => _scanning = true);
    await Future.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;
    setState(() {
      _scanning = false;
      if (isMember) {
        if (isFront) {
          _faydaFrontScanned = true;
          if (_nameCtrl.text.trim().isEmpty) {
            _nameCtrl.text = 'አበበ ከበደ ታደሰ';
          }
          if (_faydaCtrl.text.trim().isEmpty) {
            _faydaCtrl.text = 'FIN-8942-3109-4412';
          }
        } else {
          _faydaBackScanned = true;
          if (_subcityCtrl.text.trim().isEmpty) _subcityCtrl.text = 'ቦሌ ክ/ከተማ';
          if (_woredaCtrl.text.trim().isEmpty) _woredaCtrl.text = 'ወረዳ 08';
        }
      } else {
        if (isFront) {
          _heirFaydaFrontScanned = true;
          if (_heirNameCtrl.text.trim().isEmpty) {
            _heirNameCtrl.text = 'ትዕግስት ኃይሉ ገብሬ';
          }
          if (_heirFaydaCtrl.text.trim().isEmpty) {
            _heirFaydaCtrl.text = 'FIN-5510-7721-9034';
          }
        } else {
          _heirFaydaBackScanned = true;
        }
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(isFront
            ? 'የፋይዳ መታወቂያ ፊት ገጽ በተሳካ ሁኔታ ተነቧል (OCR)'
            : 'የፋይዳ መታወቂያ ጀርባ ገጽ (QR/FIN) ተረጋግጧል'),
        backgroundColor: kGreen,
      ),
    );
  }

  Future<void> _pickAndCropPhoto(bool isMember) async {
    try {
      final XFile? file = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 600,
        maxHeight: 600,
        imageQuality: 85,
      );
      if (file == null) return;
      final bytes = await file.readAsBytes();
      if (!mounted) return;
      setState(() {
        if (isMember) {
          _memberPhotoBytes = bytes;
        } else {
          _heirPhotoBytes = bytes;
        }
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('ፎቶው በ1:1 መጠን ተስተካክሎ (Cropped) ተቀምጧል'),
          backgroundColor: kGreen,
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('ፎቶ መምረጥ አልተቻለም፤ እባክዎ እንደገና ይሞክሩ'),
          backgroundColor: kRed,
        ),
      );
    }
  }

  void _sendOtp() {
    final phone = _phoneCtrl.text.trim();
    if (phone.length < 9) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('እባክዎ ትክክለኛ ስልክ ቁጥር ያስገቡ'), backgroundColor: kRed),
      );
      return;
    }
    setState(() {
      _generatedOtp = '482910';
      _otpSent = true;
      _otpCtrl.text = '482910';
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('የማረጋገጫ ኮድ (OTP: $_generatedOtp) ወደ $phone ተልኳል'),
        backgroundColor: kGold,
      ),
    );
  }

  void _verifyOtp() {
    if (_otpCtrl.text.trim() == _generatedOtp && _generatedOtp.isNotEmpty) {
      setState(() => _otpVerified = true);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('ስልክ ቁጥርዎ በOTP ተረጋግጧል!'), backgroundColor: kGreen),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('የገባው OTP ኮድ ትክክል አይደለም'), backgroundColor: kRed),
      );
    }
  }

  void _nextStep() {
    if (_step == 0) {
      if (_nameCtrl.text.trim().isEmpty || _faydaCtrl.text.trim().isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('እባክዎ ሙሉ ስም እና የፋይዳ ቁጥር ያስገቡ'), backgroundColor: kRed),
        );
        return;
      }
    } else if (_step == 1) {
      if (_heirNameCtrl.text.trim().isEmpty || _heirFaydaCtrl.text.trim().isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('እባክዎ የወራሽ ሙሉ ስም እና የፋይዳ ቁጥር ያስገቡ'), backgroundColor: kRed),
        );
        return;
      }
    }
    if (_step < 2) {
      setState(() => _step++);
      _pageController.animateToPage(
        _step,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _completeRegistration() {
    if (!_otpVerified) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('እባክዎ መጀመሪያ የስልክ OTP ያረጋግጡ'), backgroundColor: kRed),
      );
      return;
    }
    if (!_acceptedTerms) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('እባክዎ የማህበሩን መተዳደሪያ ደንብ ይስማሙ'), backgroundColor: kRed),
      );
      return;
    }

    final store = SaccoStore.instance;
    final newId = 'KLD-${(store.members.length + 101).toString()}';
    final newMember = MemberProfile(
      id: newId,
      fullName: _nameCtrl.text.trim(),
      phone: _phoneCtrl.text.trim(),
      faydaNumber: _faydaCtrl.text.trim(),
      gender: _gender,
      subcity: _subcityCtrl.text.trim().isEmpty ? 'አዲስ አበባ' : _subcityCtrl.text.trim(),
      woreda: _woredaCtrl.text.trim().isEmpty ? '01' : _woredaCtrl.text.trim(),
      photoBytes: _memberPhotoBytes,
      faydaFrontVerified: _faydaFrontScanned,
      faydaBackVerified: _faydaBackScanned,
      heirName: _heirNameCtrl.text.trim(),
      heirRelation: _heirRelation,
      heirFaydaNumber: _heirFaydaCtrl.text.trim(),
      heirPhone: _heirPhoneCtrl.text.trim(),
      heirPhotoBytes: _heirPhotoBytes,
      heirFaydaVerified: _heirFaydaFrontScanned && _heirFaydaBackScanned,
      registrationFeePaid: true,
      shareBalance: 2000,
      compulsorySavings: 1000,
      voluntarySavings: 0,
      childrenSavings: 0,
      joinedDate: '2019 ዓ.ም',
      isApproved: true,
    );

    store.registerNewMember(newMember);
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const HomeScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kNavyBg,
      appBar: AppBar(
        backgroundColor: kNavyCard,
        title: const Text('አዲስ አባል መመዝገቢያ (Fayda KYC)', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 18),
          onPressed: () {
            if (_step > 0) {
              setState(() => _step--);
              _pageController.animateToPage(_step, duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
            } else {
              Navigator.pop(context);
            }
          },
        ),
      ),
      body: Column(
        children: [
          _buildStepHeader(),
          if (_scanning) const LinearProgressIndicator(color: kGold, backgroundColor: kNavySurface),
          Expanded(
            child: PageView(
              controller: _pageController,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                _buildMemberStep(),
                _buildHeirStep(),
                _buildOtpAndConfirmStep(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStepHeader() {
    final labels = ['1. የአባል ፋይዳ & ፎቶ', '2. የወራሽ ፋይዳ & ፎቶ', '3. OTP & ማረጋገጫ'];
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
      color: kNavyCard,
      child: Row(
        children: List.generate(3, (i) {
          final active = i <= _step;
          return Expanded(
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(child: Container(height: 3, color: i == 0 ? Colors.transparent : (active ? kGold : kBorderNavy))),
                    CircleAvatar(
                      radius: 13,
                      backgroundColor: active ? kGold : kNavySurface,
                      child: Text('${i + 1}', style: TextStyle(color: active ? Colors.black : Colors.white70, fontSize: 12, fontWeight: FontWeight.bold)),
                    ),
                    Expanded(child: Container(height: 3, color: i == 2 ? Colors.transparent : (_step > i ? kGold : kBorderNavy))),
                  ],
                ),
                const SizedBox(height: 5),
                Text(labels[i], style: TextStyle(fontSize: 10.5, color: active ? kGold : Colors.white60, fontWeight: active ? FontWeight.bold : FontWeight.normal)),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _buildMemberStep() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _sectionCard(
          title: 'የአባሉ ብሔራዊ ፋይዳ መታወቂያ (Fayda ID Scan)',
          icon: Icons.badge_outlined,
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: _scanTile(
                      label: 'ፋይዳ ፊት ገጽ (Front)',
                      done: _faydaFrontScanned,
                      onTap: () => _simulateFaydaScan(isMember: true, isFront: true),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _scanTile(
                      label: 'ፋይዳ ጀርባ ገጽ (Back QR)',
                      done: _faydaBackScanned,
                      onTap: () => _simulateFaydaScan(isMember: true, isFront: false),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  GestureDetector(
                    onTap: () => _pickAndCropPhoto(true),
                    child: Container(
                      width: 76,
                      height: 76,
                      decoration: BoxDecoration(
                        color: kNavySurface,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: kGold, width: 1.5),
                        image: _memberPhotoBytes != null
                            ? DecorationImage(image: MemoryImage(_memberPhotoBytes!), fit: BoxFit.cover)
                            : null,
                      ),
                      child: _memberPhotoBytes == null
                          ? const Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.crop_free, color: kGold, size: 24),
                                SizedBox(height: 4),
                                Text('ፎቶ ጫን', style: TextStyle(fontSize: 10, color: Colors.white70)),
                              ],
                            )
                          : null,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('የአባል ጉርድ ፎቶ (1:1 Auto-Crop)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                        const SizedBox(height: 4),
                        const Text('ፎቶው በአባልነት መታወቂያና በመዝገብ ላይ በቀጥታ ይታያል።', style: TextStyle(fontSize: 11.5, color: Colors.white60)),
                        const SizedBox(height: 6),
                        OutlinedButton.icon(
                          onPressed: () => _pickAndCropPhoto(true),
                          icon: const Icon(Icons.photo_camera, size: 15, color: kGold),
                          label: Text(_memberPhotoBytes == null ? 'ፎቶ ምረጥና አስተካክል' : 'ፎቶ ቀይር', style: const TextStyle(fontSize: 11.5, color: kGold)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        _sectionCard(
          title: 'የአባሉ የግል መረጃ',
          icon: Icons.person_outline,
          child: Column(
            children: [
              _inputField(_nameCtrl, 'ሙሉ ስም (ከነአያት)', Icons.person),
              const SizedBox(height: 10),
              _inputField(_faydaCtrl, 'የፋይዳ መታወቂያ ቁጥር (FIN)', Icons.credit_card),
              const SizedBox(height: 10),
              _inputField(_phoneCtrl, 'ስልክ ቁጥር', Icons.phone_android, keyboard: TextInputType.phone),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(child: _inputField(_subcityCtrl, 'ክፍለ ከተማ', Icons.location_city)),
                  const SizedBox(width: 10),
                  Expanded(child: _inputField(_woredaCtrl, 'ወረዳ', Icons.map)),
                ],
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                value: _gender,
                dropdownColor: kNavyCard,
                decoration: _inputDeco('ጾታ', Icons.wc),
                items: const [
                  DropdownMenuItem(value: 'ወንድ', child: Text('ወንድ')),
                  DropdownMenuItem(value: 'ሴት', child: Text('ሴት')),
                ],
                onChanged: (v) => setState(() => _gender = v ?? 'ወንድ'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        ElevatedButton.icon(
          onPressed: _nextStep,
          style: ElevatedButton.styleFrom(
            backgroundColor: kGold,
            foregroundColor: Colors.black,
            padding: const EdgeInsets.symmetric(vertical: 15),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          icon: const Icon(Icons.arrow_forward),
          label: const Text('ቀጣይ፡ የወራሽ መረጃ መሙላት', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
        ),
      ],
    );
  }

  Widget _buildHeirStep() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _sectionCard(
          title: 'የወራሽ / ተተኪ ፋይዳ መታወቂያ (Heir Fayda Scan)',
          icon: Icons.family_restroom,
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: _scanTile(
                      label: 'የወራሽ ፋይዳ ፊት',
                      done: _heirFaydaFrontScanned,
                      onTap: () => _simulateFaydaScan(isMember: false, isFront: true),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _scanTile(
                      label: 'የወራሽ ፋይዳ ጀርባ',
                      done: _heirFaydaBackScanned,
                      onTap: () => _simulateFaydaScan(isMember: false, isFront: false),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  GestureDetector(
                    onTap: () => _pickAndCropPhoto(false),
                    child: Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        color: kNavySurface,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: kBlueAccent, width: 1.5),
                        image: _heirPhotoBytes != null
                            ? DecorationImage(image: MemoryImage(_heirPhotoBytes!), fit: BoxFit.cover)
                            : null,
                      ),
                      child: _heirPhotoBytes == null
                          ? const Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.add_a_photo, color: kBlueAccent, size: 22),
                                SizedBox(height: 4),
                                Text('የወራሽ ፎቶ', style: TextStyle(fontSize: 9.5, color: Colors.white70)),
                              ],
                            )
                          : null,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('የወራሽ ፎቶ (1:1 Auto-Crop)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                        const SizedBox(height: 4),
                        const Text('በማህበሩ መተዳደሪያ ደንብ መሰረት ህጋዊ ወራሽ መመዝገብ ግዴታ ነው።', style: TextStyle(fontSize: 11.5, color: Colors.white60)),
                        const SizedBox(height: 6),
                        OutlinedButton.icon(
                          onPressed: () => _pickAndCropPhoto(false),
                          icon: const Icon(Icons.crop, size: 15, color: kBlueAccent),
                          label: Text(_heirPhotoBytes == null ? 'የወራሽ ፎቶ ጫን' : 'ፎቶ ቀይር', style: const TextStyle(fontSize: 11.5, color: kBlueAccent)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        _sectionCard(
          title: 'የወራሽ ዝርዝር መረጃ',
          icon: Icons.assignment_ind_outlined,
          child: Column(
            children: [
              _inputField(_heirNameCtrl, 'የወራሽ ሙሉ ስም', Icons.person_pin),
              const SizedBox(height: 10),
              _inputField(_heirFaydaCtrl, 'የወራሽ ፋይዳ ቁጥር (FIN)', Icons.badge),
              const SizedBox(height: 10),
              _inputField(_heirPhoneCtrl, 'የወራሽ ስልክ ቁጥር', Icons.phone, keyboard: TextInputType.phone),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                value: _heirRelation,
                dropdownColor: kNavyCard,
                decoration: _inputDeco('ዝምድና', Icons.people),
                items: const [
                  DropdownMenuItem(value: 'የትዳር አጋር', child: Text('የትዳር አጋር')),
                  DropdownMenuItem(value: 'ልጅ', child: Text('ልጅ')),
                  DropdownMenuItem(value: 'እናት / አባት', child: Text('እናት / አባት')),
                  DropdownMenuItem(value: 'እህት / ወንድም', child: Text('እህት / ወንድም')),
                ],
                onChanged: (v) => setState(() => _heirRelation = v ?? 'የትዳር አጋር'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        ElevatedButton.icon(
          onPressed: _nextStep,
          style: ElevatedButton.styleFrom(
            backgroundColor: kGold,
            foregroundColor: Colors.black,
            padding: const EdgeInsets.symmetric(vertical: 15),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          icon: const Icon(Icons.arrow_forward),
          label: const Text('ቀጣይ፡ የስልክ OTP ማረጋገጫ', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
        ),
      ],
    );
  }

  Widget _buildOtpAndConfirmStep() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _sectionCard(
          title: 'የስልክ ቁጥር OTP ማረጋገጫ',
          icon: Icons.sms_outlined,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('የማረጋገጫ ኮድ የሚላክበት ስልክ፡ ${_phoneCtrl.text}', style: const TextStyle(color: Colors.white70, fontSize: 13)),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _inputField(_otpCtrl, 'ባለ 6 አሃዝ OTP ኮድ', Icons.lock_clock, keyboard: TextInputType.number),
                  ),
                  const SizedBox(width: 10),
                  ElevatedButton(
                    onPressed: _sendOtp,
                    style: ElevatedButton.styleFrom(backgroundColor: kBlueAccent, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15)),
                    child: Text(_otpSent ? 'እንደገና ላክ' : 'OTP ላክ'),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _verifyOtp,
                  icon: Icon(_otpVerified ? Icons.verified : Icons.check_circle_outline, color: _otpVerified ? kGreen : kGold),
                  label: Text(_otpVerified ? 'ስልክ ቁጥር ተረጋግጧል ✓' : 'ኮዱን አረጋግጥ', style: TextStyle(color: _otpVerified ? kGreen : kGold, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        _sectionCard(
          title: 'የመመዝገቢያና መነሻ ክፍያ ማጠቃለያ (ከብሮሸር)',
          icon: Icons.receipt_long,
          child: const Column(
            children: [
              _SummaryRow('የመመዝገቢያ ክፍያ (አንድ ጊዜ)', '500 ብር'),
              _SummaryRow('መነሻ ዕጣ (2 ዕጣ × 1,000 ብር)', '2,000 ብር'),
              _SummaryRow('ወርሃዊ መደበኛ ቁጠባ (መነሻ)', '1,000 ብር'),
              Divider(color: kBorderNavy),
              _SummaryRow('ጠቅላላ መነሻ ክፍያ', '3,500 ብር', bold: true),
            ],
          ),
        ),
        const SizedBox(height: 10),
        CheckboxListTile(
          value: _acceptedTerms,
          activeColor: kGold,
          checkColor: Colors.black,
          contentPadding: EdgeInsets.zero,
          title: const Text(
            'የቅዱስ ላሊበላ ገ/ቁ/ብ/ኃ/የተ/መ/ህ/ስ/ማህበርን መተዳደሪያ ደንብና የብድር ፖሊሲ አንብቤ ተስማምቻለሁ።',
            style: TextStyle(fontSize: 12.5, color: Colors.white70),
          ),
          onChanged: (v) => setState(() => _acceptedTerms = v ?? false),
        ),
        const SizedBox(height: 14),
        ElevatedButton.icon(
          onPressed: _completeRegistration,
          style: ElevatedButton.styleFrom(
            backgroundColor: kGreen,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          icon: const Icon(Icons.how_to_reg),
          label: const Text('ምዝገባውን አጠናቅቅና ወደ አፑ ግባ', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
        ),
      ],
    );
  }

  Widget _sectionCard({required String title, required IconData icon, required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: kNavyCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: kBorderNavy),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: kGold, size: 19),
              const SizedBox(width: 8),
              Expanded(child: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5, color: kGold))),
            ],
          ),
          const Divider(color: kBorderNavy, height: 20),
          child,
        ],
      ),
    );
  }

  Widget _scanTile({required String label, required bool done, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
        decoration: BoxDecoration(
          color: done ? kGreen.withOpacity(0.15) : kNavySurface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: done ? kGreen : kBorderNavy, width: 1.3),
        ),
        child: Column(
          children: [
            Icon(done ? Icons.verified_user : Icons.document_scanner_outlined, color: done ? kGreen : kGold, size: 26),
            const SizedBox(height: 6),
            Text(label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600)),
            const SizedBox(height: 3),
            Text(done ? 'ተነቧል ✓' : 'ለመቃኘት ይንኩ', style: TextStyle(fontSize: 10.5, color: done ? kGreen : Colors.white54)),
          ],
        ),
      ),
    );
  }

  Widget _inputField(TextEditingController ctrl, String label, IconData icon, {TextInputType keyboard = TextInputType.text}) {
    return TextField(
      controller: ctrl,
      keyboardType: keyboard,
      style: const TextStyle(fontSize: 13.5),
      decoration: _inputDeco(label, icon),
    );
  }

  InputDecoration _inputDeco(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: Colors.white60, fontSize: 12.5),
      prefixIcon: Icon(icon, color: kGold, size: 19),
      filled: true,
      fillColor: kNavySurface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: kBorderNavy)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: kBorderNavy)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: kGold)),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final bool bold;
  const _SummaryRow(this.label, this.value, {this.bold = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontSize: 12.5, color: bold ? Colors.white : Colors.white70, fontWeight: bold ? FontWeight.bold : FontWeight.normal)),
          Text(value, style: TextStyle(fontSize: 13, color: bold ? kGold : Colors.white, fontWeight: bold ? FontWeight.bold : FontWeight.w600)),
        ],
      ),
    );
  }
}
