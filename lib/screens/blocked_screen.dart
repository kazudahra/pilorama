import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../services/auth_service.dart';
import '../models/device_status.dart';
import '../theme/app_theme.dart';
import '../localization/app_text.dart';

/// Sinov muddati tugagan yoki administrator tomonidan bloklangan
/// qurilmalar uchun ko'rsatiladigan ekran.
class BlockedScreen extends StatefulWidget {
  final bool trialExpired;
  final void Function(DeviceStatus status) onUnblocked;
  const BlockedScreen({
    super.key,
    required this.trialExpired,
    required this.onUnblocked,
  });

  @override
  State<BlockedScreen> createState() => _BlockedScreenState();
}

class _BlockedScreenState extends State<BlockedScreen> {
  bool _checking = false;

  Future<void> _recheck() async {
    setState(() => _checking = true);
    final status = await AuthService.checkStatus();
    if (!mounted) return;
    setState(() => _checking = false);
    if (status != null && !status.blocked && !status.isTrialExpired) {
      widget.onUnblocked(status);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Holatga qarab dinamik aksent ranglari
    final accentColor = widget.trialExpired
        ? const Color(0xFFF97316) // Apelsin rang (Sinov muddati)
        : const Color(0xFFEF4444); // Qizil rang (Bloklangan)

    final iconBgColor = widget.trialExpired
        ? (isDark
            ? const Color(0xFFF97316).withOpacity(0.15)
            : const Color(0xFFFFEDD5))
        : (isDark
            ? const Color(0xFFEF4444).withOpacity(0.15)
            : const Color(0xFFFEF2F2));

    return Scaffold(
      backgroundColor:
          isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Container(
              constraints: const BoxConstraints(maxWidth: 420),
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1E293B) : Colors.white,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: isDark
                      ? const Color(0xFF334155)
                      : const Color(0xFFE2E8F0),
                  width: 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(isDark ? 0.3 : 0.04),
                    blurRadius: 24,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Modern Icon Badge
                  Container(
                    width: 72,
                    height: 72,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: iconBgColor,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      widget.trialExpired
                          ? Icons.timer_off_rounded
                          : Icons.lock_rounded,
                      color: accentColor,
                      size: 34,
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Small Status Tag
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                    decoration: BoxDecoration(
                      color: accentColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(100),
                    ),
                    child: Text(
                      widget.trialExpired
                          ? "Sinov Muddati Tugadi"
                          : "Kirish Cheklangan",
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: accentColor,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Title Text
                  Text(
                    AppText.t(
                      context,
                      widget.trialExpired
                          ? 'trialExpiredTitle'
                          : 'accountBlockedTitle',
                    ),
                    textAlign: TextAlign.center,
                    style: GoogleFonts.plusJakartaSans(
                      color: isDark ? Colors.white : const Color(0xFF0F172A),
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 10),

                  // Description Text
                  Text(
                    AppText.t(
                      context,
                      widget.trialExpired
                          ? 'trialExpiredBody'
                          : 'accountBlockedBody',
                    ),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: isDark
                          ? const Color(0xFF94A3B8)
                          : const Color(0xFF64748B),
                      fontSize: 14,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 28),

                  // Recheck Button
                  ElevatedButton.icon(
                    onPressed: _checking ? null : _recheck,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2563EB),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      minimumSize: const Size(double.infinity, 50),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    icon: _checking
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.refresh_rounded, size: 20),
                    label: Text(
                      AppText.t(context, 'recheckButton'),
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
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
