import 'dart:io';

import 'package:flutter/material.dart';

import '../config/backend_config.dart';
import '../main.dart';
import '../services/api_service.dart';
import '../services/avatar_service.dart';
import '../services/hrms_backend.dart';
import '../services/language_service.dart';
import '../services/tutorial_controller.dart';

/// Screen displayed if the 4th tab is embedded.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const BrandSideMenuDrawer(isEmbedded: true);
  }
}

/// The Slide-In Side Navigation Panel (EndDrawer):
/// - Slides in from right to left
/// - Uses the authentic BrandHR Logo Theme (Teal #0F9D8A, Lime Green #84B83C, Clean Light Surface)
/// - Fully reactive to language changes via LanguageService.instance
class BrandSideMenuDrawer extends StatelessWidget {
  final bool isEmbedded;
  const BrandSideMenuDrawer({super.key, this.isEmbedded = false});

  // Corporate Brand Theme Colors (from BrandHR logo)
  static const Color brandPrimary = Color(0xFF0F9D8A); // Deep Teal
  static const Color brandAccent = Color(0xFF84B83C); // Fresh Lime Green

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([
        LanguageService.instance,
        AvatarService.instance,
      ]),
      builder: (context, _) {
        final emp = ApiService.currentEmployee;
        final initial = (emp != null && emp.fullName.isNotEmpty)
            ? emp.fullName[0].toUpperCase()
            : 'E';
        final fullName = (emp != null && emp.fullName.isNotEmpty)
            ? emp.fullName
            : tr('Employee');
        final roleName = tr(emp?.role ?? 'EMPLOYEE');
        final isActive = emp?.isActive ?? true;

        final content = Container(
          color: const Color(0xFFF8FAFC),
          child: Column(
            children: [
              // Curved Dark-Teal Top Profile Header Section (matching reference)
              _buildCurvedTopHeader(
                context,
                employeeId: emp?.id,
                initial: initial,
                fullName: fullName,
                roleName: roleName,
                isActive: isActive,
                isEmbedded: isEmbedded,
              ),

              // Adaptable Menu List below header (Existing sections preserved)
              Expanded(
                child: SafeArea(
                  top: false,
                  child: ListView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 14,
                    ),
                    children: [
                      // 1. Primary Item: Profile Card (Light Logo Theme)
                      _buildProfileCard(
                        context,
                        isEmbedded: isEmbedded,
                      ),
                      const SizedBox(height: 10),

                      // 2. Interactive Automatic App Tutorial
                      _buildTutorialCard(
                        context,
                        isEmbedded: isEmbedded,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );

        if (isEmbedded) {
          return Scaffold(
            backgroundColor: const Color(0xFFF8FAFC),
            body: Align(
              alignment: Alignment.centerRight,
              child: SizedBox(
                width: MediaQuery.of(context).size.width * 0.50,
                child: content,
              ),
            ),
          );
        }

        return Drawer(
          width: MediaQuery.of(context).size.width * 0.50,
          backgroundColor: const Color(0xFFF8FAFC),
          elevation: 16,
          child: content,
        );
      },
    );
  }

  Widget _buildCurvedTopHeader(
    BuildContext context, {
    required String? employeeId,
    required String initial,
    required String fullName,
    required String roleName,
    required bool isActive,
    required bool isEmbedded,
  }) {
    final topPadding = MediaQuery.of(context).padding.top;
    final hasCustom = !TutorialController.instance.isActive &&
        AvatarService.instance.hasCustomAvatar;

    return ClipPath(
      clipper: _CurvedHeaderClipper(),
      child: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF0A6653),
              Color(0xFF0F7664),
            ],
          ),
        ),
        child: Stack(
          children: [
            // Subtle decorative background circles (matching reference)
            Positioned(
              top: topPadding - 12,
              right: -28,
              child: Container(
                width: 110,
                height: 110,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.06),
                ),
              ),
            ),
            Positioned(
              bottom: -24,
              left: -30,
              child: Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.05),
                ),
              ),
            ),

            Padding(
              padding: EdgeInsets.fromLTRB(12, topPadding + 2, 6, 18),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Top Bar: BrandHRMS title + Close button (✕)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Flexible(
                        child: Text(
                          'BrandHRMS',
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.2,
                          ),
                        ),
                      ),
                      if (!isEmbedded)
                        IconButton(
                          icon: const Icon(
                            Icons.close_rounded,
                            color: Colors.white,
                            size: 20,
                          ),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(
                            minWidth: 28,
                            minHeight: 28,
                          ),
                          tooltip: tr('cancel'),
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),

                  // Interactive Circular Profile Avatar with Camera Badge
                  Stack(
                    children: [
                      InkWell(
                        onTap: () => ProfileDetailsScreen._showAvatarOptionsModal(
                          context,
                          employeeId,
                        ),
                        borderRadius: BorderRadius.circular(32),
                        child: Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            color: brandPrimary,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                            image: hasCustom
                                ? DecorationImage(
                                    image: FileImage(
                                      File(AvatarService.instance.avatarPath!),
                                    ),
                                    fit: BoxFit.cover,
                                  )
                                : null,
                            boxShadow: const [
                              BoxShadow(
                                color: Colors.black26,
                                blurRadius: 6,
                                offset: Offset(0, 2),
                              ),
                            ],
                          ),
                          child: hasCustom
                              ? null
                              : Center(
                                  child: Text(
                                    initial,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 22,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                        ),
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: () =>
                                ProfileDetailsScreen._showAvatarOptionsModal(
                              context,
                              employeeId,
                            ),
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              width: 22,
                              height: 22,
                              decoration: BoxDecoration(
                                color: brandPrimary,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.white,
                                  width: 1.5,
                                ),
                                boxShadow: const [
                                  BoxShadow(
                                    color: Colors.black26,
                                    blurRadius: 3,
                                    offset: Offset(0, 1),
                                  ),
                                ],
                              ),
                              child: const Icon(
                                Icons.camera_alt_rounded,
                                color: Colors.white,
                                size: 11,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),

                  // Employee Full Name
                  Text(
                    fullName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14.5,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),

                  // Status Pill (Active/Inactive) + Role Badge
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.35),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 6,
                                height: 6,
                                decoration: BoxDecoration(
                                  color: isActive
                                      ? const Color(0xFF84CC16)
                                      : const Color(0xFFF87171),
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 5),
                              Text(
                                isActive ? tr('active') : tr('inactive'),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 7),
                        Text(
                          roleName,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.92),
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileCard(
    BuildContext context, {
    required bool isEmbedded,
  }) {
    return _buildDrawerNavCard(
      cardKey: (!isEmbedded && TutorialController.instance.isActive)
          ? TutorialController.instance.moreDrawerProfileKey
          : null,
      label: tr('profile'),
      icon: Icons.arrow_forward_rounded,
      onTap: () {
        if (!isEmbedded) {
          Navigator.of(context).pop(); // close endDrawer
        }
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => const ProfileDetailsScreen(),
          ),
        );
      },
    );
  }

  Widget _buildTutorialCard(
    BuildContext context, {
    required bool isEmbedded,
  }) {
    return _buildDrawerNavCard(
      label: tr('app_tutorial'),
      leadingIcon: Icons.play_circle_outline_rounded,
      icon: Icons.arrow_forward_rounded,
      onTap: () {
        if (!isEmbedded) {
          Navigator.of(context).pop(); // close endDrawer
        }
        TutorialController.instance.startTutorial();
      },
    );
  }

  Widget _buildDrawerNavCard({
    Key? cardKey,
    required String label,
    IconData? leadingIcon,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      key: cardKey,
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 14,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: brandPrimary.withValues(alpha: 0.16),
            width: 1.0,
          ),
          boxShadow: [
            BoxShadow(
              color: brandPrimary.withValues(alpha: 0.05),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Center(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (leadingIcon != null) ...[
                Icon(
                  leadingIcon,
                  color: brandPrimary,
                  size: 17,
                ),
                const SizedBox(width: 6),
              ],
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFF0F172A),
                    fontSize: 13.5,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 5),
              Icon(
                icon,
                color: brandPrimary,
                size: 16,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Separate Page displaying complete employee profile details with a back button.
class ProfileDetailsScreen extends StatelessWidget {
  const ProfileDetailsScreen({super.key});

  static const Color primaryColor = Color(0xFF0F9D8A);
  static const Color accentColor = Color(0xFF84B83C);

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([
        LanguageService.instance,
        AvatarService.instance,
      ]),
      builder: (context, _) {
        final emp = ApiService.currentEmployee;
        final office = ApiService.assignedOffice;

        final initial = (emp != null && emp.fullName.isNotEmpty)
            ? emp.fullName[0].toUpperCase()
            : 'E';
        final name = (emp != null && emp.fullName.isNotEmpty)
            ? emp.fullName
            : tr('Employee');
        final isBrandHrms = !TutorialController.instance.isActive &&
            BackendConfig.instance.isBrandHrms;
        final hrmsSummary = HrmsBackend.instance.latestSummary;
        final code = emp?.employeeCode ?? (isBrandHrms ? '-' : 'EMP1001');
        final email = (emp?.email != null && emp!.email!.isNotEmpty)
            ? emp.email!
            : (isBrandHrms ? '-' : '${code.toLowerCase()}@brandcrock.com');
        final officeName = isBrandHrms
            ? (HrmsBackend.instance.activeCompanyName.isNotEmpty
                ? HrmsBackend.instance.activeCompanyName
                : 'BrandHRMS')
            : ((office?.name != null &&
                    office!.name.isNotEmpty &&
                    office.name != 'Assigned Office')
                ? office.name
                : tr('assigned_office'));
        final roleName = tr(emp?.role ?? 'EMPLOYEE');

        return Scaffold(
          backgroundColor: const Color(0xFFF5F7F9),
          appBar: AppBar(
            backgroundColor: primaryColor,
            foregroundColor: Colors.white,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () => Navigator.of(context).pop(),
            ),
            title: Text(
              tr('my_profile'),
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                const SizedBox(height: 10),

                // Avatar & Role Card
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      // Interactive Avatar with Camera Badge
                      Stack(
                        children: [
                          InkWell(
                            onTap: () => _showAvatarOptionsModal(context, emp?.id),
                            borderRadius: BorderRadius.circular(45),
                            child: Container(
                              width: 90,
                              height: 90,
                              decoration: BoxDecoration(
                                color: primaryColor,
                                shape: BoxShape.circle,
                                image: (!TutorialController.instance.isActive &&
                                        AvatarService.instance.hasCustomAvatar)
                                    ? DecorationImage(
                                        image: FileImage(
                                          File(AvatarService.instance.avatarPath!),
                                        ),
                                        fit: BoxFit.cover,
                                      )
                                    : null,
                                boxShadow: const [
                                  BoxShadow(
                                    color: Color(0x330F9D8A),
                                    blurRadius: 10,
                                    offset: Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: (!TutorialController.instance.isActive &&
                                      AvatarService.instance.hasCustomAvatar)
                                  ? null
                                  : Center(
                                      child: Text(
                                        initial,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 36,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                            ),
                          ),
                          // Edit Floating Camera Badge Button
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: Material(
                              color: Colors.transparent,
                              child: InkWell(
                                onTap: () => _showAvatarOptionsModal(context, emp?.id),
                                borderRadius: BorderRadius.circular(16),
                                child: Container(
                                  width: 32,
                                  height: 32,
                                  decoration: BoxDecoration(
                                    color: primaryColor,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: Colors.white,
                                      width: 2.5,
                                    ),
                                    boxShadow: const [
                                      BoxShadow(
                                        color: Colors.black26,
                                        blurRadius: 5,
                                        offset: Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: const Icon(
                                    Icons.camera_alt_rounded,
                                    color: Colors.white,
                                    size: 16,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Text(
                        name,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      // Status & Role Badge
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 3.5,
                            ),
                            decoration: BoxDecoration(
                              color: accentColor.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: accentColor.withValues(alpha: 0.35),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 6,
                                  height: 6,
                                  decoration: const BoxDecoration(
                                    color: accentColor,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  emp?.isActive == true
                                      ? tr('active')
                                      : tr('inactive'),
                                  style: const TextStyle(
                                    color: Color(0xFF4D7C0F),
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            roleName,
                            style: TextStyle(
                              color: Colors.grey.shade600,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Employee Information
                _sectionCard(
                  title: tr('employee_information'),
                  children: [
                    _profileItem(Icons.badge_outlined, tr('employee_id'), code),
                    _profileItem(
                      Icons.email_outlined,
                      tr('email'),
                      email,
                    ),
                    _profileItem(
                      Icons.phone_outlined,
                      tr('status'),
                      emp?.isActive == true ? tr('active') : tr('inactive'),
                    ),
                    _profileItem(
                      Icons.business_outlined,
                      tr('role'),
                      roleName,
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // Work Information (Time Zone removed)
                _sectionCard(
                  title: tr('work_information'),
                  children: isBrandHrms
                      ? [
                          _profileItem(
                            Icons.location_city_outlined,
                            tr('hrms_company'),
                            officeName,
                          ),
                          _profileItem(
                            Icons.apartment_outlined,
                            tr('hrms_department'),
                            (hrmsSummary?.department.isNotEmpty == true)
                                ? hrmsSummary!.department
                                : '-',
                          ),
                          _profileItem(
                            Icons.work_outline,
                            tr('hrms_designation'),
                            (hrmsSummary?.designation.isNotEmpty == true)
                                ? hrmsSummary!.designation
                                : '-',
                          ),
                        ]
                      : [
                          _profileItem(
                            Icons.location_city_outlined,
                            tr('assigned_office'),
                            officeName,
                          ),
                          _profileItem(
                            Icons.location_on_outlined,
                            tr('work_address'),
                            '131, Lakeview Street, Vinayakarpuram East, Tambaram, Chennai, India',
                          ),
                          _profileItem(
                            Icons.work_outline,
                            tr('geofence_radius'),
                            '${LanguageService.formatDecimal(office?.radiusMeters ?? 10, fractionDigits: 0)} ${tr('meters')}',
                          ),
                        ],
                ),

                const SizedBox(height: 16),

                // App Preferences / Language Selection
                Container(
                  key: TutorialController.instance.isActive
                      ? TutorialController.instance.profileLanguageKey
                      : null,
                  child: _sectionCard(
                    title: tr('language_preferences'),
                    children: [
                      _languageSelectionTile(context),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Logout Button
                SizedBox(
                  key: TutorialController.instance.isActive
                      ? TutorialController.instance.profileLogoutKey
                      : null,
                  width: double.infinity,
                  height: 52,
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      await ApiService.logout();
                      if (context.mounted) {
                        Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const LoginScreen(),
                          ),
                          (route) => false,
                        );
                      }
                    },
                    icon: const Icon(Icons.logout),
                    label: Text(
                      tr('logout'),
                      style: const TextStyle(fontSize: 16),
                    ),
                  ),
                ),

                const SizedBox(height: 30),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _languageSelectionTile(BuildContext context) {
    final currentLang = LanguageService.instance.currentLanguage;

    return InkWell(
      onTap: () => _showLanguageSelector(context),
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: primaryColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.translate_rounded,
                color: primaryColor,
                size: 22,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tr('language'),
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text(
                        currentLang.flag,
                        style: const TextStyle(fontSize: 16),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          '${currentLang.name} (${currentLang.nativeName})',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF1E293B),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios_rounded,
              size: 16,
              color: Color(0xFF94A3B8),
            ),
          ],
        ),
      ),
    );
  }

  void _showLanguageSelector(BuildContext context) {
    LanguageService.showLanguagePickerModal(context);
  }

  Widget _sectionCard({
    required String title,
    required List<Widget> children,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }

  Widget _profileItem(IconData icon, String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: primaryColor, size: 24),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static void _showAvatarOptionsModal(BuildContext context, String? employeeId) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        final hasCustom = !TutorialController.instance.isActive &&
        AvatarService.instance.hasCustomAvatar;

        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  tr('profile_photo'),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0F172A),
                  ),
                ),
                const SizedBox(height: 14),

                // Option 1: Choose from Gallery / Files
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: primaryColor.withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.photo_library_rounded,
                      color: primaryColor,
                      size: 22,
                    ),
                  ),
                  title: Text(
                    tr('choose_from_gallery'),
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  onTap: () async {
                    Navigator.of(ctx).pop();
                    final success = await AvatarService.instance.pickAndSaveAvatar(employeeId);
                    if (success && context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(tr('photo_updated')),
                          backgroundColor: primaryColor,
                          duration: const Duration(seconds: 2),
                        ),
                      );
                    }
                  },
                ),

                // Option 2: Remove Photo (only shown if custom photo is set)
                if (hasCustom)
                  ListTile(
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.red.withValues(alpha: 0.12),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.delete_outline_rounded,
                        color: Colors.red,
                        size: 22,
                      ),
                    ),
                    title: Text(
                      tr('remove_photo'),
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: Colors.red,
                      ),
                    ),
                    onTap: () async {
                      Navigator.of(ctx).pop();
                      await AvatarService.instance.removeAvatar(employeeId);
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(tr('photo_removed')),
                            backgroundColor: const Color(0xFF475569),
                            duration: const Duration(seconds: 2),
                          ),
                        );
                      }
                    },
                  ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _CurvedHeaderClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    path.lineTo(0, size.height - 12);
    path.quadraticBezierTo(
      size.width / 2,
      size.height + 4,
      size.width,
      size.height - 12,
    );
    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}
