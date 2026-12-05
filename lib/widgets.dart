import 'dart:io';
import 'package:flutter/material.dart';
import 'store.dart';

class MelhikTheme {
  static const Color bgDark = Color(0xFF0D1117);
  static const Color cardDark = Color(0xFF161B22);
  static const Color borderDark = Color(0xFF30363D);
  static const Color primaryGreen = Color(0xFF00794C);
  static const Color emerald = Color(0xFF00794C);
  static const Color emeraldLight = Color(0xFF00A86B);
  static const Color accentGold = Color(0xFFD4AF37);
  static const Color gold = Color(0xFFD4AF37);
  static const Color textPrimary = Color(0xFFF0F6FC);
  static const Color textSecondary = Color(0xFF8B949E);

  static ThemeData get darkTheme {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: bgDark,
      primaryColor: primaryGreen,
      colorScheme: const ColorScheme.dark(
        primary: primaryGreen,
        secondary: accentGold,
        surface: cardDark,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: cardDark,
        foregroundColor: textPrimary,
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardTheme(
        color: cardDark,
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: borderDark, width: 1),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryGreen,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFF0D1117),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: borderDark),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: borderDark),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: accentGold, width: 1.5),
        ),
      ),
    );
  }
}

class MelhikLogoWidget extends StatelessWidget {
  final double size;
  const MelhikLogoWidget({super.key, this.size = 42});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white,
        border: Border.all(color: MelhikTheme.accentGold, width: 1.8),
        boxShadow: [
          BoxShadow(
            color: MelhikTheme.accentGold.withOpacity(0.25),
            blurRadius: 8,
          ),
        ],
      ),
      child: ClipOval(
        child: Image.asset(
          'assets/logo.png',
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => Image.asset(
            'Logo.png',
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Icon(
              Icons.anchor,
              color: MelhikTheme.primaryGreen,
              size: size * 0.6,
            ),
          ),
        ),
      ),
    );
  }
}

class MemberAvatarWidget extends StatelessWidget {
  final MemberModel member;
  final double radius;
  const MemberAvatarWidget({super.key, required this.member, this.radius = 22});

  @override
  Widget build(BuildContext context) {
    final hasFile = member.passportPhoto.isNotEmpty &&
        !member.passportPhoto.startsWith('uploaded') &&
        File(member.passportPhoto).existsSync();

    return CircleAvatar(
      radius: radius,
      backgroundColor: MelhikTheme.primaryGreen,
      backgroundImage: hasFile ? FileImage(File(member.passportPhoto)) : null,
      child: !hasFile
          ? Text(
              member.fullName.isNotEmpty ? member.fullName[0] : 'M',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: radius * 0.85,
              ),
            )
          : null,
    );
  }
}

class MemberPersistentHeader extends StatelessWidget {
  final VoidCallback? onLogout;
  const MemberPersistentHeader({super.key, this.onLogout});

  @override
  Widget build(BuildContext context) {
    final store = AppStore.instance;
    final member = store.currentMember;
    if (member == null) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
      decoration: const BoxDecoration(
        color: MelhikTheme.cardDark,
        border: Border(
          bottom: BorderSide(color: MelhikTheme.borderDark, width: 1),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Row(
          children: [
            MemberAvatarWidget(member: member, radius: 22),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    member.fullName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: MelhikTheme.textPrimary,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${member.memberId}  鈥�  ${member.gender} 鈥� ${member.age} ${store.tr("釈撫垬釅�", "yrs")}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: MelhikTheme.accentGold,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const MelhikLogoWidget(size: 34),
            const SizedBox(width: 6),
            InkWell(
              onTap: () => store.toggleLanguage(),
              borderRadius: BorderRadius.circular(8),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                decoration: BoxDecoration(
                  color: MelhikTheme.primaryGreen.withOpacity(0.25),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: MelhikTheme.primaryGreen),
                ),
                child: Text(
                  store.isAmharic ? 'EN' : '釆犪垱',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                  ),
                ),
              ),
            ),
            if (onLogout != null) ...[
              const SizedBox(width: 6),
              IconButton(
                icon: const Icon(Icons.logout, color: Colors.redAccent, size: 20),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                onPressed: onLogout,
                tooltip: store.tr('釈嶀專', 'Logout'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class SecureScreenWrapper extends StatelessWidget {
  final Widget child;
  const SecureScreenWrapper({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return child;
  }
}
