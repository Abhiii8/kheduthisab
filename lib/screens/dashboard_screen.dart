import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/season_record.dart';
import '../services/api_service.dart';
import '../utils/app_theme.dart';
import '../providers/settings_provider.dart';
import 'package:provider/provider.dart';
import '../widgets/premium_card.dart';
import 'rokad_screen.dart';
import 'majoor_upad_screen.dart';
import 'anaj_upad_screen.dart';
import 'product_sales_screen.dart';
import 'general_kharcha_screen.dart';
import 'final_hisab_screen.dart';
import 'start_screen.dart';

class DashboardScreen extends StatefulWidget {
  final SeasonRecord seasonRecord;

  const DashboardScreen({super.key, required this.seasonRecord});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  Future<void> _deleteSeasonRecord() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: AppTheme.errorColor, size: 28),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'common.delete_season'.tr(),
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'common.delete_season_message'.tr(),
              style: TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.errorColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline, size: 16, color: AppTheme.errorColor),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'common.delete_season_warning'.tr(),
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('common.no'.tr()),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.errorColor),
            child: Text('common.yes'.tr()),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      // Show loading
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(child: CircularProgressIndicator()),
      );

      await ApiService.deleteRecord('season_records', widget.seasonRecord.id!);

      if (mounted) {
        Navigator.pop(context); // Close loading
        if (mounted) {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (context) => const StartScreen()),
            (route) => false,
          );
          
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('common.deleted_successfully'.tr()),
                backgroundColor: AppTheme.successColor,
                behavior: SnackBarBehavior.floating,
              ),
            );
          }
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppTheme.primaryColor.withOpacity(0.05),
              AppTheme.surfaceColor,
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(40),
                  bottomRight: Radius.circular(40),
                ),
                child: Container(
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    gradient: AppTheme.primaryGradient,
                  ),
                  child: Stack(
                    children: [
                      // Decorative background icon
                      Positioned(
                        top: -30,
                        right: -20,
                        child: IgnorePointer(
                          child: Icon(
                            Icons.eco_rounded,
                            size: 180,
                            color: Colors.white.withAlpha(20),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                GestureDetector(
                                  onTap: () => Navigator.pushAndRemoveUntil(
                                    context,
                                    MaterialPageRoute(builder: (context) => const StartScreen()),
                                    (route) => false,
                                  ),
                                  child: Container(
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withAlpha(40),
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    child: const Icon(Icons.arrow_back_rounded, color: Colors.white, size: 20),
                                  ),
                                ),
                                Row(
                                  children: [
                                    GestureDetector(
                                      onTap: () => _deleteSeasonRecord(),
                                      child: Container(
                                        padding: const EdgeInsets.all(10),
                                        decoration: BoxDecoration(
                                          color: Colors.white.withAlpha(40),
                                          borderRadius: BorderRadius.circular(14),
                                        ),
                                        child: const Icon(Icons.delete_outline_rounded, color: Colors.white, size: 20),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    _buildLanguageButton(context),
                                  ],
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Text(
                              Provider.of<SettingsProvider>(context, listen: false).isFiscalYearEnabled
                                  ? '${widget.seasonRecord.year}-${(widget.seasonRecord.year + 1).toString().substring(2)} ${'dashboard.season_label'.tr()}'
                                  : '${widget.seasonRecord.year} ${'dashboard.season_label'.tr()}',
                              style: GoogleFonts.outfit(
                                color: Colors.white,
                                fontSize: 32,
                                fontWeight: FontWeight.w900,
                                height: 1.1,
                              ),
                            ),
                            const SizedBox(height: 28),
                            Row(
                              children: [
                                Expanded(
                                  child: _buildHeaderChip(
                                    Icons.calendar_month_rounded,
                                    'dashboard.season'.tr(),
                                    'seasons.${widget.seasonRecord.season}'.tr(),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: _buildHeaderChip(
                                    Icons.person_rounded,
                                    'dashboard.labour'.tr(),
                                    widget.seasonRecord.labourName,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Main Cards
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    _buildDashboardCard(
                      context,
                      icon: Icons.account_balance_wallet,
                      title: 'dashboard.rokad_entry'.tr(),
                      description: 'dashboard.rokad_entry_desc'.tr(),
                      gradient: AppTheme.primaryGradient,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                RokadScreen(seasonRecord: widget.seasonRecord),
                          ),
                        );
                      },
                    ),
                    _buildDashboardCard(
                      context,
                      icon: Icons.people,
                      title: 'dashboard.majoor_upad'.tr(),
                      description: 'dashboard.majoor_upad_desc'.tr(),
                      gradient: AppTheme.earthGradient,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => MajoorUpadScreen(
                                seasonRecord: widget.seasonRecord),
                          ),
                        );
                      },
                    ),
                    _buildDashboardCard(
                      context,
                      icon: Icons.agriculture,
                      title: 'dashboard.anaj_upad'.tr(),
                      description: 'dashboard.anaj_upad_desc'.tr(),
                      gradient: AppTheme.accentGradient,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                AnajUpadScreen(seasonRecord: widget.seasonRecord),
                          ),
                        );
                      },
                    ),
                    _buildDashboardCard(
                      context,
                      icon: Icons.shopping_cart,
                      title: 'dashboard.product_sales'.tr(),
                      description: 'dashboard.product_sales_desc'.tr(),
                      gradient: AppTheme.primaryGradient,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                ProductSalesScreen(seasonRecord: widget.seasonRecord),
                          ),
                        );
                      },
                    ),
                    _buildDashboardCard(
                      context,
                      icon: Icons.receipt_long,
                      title: 'dashboard.general_kharcha'.tr(),
                      description: 'dashboard.general_kharcha_desc'.tr(),
                      gradient: AppTheme.earthGradient,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => GeneralKharchaScreen(
                                seasonRecord: widget.seasonRecord),
                          ),
                        );
                      },
                    ),
                    _buildDashboardCard(
                      context,
                      icon: Icons.calculate,
                      title: 'dashboard.final_hisab'.tr(),
                      description: 'dashboard.final_hisab_desc'.tr(),
                      gradient: AppTheme.primaryGradient,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                FinalHisabScreen(seasonRecordId: widget.seasonRecord.id!),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }



  Widget _buildDashboardCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String description,
    required Gradient gradient,
    required VoidCallback onTap,
  }) {
    return PremiumCard(
      margin: const EdgeInsets.only(bottom: 16),
      onTap: onTap,
      padding: EdgeInsets.zero,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          children: [
            // Watermark Icon
            Positioned(
              right: -20,
              bottom: -20,
              child: Icon(
                icon,
                size: 120,
                color: gradient.colors.first.withAlpha(15),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [gradient.colors.first.withAlpha(40), gradient.colors.first.withAlpha(10)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: gradient.colors.first.withAlpha(20)),
                    ),
                    child: Icon(icon, color: gradient.colors.first, size: 32),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: GoogleFonts.outfit(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          description,
                          style: GoogleFonts.outfit(
                            fontSize: 14,
                            color: AppTheme.textSecondary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppTheme.surfaceColor,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.arrow_forward_ios_rounded, color: gradient.colors.first, size: 14),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderChip(IconData icon, String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppTheme.primaryColor.withOpacity(0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: AppTheme.primaryColor, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: GoogleFonts.outfit(
                    color: AppTheme.textSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  value,
                  style: GoogleFonts.outfit(
                    color: AppTheme.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLanguageButton(BuildContext context) {
    return PopupMenuButton<String>(
      icon: const Icon(Icons.language_rounded, color: Colors.white),
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      onSelected: (String language) async {
        if (language == 'en') {
          await context.setLocale(const Locale('en'));
        } else {
          await context.setLocale(const Locale('gu'));
        }
        if (mounted) setState(() {});
      },
      itemBuilder: (BuildContext context) => [
        PopupMenuItem(
          value: 'en',
          child: Text('common.english'.tr(), style: GoogleFonts.outfit(fontWeight: FontWeight.w600)),
        ),
        PopupMenuItem(
          value: 'gu',
          child: Text('common.gujarati'.tr(), style: GoogleFonts.outfit(fontWeight: FontWeight.w600)),
        ),
      ],
    );
  }
}
