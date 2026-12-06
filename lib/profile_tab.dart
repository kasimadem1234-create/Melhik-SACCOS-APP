import 'dart:io';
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
  final store = AppStore.instance;

  void _logout() {
    store.logout();
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginPortalScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final member = store.currentMember;
    if (member == null) {
      return const Scaffold(
        body: Center(child: Text('የአባል መረጃ አልተገኘም')),
      );
    }

    return Scaffold(
      appBar: const MemberAppBar(title: 'የግል መረጃ (Profile)'),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF102542), Color(0xFF1E3A8A)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: Colors.amber.withValues(alpha: 0.3)),
            ),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 42,
                  backgroundColor: Colors.amber.withValues(alpha: 0.2),
                  backgroundImage: (member.photoPath != null &&
                          member.photoPath!.isNotEmpty &&
                          File(member.photoPath!).existsSync())
                      ? FileImage(File(member.photoPath!))
                      : null,
                  child: (member.photoPath == null ||
                          member.photoPath!.isEmpty ||
                          !File(member.photoPath!).existsSync())
                      ? const Icon(Icons.person, size: 42, color: Colors.amber)
                      : null,
                ),
                const SizedBox(height: 12),
                Text(
                  member.fullName,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.amber.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'መለያ ቁጥር: ${member.memberId}',
                    style: const TextStyle(
                      color: Colors.amber,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _sectionCard(
            title: 'መሰረታዊ የአባል መረጃ',
            children: [
              _infoRow('ሙሉ ስም', member.fullName),
              _infoRow('ስልክ ቁጥር', member.phone),
              _infoRow('የፋይዳ መታወቂያ (FIN/FAN)',
                  member.faydaId.isEmpty ? 'አልተሞላም' : member.faydaId),
              _infoRow('የመለያ ቁጥር', member.memberId),
              _infoRow('የተመዘገበበት ቀን', member.joinedDate),
            ],
          ),
          const SizedBox(height: 14),
          _sectionCard(
            title: 'የወራሽ መረጃ (Heir Details)',
            children: [
              _infoRow('የወራሽ ሙሉ ስም',
                  member.heirName.isEmpty ? 'አልተሞላም' : member.heirName),
              _infoRow('ዝምድና',
                  member.heirRelation.isEmpty ? 'አልተሞላም' : member.heirRelation),
              _infoRow('የወራሽ ስልክ',
                  member.heirPhone.isEmpty ? 'አልተሞላም' : member.heirPhone),
              _infoRow('የወራሽ ፋይዳ ID',
                  member.heirFaydaId.isEmpty ? 'አልተሞላም' : member.heirFaydaId),
            ],
          ),
          const SizedBox(height: 14),
          _sectionCard(
            title: 'የሂሳብ ማጠቃለያ',
            children: [
              _infoRow('መደበኛ ቁጠባ', '${member.regularSavings.toStringAsFixed(2)} ብር'),
              _infoRow('ፈቃደኛ ቁጠባ', '${member.voluntarySavings.toStringAsFixed(2)} ብር'),
              _infoRow('የአክሲዮን ድርሻ', '${member.shares.toStringAsFixed(2)} ብር'),
              _infoRow('ጠቅላላ ተቀማጭ', '${member.totalBalance.toStringAsFixed(2)} ብር'),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton.icon(
              onPressed: _logout,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent.shade700,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              icon: const Icon(Icons.logout),
              label: const Text(
                'ከአፑ ውጣ (Logout)',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _sectionCard({
    required String title,
    required List<Widget> children,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF132238),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: Colors.amber,
            ),
          ),
          const Divider(color: Colors.white12, height: 20),
          ...children,
        ],
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(color: Colors.white60, fontSize: 13.5),
          ),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                fontSize: 13.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
