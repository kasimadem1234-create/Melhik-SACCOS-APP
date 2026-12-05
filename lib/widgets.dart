import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'store.dart';

class MelhikTheme {
  static const Color bgDark = Color(0xFF0D1117);
  static const Color cardDark = Color(0xFF161B22);
  static const Color cardBorder = Color(0xFF21262D);
  static const Color primaryGreen = Color(0xFF00794C);
  static const Color darkGreen = Color(0xFF004D30);
  static const Color accentGold = Color(0xFFD4AF37);
  static const Color textWhite = Colors.white;
  static const Color textGrey = Color(0xFF8B949E);

  static ThemeData get themeData {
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
        backgroundColor: bgDark,
        elevation: 0,
        centerTitle: false,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: cardDark,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: cardBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: cardBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: primaryGreen, width: 1.5),
        ),
        labelStyle: const TextStyle(color: textGrey),
        hintStyle: const TextStyle(color: textGrey),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryGreen,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
          textStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
        ),
      ),
    );
  }
}

class MelhikLogoWidget extends StatelessWidget {
  final double size;
  final bool showTitle;

  const MelhikLogoWidget({
    super.key,
    this.size = 42,
    this.showTitle = false,
  });

  @override
  Widget build(BuildContext context) {
    final store = AppStore.instance;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white,
            border: Border.all(color: MelhikTheme.accentGold, width: 1.8),
            boxShadow: [
              BoxShadow(
                color: MelhikTheme.primaryGreen.withOpacity(0.35),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: ClipOval(
            child: Image.asset(
              'Logo.png',
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => const Icon(
                Icons.account_balance,
                color: MelhikTheme.primaryGreen,
                size: 24,
              ),
            ),
          ),
        ),
        if (showTitle) ...[
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                store.tr('መልሕቅ | MELHIK', 'MELHIK | መልሕቅ'),
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  letterSpacing: 0.5,
                ),
              ),
              Text(
                store.tr('የገንዘብ ቁጠባና ብድር ኅ/ሥ/ማ', 'SACCOS Ltd.'),
                style: const TextStyle(
                  color: MelhikTheme.accentGold,
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class MemberPersistentHeader extends StatelessWidget {
  final VoidCallback? onLogout;

  const MemberPersistentHeader({super.key, this.onLogout});

  @override
  Widget build(BuildContext context) {
    final store = AppStore.instance;
    final member = store.currentUser;

    if (member == null) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        color: MelhikTheme.darkGreen,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const MelhikLogoWidget(size: 38, showTitle: true),
            _buildLangButton(store),
          ],
        ),
      );
    }

    final genderLabel = member.gender == 'ወንድ' || member.gender == 'Male'
        ? store.tr('ወንድ', 'Male')
        : store.tr('ሴት', 'Female');

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [MelhikTheme.darkGreen, MelhikTheme.primaryGreen],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border(
          bottom: BorderSide(
            color: MelhikTheme.accentGold.withOpacity(0.45),
            width: 1.2,
          ),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Row(
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: MelhikTheme.accentGold, width: 2),
                color: MelhikTheme.cardDark,
              ),
              child: ClipOval(
                child: _buildMemberAvatar(member),
              ),
            ),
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
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${member.memberId} | $genderLabel | ${member.age} ${store.tr('ዓመት', 'Yrs')}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: MelhikTheme.accentGold,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            const MelhikLogoWidget(size: 34, showTitle: false),
            const SizedBox(width: 6),
            _buildLangButton(store),
            if (onLogout != null) ...[
              const SizedBox(width: 4),
              IconButton(
                onPressed: onLogout,
                tooltip: store.tr('ውጣ', 'Logout'),
                icon: const Icon(Icons.logout, color: Colors.white, size: 20),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildMemberAvatar(MemberModel member) {
    if (member.passportPhoto.isNotEmpty && File(member.passportPhoto).existsSync()) {
      return Image.file(
        File(member.passportPhoto),
        fit: BoxFit.cover,
      );
    }
    return const Icon(
      Icons.person,
      color: MelhikTheme.accentGold,
      size: 28,
    );
  }

  Widget _buildLangButton(AppStore store) {
    return InkWell(
      onTap: () => store.toggleLanguage(),
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.25),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.white.withOpacity(0.35)),
        ),
        child: Text(
          store.isAmharic ? 'EN' : 'አማ',
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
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
  static const MethodChannel _securityChannel = MethodChannel('melhik.saccos/security');

  @override
  void initState() {
    super.initState();
    _enableScreenshotBlock();
  }

  Future<void> _enableScreenshotBlock() async {
    try {
      await _securityChannel.invokeMethod('enableSecureFlag');
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}
