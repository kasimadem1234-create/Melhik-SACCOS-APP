import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'store.dart';

class MelhikTheme {
  static const Color bgDark = Color(0xFF0D1117);
  static const Color cardDark = Color(0xFF161B22);
  static const Color cardBorder = Color(0xFF30363D);
  static const Color emerald = Color(0xFF00794C);
  static const Color emeraldLight = Color(0xFF00A86B);
  static const Color gold = Color(0xFFD4AF37);
  static const Color textPrimary = Color(0xFFF0F6FC);
  static const Color textSecondary = Color(0xFF8B949E);
  static const Color textMuted = Color(0xFF8B949E);

  static ThemeData get darkTheme {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: bgDark,
      primaryColor: emerald,
      colorScheme: const ColorScheme.dark(
        primary: emerald,
        secondary: gold,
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
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: cardBorder, width: 1),
        ),
        elevation: 0,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: bgDark,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: cardBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: cardBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: emeraldLight, width: 1.5),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: emerald,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
        ),
      ),
    );
  }
}

class MelhikLogoWidget extends StatelessWidget {
  final double size;
  final bool showBorder;

  const MelhikLogoWidget({
    super.key,
    this.size = 44,
    this.showBorder = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white,
        border: showBorder
            ? Border.all(color: MelhikTheme.gold, width: 1.8)
            : null,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.35),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ClipOval(
        child: Image.asset(
          'assets/logo.png',
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => Center(
            child: Icon(
              Icons.anchor_rounded,
              color: MelhikTheme.emerald,
              size: size * 0.58,
            ),
          ),
        ),
      ),
    );
  }
}

class MemberAvatarWidget extends StatelessWidget {
  final MemberModel? member;
  final double radius;

  const MemberAvatarWidget({
    super.key,
    this.member,
    this.radius = 22,
  });

  @override
  Widget build(BuildContext context) {
    final photo = member?.passportPhoto ?? '';
    final hasFile = photo.isNotEmpty && File(photo).existsSync();

    return CircleAvatar(
      radius: radius,
      backgroundColor: MelhikTheme.emerald.withOpacity(0.25),
      backgroundImage: hasFile ? FileImage(File(photo)) : null,
      child: hasFile
          ? null
          : Icon(
              Icons.person,
              color: MelhikTheme.gold,
              size: radius * 1.15,
            ),
    );
  }
}

class MemberPersistentHeader extends StatelessWidget {
  final VoidCallback? onLogout;
  final MemberModel? member;

  const MemberPersistentHeader({
    super.key,
    this.onLogout,
    this.member,
  });

  @override
  Widget build(BuildContext context) {
    final store = AppStore.instance;
    final activeMember = member ?? store.currentMember;

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
      decoration: const BoxDecoration(
        color: MelhikTheme.cardDark,
        border: Border(
          bottom: BorderSide(color: MelhikTheme.cardBorder, width: 1),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Row(
          children: [
            MemberAvatarWidget(member: activeMember, radius: 22),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    activeMember?.fullName ??
                        (store.isAdmin
                            ? store.tr('釆犪嫷釄氠姇 (Admin)', 'System Admin')
                            : store.tr('釄樶垗釄曖墔 釆犪墸釄�', 'Melhik Member')),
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
                    activeMember != null
                        ? '${activeMember.memberId} 鈥� ${activeMember.gender} (${activeMember.age})'
                        : 'MLK/ADMIN/001',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: MelhikTheme.gold,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            const MelhikLogoWidget(size: 36),
            const SizedBox(width: 6),
            InkWell(
              onTap: () => store.toggleLanguage(),
              borderRadius: BorderRadius.circular(8),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                decoration: BoxDecoration(
                  color: MelhikTheme.bgDark,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: MelhikTheme.cardBorder),
                ),
                child: Text(
                  store.isAmharic ? 'EN' : '釆犪垱',
                  style: const TextStyle(
                    color: MelhikTheme.emeraldLight,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
            ),
            if (onLogout != null) ...[
              const SizedBox(width: 6),
              IconButton(
                onPressed: onLogout,
                tooltip: store.tr('釈嶀專', 'Logout'),
                icon: const Icon(
                  Icons.logout_rounded,
                  color: Colors.redAccent,
                  size: 20,
                ),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class SecureScreenWrapper extends StatefulWidget {
  final Widget child;
  const SecureScreenWrapper({super.key, required this.child});

  @override
  State<SecureScreenWrapper> createState() => _SecureScreenWrapperState();
}

class _SecureScreenWrapperState extends State<SecureScreenWrapper> {
  static const MethodChannel _securityChannel =
      MethodChannel('com.melhik.saccos/security');

  @override
  void initState() {
    super.initState();
    _enableFlagSecure();
  }

  Future<void> _enableFlagSecure() async {
    try {
      await _securityChannel.invokeMethod('enableSecureFlag');
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}
