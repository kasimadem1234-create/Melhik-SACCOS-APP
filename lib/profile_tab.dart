import 'package:flutter/material.dart';
import 'store.dart';
import 'widgets.dart';
import 'onboarding.dart';

class ProfileTab extends StatefulWidget {
  const ProfileTab({super.key});

  @override
  State<ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends State<ProfileTab> {
  void _showChangePinDialog(BuildContext context, AppStore store, MemberModel member) {
    final oldPinCtrl = TextEditingController();
    final newPinCtrl = TextEditingController();
    final confirmPinCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF161B22),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            const Icon(Icons.lock_reset, color: Color(0xFFD4AF37)),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                store.tr('የይለፍ ቃል (PIN) ቀይር', 'Change 4-Digit PIN'),
                style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: oldPinCtrl,
                obscureText: true,
                maxLength: 4,
                keyboardType: TextInputType.number,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  labelText: store.tr('የአሁኑ ፒን (Current PIN)', 'Current PIN'),
                  labelStyle: const TextStyle(color: Colors.white70),
                  filled: true,
                  fillColor: const Color(0xFF0D1117),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: newPinCtrl,
                obscureText: true,
                maxLength: 4,
                keyboardType: TextInputType.number,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  labelText: store.tr('አዲስ ባለ 4-አሃዝ ፒን (New PIN)', 'New 4-Digit PIN'),
                  labelStyle: const TextStyle(color: Colors.white70),
                  filled: true,
                  fillColor: const Color(0xFF0D1117),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: confirmPinCtrl,
                obscureText: true,
                maxLength: 4,
                keyboardType: TextInputType.number,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  labelText: store.tr('አዲሱን ፒን ያረጋግጡ (Confirm PIN)', 'Confirm New PIN'),
                  labelStyle: const TextStyle(color: Colors.white70),
                  filled: true,
                  fillColor: const Color(0xFF0D1117),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(store.tr('ይቅር', 'Cancel'), style: const TextStyle(color: Colors.white60)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF00794C),
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              if (oldPinCtrl.text.trim() != member.pin) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    backgroundColor: Colors.red.shade700,
                    content: Text(store.tr('የአሁኑ ፒን (PIN) ትክክል አይደለም!', 'Current PIN is incorrect!')),
                  ),
                );
                return;
              }
              if (newPinCtrl.text.trim().length != 4 ||
                  newPinCtrl.text.trim() != confirmPinCtrl.text.trim()) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    backgroundColor: Colors.red.shade700,
                    content: Text(store.tr('አዲሱ ፒን በትክክል አልተመሳሰለም!', 'New PINs do not match!')),
                  ),
                );
                return;
              }
              store.changeMemberPin(member.memberId, newPinCtrl.text.trim());
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  backgroundColor: const Color(0xFF00794C),
                  content: Text(store.tr('የይለፍ ቃል (PIN) በተሳካ ሁኔታ ተቀይሯል!', 'PIN updated successfully!')),
                ),
              );
            },
            child: Text(store.tr('ቀይር', 'Save PIN')),
          ),
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String label, String value, {bool verified = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: const Color(0xFFD4AF37)),
          const SizedBox(width: 10),
          Expanded(
            flex: 4,
            child: Text(
              label,
              style: const TextStyle(color: Colors.white60, fontSize: 13),
            ),
          ),
          Expanded(
            flex: 5,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Flexible(
                  child: Text(
                    value.isEmpty ? '-' : value,
                    textAlign: TextAlign.right,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                if (verified) ...[
                  const SizedBox(width: 4),
                  const Icon(Icons.verified, color: Color(0xFF00C853), size: 16),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = AppStore.instance;

    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final member = store.currentMember;
        if (member == null) {
          return const Center(child: CircularProgressIndicator());
        }

        return SecureScreenWrapper(
          child: Scaffold(
            backgroundColor: const Color(0xFF0D1117),
            body: SafeArea(
              child: Column(
                children: [
                  MemberPersistentHeader(member: member),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Top Profile Identity Card
                          Container(
                            padding: const EdgeInsets.all(18),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFF00794C), Color(0xFF004D30)],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(color: const Color(0xFFD4AF37).withOpacity(0.5)),
                            ),
                            child: Column(
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: Colors.black26,
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Text(
                                        member.status == 'Active'
                                            ? store.tr('ንቁ አባል (Active)', 'Active Member')
                                            : store.tr('በማረጋገጥ ላይ (Pending)', 'Pending Approval'),
                                        style: const TextStyle(
                                          color: Color(0xFFD4AF37),
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    const MelhikLogoWidget(size: 38),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                Container(
                                  width: 86,
                                  height: 86,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: const Color(0xFF0D1117),
                                    border: Border.all(color: const Color(0xFFD4AF37), width: 2.5),
                                  ),
                                  child: ClipOval(
                                    child: member.passportPhoto.isNotEmpty
                                        ? Image.asset(
                                            member.passportPhoto,
                                            fit: BoxFit.cover,
                                            errorBuilder: (_, __, ___) => const Icon(
                                              Icons.person,
                                              size: 48,
                                              color: Color(0xFFD4AF37),
                                            ),
                                          )
                                        : const Icon(
                                            Icons.person,
                                            size: 48,
                                            color: Color(0xFFD4AF37),
                                          ),
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  member.fullName,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 19,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${member.memberId}  •  ${member.gender}  •  ${member.age} ${store.tr("ዓመት", "Yrs")}',
                                  style: const TextStyle(
                                    color: Color(0xFFD4AF37),
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Member Full Details Card
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: const Color(0xFF161B22),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: Colors.white12),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    const Icon(Icons.badge, color: Color(0xFF00794C), size: 20),
                                    const SizedBox(width: 8),
                                    Text(
                                      store.tr('የአባሉ ሙሉ መረጃ', 'Member Full Details'),
                                      style: const TextStyle(
                                        color: Color(0xFFD4AF37),
                                        fontSize: 15,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                                const Divider(color: Colors.white12, height: 20),
                                _infoRow(Icons.person_outline, store.tr('ሙሉ ስም', 'Full Name'), member.fullName),
                                _infoRow(Icons.qr_code, store.tr('የአባልነት መለያ', 'Member ID'), member.memberId),
                                _infoRow(Icons.cake_outlined, store.tr('የትውልድ ዘመን', 'Date of Birth'), member.dob),
                                _infoRow(Icons.timelapse, store.tr('ዕድሜና ጾታ', 'Age & Gender'), '${member.age} / ${member.gender}'),
                                _infoRow(Icons.flag_outlined, store.tr('ዜግነት', 'Nationality'), member.nationality),
                                _infoRow(
                                  Icons.credit_card,
                                  store.tr('የፋይዳ መለያ (FAN)', 'Fayda ID (FAN)'),
                                  member.faydaId,
                                  verified: member.faydaVerified,
                                ),
                                _infoRow(Icons.phone_android, store.tr('ስልክ ቁጥር', 'Phone Number'), member.phone),
                                _infoRow(Icons.location_on_outlined, store.tr('አድራሻ', 'Address'), member.address),
                                _infoRow(Icons.work_outline, store.tr('የሥራ ሁኔታ / ዘርፍ', 'Job Sector'), member.jobSector),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Beneficiary Details Card
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: const Color(0xFF161B22),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: Colors.white12),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    const Icon(Icons.family_restroom, color: Color(0xFF00794C), size: 20),
                                    const SizedBox(width: 8),
                                    Text(
                                      store.tr('የሕጋዊ ወራሽ ሙሉ መረጃ', 'Beneficiary (Next of Kin) Details'),
                                      style: const TextStyle(
                                        color: Color(0xFFD4AF37),
                                        fontSize: 15,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                                const Divider(color: Colors.white12, height: 20),
                                _infoRow(Icons.person, store.tr('የወራሽ ሙሉ ስም', 'Beneficiary Name'), member.kinName),
                                _infoRow(Icons.favorite_border, store.tr('ዝምድና', 'Relationship'), member.kinRel),
                                _infoRow(Icons.cake, store.tr('የትውልድ ዘመን', 'Date of Birth'), member.kinDob),
                                _infoRow(Icons.wc, store.tr('ዕድሜና ጾታ', 'Age & Gender'), '${member.kinAge} / ${member.kinGender}'),
                                _infoRow(
                                  Icons.verified_user_outlined,
                                  store.tr('የወራሽ ፋይዳ (FAN)', 'Beneficiary Fayda ID'),
                                  member.kinFaydaId,
                                  verified: member.kinFaydaId.isNotEmpty,
                                ),
                                _infoRow(Icons.phone, store.tr('የወራሽ ስልክ ቁጥር', 'Beneficiary Phone'), member.kinPhone),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Settings & Security Controls Card
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: const Color(0xFF161B22),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: Colors.white12),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    const Icon(Icons.settings, color: Color(0xFFD4AF37), size: 20),
                                    const SizedBox(width: 8),
                                    Text(
                                      store.tr('ቅንብሮች እና ደህንነት', 'Settings & Security'),
                                      style: const TextStyle(
                                        color: Color(0xFFD4AF37),
                                        fontSize: 15,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                                const Divider(color: Colors.white12, height: 20),
                                SwitchListTile(
                                  contentPadding: EdgeInsets.zero,
                                  activeColor: const Color(0xFF00794C),
                                  secondary: const Icon(Icons.visibility_off, color: Colors.white70),
                                  title: Text(
                                    store.tr('ቀሪ ሒሳብ ደብቅ (****)', 'Hide Balances (Privacy)'),
                                    style: const TextStyle(color: Colors.white, fontSize: 14),
                                  ),
                                  value: store.hideBalance,
                                  onChanged: (_) => store.toggleHideBalance(),
                                ),
                                const Divider(color: Colors.white10),
                                ListTile(
                                  contentPadding: EdgeInsets.zero,
                                  leading: const Icon(Icons.language, color: Colors.white70),
                                  title: Text(
                                    store.tr('ቋንቋ ቀይር (አማርኛ / English)', 'Language (አማርኛ / English)'),
                                    style: const TextStyle(color: Colors.white, fontSize: 14),
                                  ),
                                  trailing: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF00794C),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      store.isAmharic ? 'አማርኛ' : 'English',
                                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
                                    ),
                                  ),
                                  onTap: () => store.toggleLanguage(),
                                ),
                                const Divider(color: Colors.white10),
                                ListTile(
                                  contentPadding: EdgeInsets.zero,
                                  leading: const Icon(Icons.pin, color: Colors.white70),
                                  title: Text(
                                    store.tr('የይለፍ ቃል (PIN) ቀይር', 'Change 4-Digit PIN'),
                                    style: const TextStyle(color: Colors.white, fontSize: 14),
                                  ),
                                  trailing: const Icon(Icons.chevron_right, color: Colors.white54),
                                  onTap: () => _showChangePinDialog(context, store, member),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 18),

                          // Log Out Button
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red.shade800,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                            ),
                            onPressed: () {
                              store.logout();
                              Navigator.pushAndRemoveUntil(
                                context,
                                MaterialPageRoute(builder: (_) => const LoginScreen()),
                                (route) => false,
                              );
                            },
                            icon: const Icon(Icons.logout),
                            label: Text(
                              store.tr('ከአካውንት ውጣ (Log Out)', 'Log Out'),
                              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                            ),
                          ),
                          const SizedBox(height: 24),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
