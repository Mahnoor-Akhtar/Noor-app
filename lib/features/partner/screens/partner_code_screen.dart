import 'dart:async';
import 'dart:math' as math;

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../services/auth_service.dart';
import '../../auth/widgets/cosmic_glass_card.dart';
import '../painters/handshake_emblem_painter.dart';
import '../painters/partner_code_backdrop_painter.dart';

/// Noor Partner Code screen faithfully recreating `partner code.png`:
/// cosmic night sky, golden crescent moon, hanging lanterns, illuminated mosque
/// with water reflection, scalloped lattice borders, frosted glassmorphism card,
/// glowing handshake emblem, copyable invite code box, and Share Invite Link CTA.
class NoorPartnerCodeScreen extends StatefulWidget {
  const NoorPartnerCodeScreen({
    super.key,
    this.inviteCode = '482931',
    this.onShareTap,
    this.onCopyTap,
    this.onBackTap,
  });

  final String inviteCode;
  final VoidCallback? onShareTap;
  final ValueChanged<String>? onCopyTap;
  final VoidCallback? onBackTap;

  @override
  State<NoorPartnerCodeScreen> createState() => _NoorPartnerCodeScreenState();
}

class _NoorPartnerCodeScreenState extends State<NoorPartnerCodeScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ambientController;
  late final PartnerCodeBackdropPainter _backdropPainter;
  late final HandshakeEmblemPainter _handshakePainter;
  final TextEditingController _partnerCodeController = TextEditingController();
  final AuthService _authService = AuthService();

  late String _activeInviteCode;
  String? _pairedPartnerName;
  bool _isLinking = false;
  bool _copied = false;
  Timer? _copiedResetTimer;

  @override
  void initState() {
    super.initState();
    _activeInviteCode = widget.inviteCode;
    _ambientController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 16),
    );
    _backdropPainter = PartnerCodeBackdropPainter(
      ambientAnimation: _ambientController,
    );
    _handshakePainter = HandshakeEmblemPainter(
      breathAnimation: _ambientController,
    );
    _loadInviteAndPartnerState();
  }

  Future<void> _loadInviteAndPartnerState() async {
    if (Firebase.apps.isEmpty) return;
    final user = _authService.currentUser;
    if (user == null) return;

    try {
      final code = await _authService.getOrCreateMyInviteCode();
      final profile = await _authService.getUserProfile(user.uid);
      final partnerUid = profile?['partnerUid'] as String?;
      String? partnerName;
      if (partnerUid != null && partnerUid.isNotEmpty) {
        final partnerProfile = await _authService.getUserProfile(partnerUid);
        partnerName =
            (partnerProfile?['name'] as String?) ??
            (partnerProfile?['email'] as String?) ??
            'Partner';
      }

      if (!mounted) return;
      setState(() {
        if (code != null && code.isNotEmpty) {
          _activeInviteCode = code;
        }
        _pairedPartnerName = partnerName;
      });
    } catch (_) {
      // Keep fallback UI state if offline.
    }
  }

  Future<void> _handleLinkPartner() async {
    if (_isLinking) return;
    FocusScope.of(context).unfocus();
    final entered = _partnerCodeController.text.trim();
    if (entered.isEmpty) {
      _showSnackBar('Please enter your friend\'s invite code.', isError: true);
      return;
    }

    if (Firebase.apps.isEmpty || _authService.currentUser == null) {
      _showSnackBar('Please sign in first to pair accounts.', isError: true);
      return;
    }

    setState(() => _isLinking = true);
    try {
      final partnerName = await _authService.linkWithPartnerCode(entered);
      if (!mounted) return;
      _partnerCodeController.clear();
      setState(() => _pairedPartnerName = partnerName);
      _showSnackBar('Paired with $partnerName!');
    } catch (e) {
      if (!mounted) return;
      _showSnackBar(AuthService.getErrorMessage(e), isError: true);
    } finally {
      if (mounted) setState(() => _isLinking = false);
    }
  }

  void _showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message, style: const TextStyle(color: Colors.white)),
          duration: const Duration(seconds: 2),
          backgroundColor: isError
              ? const Color(0xFF7A1238)
              : const Color(0xFF3E1478),
        ),
      );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final disableAnimations =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (disableAnimations) {
      _ambientController.stop();
    } else if (!_ambientController.isAnimating) {
      _ambientController.repeat();
    }
  }

  @override
  void dispose() {
    _copiedResetTimer?.cancel();
    _partnerCodeController.dispose();
    _ambientController.dispose();
    super.dispose();
  }

  Future<void> _handleCopy() async {
    widget.onCopyTap?.call(_activeInviteCode);
    setState(() => _copied = true);
    _showSnackBar('Invite code $_activeInviteCode copied');
    _copiedResetTimer?.cancel();
    _copiedResetTimer = Timer(const Duration(seconds: 2), () {
      if (mounted) setState(() => _copied = false);
    });
    await Clipboard.setData(ClipboardData(text: _activeInviteCode));
  }

  Future<void> _handleShare() async {
    if (widget.onShareTap != null) {
      widget.onShareTap!();
      return;
    }
    final inviteText =
        'Join me on Noor! Use my partner invite code: $_activeInviteCode';
    await Clipboard.setData(ClipboardData(text: inviteText));
    if (!mounted) return;
    _showSnackBar('Invite link copied to clipboard');
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFF070016),
        body: Stack(
          fit: StackFit.expand,
          children: [
            RepaintBoundary(
              child: CustomPaint(
                painter: _backdropPainter,
                isComplex: true,
                willChange: true,
              ),
            ),
            LayoutBuilder(
              builder: (context, constraints) {
                final w = constraints.maxWidth;
                final h = constraints.maxHeight;
                final topGap = math.max(h * 0.252, 165.0);
                final horizontalMargin = math.max(w * 0.048, (w - 440) * 0.5);
                final emblemSize = math.min(w * 0.54, 224.0);
                final titleSize = (w * 0.078).clamp(24.0, 32.0);
                final codeFontSize = (w * 0.088).clamp(28.0, 36.0);

                return ScrollConfiguration(
                  behavior: ScrollConfiguration.of(context).copyWith(
                    scrollbars: false,
                  ),
                  child: SingleChildScrollView(
                    physics: const ClampingScrollPhysics(),
                    padding: EdgeInsets.only(
                      left: horizontalMargin,
                      right: horizontalMargin,
                      top: topGap,
                      bottom: math.max(h * 0.095, 36.0),
                    ),
                    child: CosmicGlassCard(
                      padding: EdgeInsets.symmetric(
                        horizontal: (w * 0.056).clamp(16.0, 26.0),
                        vertical: (h * 0.024).clamp(16.0, 26.0),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            width: emblemSize,
                            height: emblemSize * 0.62,
                            child: CustomPaint(painter: _handshakePainter),
                          ),
                          const SizedBox(height: 8),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              'Invite Your Partner',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontFamily: 'serif',
                                fontSize: titleSize,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                                letterSpacing: 0.2,
                                shadows: const [
                                  Shadow(
                                    color: Color(0x77D488FF),
                                    blurRadius: 12,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          const _GoldIconDivider(
                            icon: SizedBox(
                              width: 30,
                              height: 20,
                              child: CustomPaint(
                                painter: GoldMosqueDividerIconPainter(),
                              ),
                            ),
                          ),
                          SizedBox(height: (h * 0.022).clamp(14.0, 20.0)),
                          _InviteCodeBox(
                            code: _activeInviteCode,
                            codeFontSize: codeFontSize,
                            copied: _copied,
                            onCopyTap: _handleCopy,
                          ),
                          SizedBox(height: (h * 0.022).clamp(14.0, 20.0)),
                          _ShareInviteButton(onPressed: _handleShare),
                          SizedBox(height: (h * 0.020).clamp(12.0, 18.0)),
                          if (_pairedPartnerName != null)
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(14),
                                color: const Color(0x3300E676),
                                border: Border.all(
                                  color: const Color(0x8800E676),
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(
                                    Icons.verified_rounded,
                                    color: Color(0xFF00E676),
                                    size: 18,
                                  ),
                                  const SizedBox(width: 8),
                                  Flexible(
                                    child: Text(
                                      'Paired with $_pairedPartnerName',
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            )
                          else ...[
                            Row(
                              children: [
                                Expanded(
                                  child: TextField(
                                    controller: _partnerCodeController,
                                    textCapitalization:
                                        TextCapitalization.characters,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600,
                                      letterSpacing: 1.5,
                                    ),
                                    decoration: InputDecoration(
                                      hintText: "Enter Friend's Code",
                                      hintStyle: TextStyle(
                                        color: Colors.white.withValues(
                                          alpha: 0.5,
                                        ),
                                        fontSize: 13.5,
                                        letterSpacing: 0.2,
                                      ),
                                      filled: true,
                                      fillColor: const Color(0x401A0736),
                                      isDense: true,
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                        horizontal: 14,
                                        vertical: 12,
                                      ),
                                      enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(14),
                                        borderSide: const BorderSide(
                                          color: Color(0x66D6B2FF),
                                        ),
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(14),
                                        borderSide: const BorderSide(
                                          color: Color(0xFFFFD882),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                ElevatedButton(
                                  onPressed:
                                      _isLinking ? null : _handleLinkPartner,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF8E24F5),
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 12,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                  ),
                                  child: _isLinking
                                      ? const SizedBox(
                                          width: 16,
                                          height: 16,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: Colors.white,
                                          ),
                                        )
                                      : const Text(
                                          'Connect',
                                          style: TextStyle(
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                ),
                              ],
                            ),
                            SizedBox(height: (h * 0.018).clamp(10.0, 16.0)),
                            const _GoldIconDivider(
                              icon: SizedBox(
                                width: 22,
                                height: 24,
                                child: CustomPaint(
                                  painter: GoldHourglassPainter(),
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            const FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                'Wait for your partner to join',
                                maxLines: 1,
                                style: TextStyle(
                                  color: Color(0xF0F2EAFF),
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.w400,
                                  letterSpacing: 0.2,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
            // Subtle cosmic glass back button in top-left.
            Positioned(
              top: 0,
              left: 0,
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.only(left: 14, top: 10),
                  child: _GlassBackButton(
                    onTap: () {
                      if (widget.onBackTap != null) {
                        widget.onBackTap!();
                      } else {
                        Navigator.of(context).maybePop();
                      }
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GoldIconDivider extends StatelessWidget {
  const _GoldIconDivider({required this.icon});

  final Widget icon;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Container(
            height: 1.2,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0x00FFD882), Color(0xBBFFD882)],
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: icon,
        ),
        Expanded(
          child: Container(
            height: 1.2,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xBBFFD882), Color(0x00FFD882)],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _InviteCodeBox extends StatelessWidget {
  const _InviteCodeBox({
    required this.code,
    required this.codeFontSize,
    required this.copied,
    required this.onCopyTap,
  });

  final String code;
  final double codeFontSize;
  final bool copied;
  final VoidCallback onCopyTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 70,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFFFFFFFF),
            Color(0xFFF3E7FF),
          ],
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0xCCFFFFFF),
            blurRadius: 18,
            spreadRadius: 1,
          ),
          BoxShadow(
            color: Color(0x99BD5BFF),
            blurRadius: 28,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Text(
                    code,
                    style: TextStyle(
                      color: const Color(0xFF23064C),
                      fontSize: codeFontSize,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 3.0,
                    ),
                  ),
                ),
              ),
            ),
          ),
          Container(
            width: 1.2,
            height: 44,
            color: const Color(0x70562B94),
          ),
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onCopyTap,
              borderRadius: const BorderRadius.horizontal(
                right: Radius.circular(20),
              ),
              child: SizedBox(
                width: 78,
                height: 70,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      copied ? Icons.check_rounded : Icons.copy_rounded,
                      color: const Color(0xFF3E1878),
                      size: 22,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      copied ? 'Copied' : 'Copy',
                      style: const TextStyle(
                        color: Color(0xFF3E1878),
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ShareInviteButton extends StatelessWidget {
  const _ShareInviteButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 56,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFFBC4CFF),
            Color(0xFF931BFF),
            Color(0xFF6A09D6),
          ],
          stops: [0.0, 0.48, 1.0],
        ),
        border: Border.all(
          color: const Color(0xE0F8DEFF),
          width: 1.45,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0xC89E28FF),
            blurRadius: 22,
            spreadRadius: 1,
          ),
          BoxShadow(
            color: Color(0x66E482FF),
            blurRadius: 10,
            offset: Offset(0, -1),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(30),
          splashColor: const Color(0x33FFFFFF),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(
                    width: 24,
                    height: 24,
                    child: CustomPaint(painter: _ChatPhoneIconPainter()),
                  ),
                  const SizedBox(width: 14),
                  Container(
                    width: 1.1,
                    height: 24,
                    color: const Color(0xAAFFFFFF),
                  ),
                  const SizedBox(width: 14),
                  const Text(
                    'Share Invite Link',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 17.5,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.2,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ChatPhoneIconPainter extends CustomPainter {
  const _ChatPhoneIconPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width * 0.5;
    final cy = size.height * 0.5;
    final r = size.width * 0.44;

    final bubble = Path()
      ..addArc(
        Rect.fromCircle(center: Offset(cx, cy), radius: r),
        2.5,
        5.55,
      )
      ..lineTo(cx - r * 0.92, cy + r * 0.92)
      ..close();

    canvas.drawPath(
      bubble,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0
        ..strokeJoin = StrokeJoin.round
        ..color = Colors.white,
    );

    // Subtle phone handset curve inside the speech bubble.
    final phone = Path()
      ..moveTo(cx - r * 0.36, cy - r * 0.28)
      ..quadraticBezierTo(
        cx - r * 0.20,
        cy + r * 0.22,
        cx + r * 0.30,
        cy + r * 0.34,
      );
    canvas.drawPath(
      phone,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round
        ..color = Colors.white,
    );
  }

  @override
  bool shouldRepaint(covariant _ChatPhoneIconPainter oldDelegate) => false;
}

class _GlassBackButton extends StatelessWidget {
  const _GlassBackButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0x8043147A),
            Color(0x70240848),
          ],
        ),
        border: Border.all(
          color: const Color(0x88E6C8FF),
          width: 1.15,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x778C28F2),
            blurRadius: 16,
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          splashColor: const Color(0x33FFFFFF),
          child: const Center(
            child: Icon(
              Icons.arrow_back_ios_new_rounded,
              color: Colors.white,
              size: 18,
            ),
          ),
        ),
      ),
    );
  }
}
