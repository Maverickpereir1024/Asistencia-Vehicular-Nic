// ============================================================
// lib/widgets/side_menu.dart
// ============================================================
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../config/app_config.dart';

class SideMenu extends StatelessWidget {
  final VoidCallback onMenuTap;
  final VoidCallback onFeaturesTap;
  final VoidCallback onContactTap;
  final VoidCallback onReviewTap;
  final int currentIndex;

  const SideMenu({
    super.key,
    required this.onMenuTap,
    required this.onFeaturesTap,
    required this.onContactTap,
    required this.onReviewTap,
    required this.currentIndex,
  });

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: Colors.transparent,
      child: ClipRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
          child: Container(
            color: Colors.white.withAlpha(232),
            child: Column(
              children: [
                // ── Header del menú ──────────────────────────────────
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(24, 60, 24, 28),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        const Color(AppConfig.primaryColorHex).withAlpha(24),
                        const Color(AppConfig.cyanColorHex).withAlpha(20),
                      ],
                    ),
                    border: const Border(
                      bottom: BorderSide(color: Color(0xFFE2E8F0)),
                    ),
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(24),
                      bottomRight: Radius.circular(24),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 80,
                        height: 60,
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Colors.white.withAlpha(220),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Image.asset(
                          'assets/images/Isotipo_clean.png',
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) =>
                              const Icon(
                                Icons.directions_car,
                                size: 40,
                                color: Color(AppConfig.primaryColorHex),
                              ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        AppConfig.companyName,
                        style: GoogleFonts.poppins(
                          color: const Color(0xFF0F172A),
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        AppConfig.slogan,
                        style: GoogleFonts.poppins(
                          color: const Color(0xFF475569),
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // ── Ítems del menú ───────────────────────────────────
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    children: [
                      _MenuItem(
                        icon: Icons.home_rounded,
                        label: 'Inicio',
                        index: 0,
                        currentIndex: currentIndex,
                        onTap: onMenuTap,
                      ),
                      _MenuItem(
                        icon: Icons.star_rounded,
                        label: 'Características',
                        index: 1,
                        currentIndex: currentIndex,
                        onTap: onFeaturesTap,
                      ),
                      _MenuItem(
                        icon: Icons.phone_rounded,
                        label: 'Contactar',
                        index: 2,
                        currentIndex: currentIndex,
                        onTap: onContactTap,
                      ),
                      const Divider(color: Color(0xFFE2E8F0), height: 32),
                      // Review → abre Google
                      _MenuItem(
                        icon: Icons.rate_review_rounded,
                        label: 'Dejar Reseña',
                        index: 3,
                        currentIndex: currentIndex,
                        onTap: onReviewTap,
                        isExternal: true,
                      ),
                    ],
                  ),
                ),

                // ── Footer ──────────────────────────────────────────
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Text(
                    '© ${DateTime.now().year} ${AppConfig.companyName}',
                    style: GoogleFonts.poppins(
                      color: const Color(0xFF64748B),
                      fontSize: 11,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MenuItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final int index;
  final int currentIndex;
  final VoidCallback onTap;
  final bool isExternal;

  const _MenuItem({
    required this.icon,
    required this.label,
    required this.index,
    required this.currentIndex,
    required this.onTap,
    this.isExternal = false,
  });

  @override
  Widget build(BuildContext context) {
    final bool isActive = currentIndex == index;
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      decoration: BoxDecoration(
        color: isActive
            ? const Color(AppConfig.primaryColorHex).withAlpha(22)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        border: isActive
            ? Border.all(
                color: const Color(AppConfig.primaryColorHex).withAlpha(65),
              )
            : null,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: ListTile(
          leading: Icon(
            icon,
            color: isActive
                ? const Color(AppConfig.primaryColorHex)
                : const Color(0xFF475569),
            size: 22,
          ),
          title: Text(
            label,
            style: GoogleFonts.poppins(
              color: isActive
                  ? const Color(0xFF0F172A)
                  : const Color(0xFF334155),
              fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
              fontSize: 14,
            ),
          ),
          trailing: isExternal
              ? const Icon(
                  Icons.open_in_new,
                  color: Color(0xFF64748B),
                  size: 16,
                )
              : null,
          onTap: onTap,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }
}
