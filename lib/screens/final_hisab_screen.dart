import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import '../models/season_record.dart';
import '../models/rokad.dart';
import '../models/majoor_upad.dart';
import '../models/anaj_upad.dart';
import '../models/general_kharcha.dart';
import '../utils/app_theme.dart';
import '../utils/print_helper.dart';
import '../widgets/premium_card.dart';

class FinalHisabScreen extends StatefulWidget {
  final int seasonRecordId;

  const FinalHisabScreen({super.key, required this.seasonRecordId});

  @override
  State<FinalHisabScreen> createState() => _FinalHisabScreenState();
}

class _FinalHisabScreenState extends State<FinalHisabScreen> {
  bool isLoading = true;
  SeasonRecord? seasonRecord;
  List<Rokad> rokadList = [];
  List<MajoorUpad> majoorList = [];
  List<AnajUpad> anajList = [];
  List<GeneralKharcha> kharchaList = [];



  double? labourShare;
  double? labourNet;
  double? ownerShare;
  double? ownerNet;

  double totalLabourGrainWithdrawal = 0;
  double totalAnajIncome = 0;
  double totalProductSales = 0;
  double totalRokad = 0;
  double totalMajoorUpad = 0;
  double totalGeneralKharcha = 0;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final userId = await AuthService.getUserId();
    if (userId != null) {
      // 1. Instantly load from cache
      final cachedSeasons = await ApiService.getSeasons(userId, fromCache: true);
      if (cachedSeasons.isNotEmpty) {
        await _processData(fromCache: true);
      } else {
        if (mounted) setState(() => isLoading = true);
      }
    } else {
      if (mounted) setState(() => isLoading = true);
    }

    // 2. Load from network
    await _processData(fromCache: false);
    
    if (mounted) setState(() => isLoading = false);
  }

  Future<void> _processData({required bool fromCache}) async {
    final anajList = await ApiService.getAnaj(widget.seasonRecordId, fromCache: fromCache);
    final salesList = await ApiService.getSales(widget.seasonRecordId, fromCache: fromCache);
    final rokadList = await ApiService.getRokad(widget.seasonRecordId, fromCache: fromCache);
    final majoorList = await ApiService.getMajoor(widget.seasonRecordId, fromCache: fromCache);
    final kharchaList = await ApiService.getKharcha(widget.seasonRecordId, fromCache: fromCache);
    
    final userId = await AuthService.getUserId();
    SeasonRecord? record;
    if (userId != null) {
      final seasons = await ApiService.getSeasons(userId, fromCache: fromCache);
      try {
        record = seasons.firstWhere((s) => s.id == widget.seasonRecordId);
      } catch (_) {}
    }

    if (mounted) {
      setState(() {
        this.anajList = anajList;
        this.rokadList = rokadList;
        this.majoorList = majoorList;
        this.kharchaList = kharchaList;

        totalAnajIncome = anajList.fold(0.0, (sum, a) => sum + a.totalIncome);
        totalLabourGrainWithdrawal = anajList.where((a) => a.isLabourWithdrawal).fold(0.0, (sum, a) => sum + a.totalIncome);
        
        totalProductSales = salesList.fold(0.0, (sum, s) => sum + s.totalAmount);
        totalRokad = rokadList.fold(0.0, (sum, r) => sum + r.amount);
        totalMajoorUpad = majoorList.fold(0.0, (sum, m) => sum + m.total);
        totalGeneralKharcha = kharchaList.fold(0.0, (sum, k) => sum + k.amount);
        seasonRecord = record;
        
        if (record != null && record.labourBhag > 0) {
          _calculate(silent: true);
        }
      });
    }
  }

  Future<void> _printReport() async {
    if (seasonRecord != null && labourShare != null && ownerShare != null) {
      final dateRange = await _showPrintDateOptionDialog();
      if (dateRange != null && mounted) {
        final startStr = DateFormat('dd MMM yyyy').format(dateRange.start);
        final endStr = DateFormat('dd MMM yyyy').format(dateRange.end);
        final rangeDisplay = '$startStr to $endStr';

        await PrintHelper.printFinalHisabReport(
          context,
          seasonRecord!,
          rokadList,
          majoorList,
          anajList,
          kharchaList,
          labourShare!,
          labourNet!,
          ownerShare!,
          ownerNet!,
          totalLabourGrainWithdrawal,
          dateRange: rangeDisplay,
        );
      }
    }
  }

  Future<void> _handleLabourPrint() async {
    if (seasonRecord != null && labourShare != null) {
      final selectedRange = await _showPrintDateOptionDialog();
      if (selectedRange != null) {
        final startStr = DateFormat('dd MMM yyyy').format(selectedRange.start);
        final endStr = DateFormat('dd MMM yyyy').format(selectedRange.end);
        final rangeDisplay = '$startStr - $endStr';

        await PrintHelper.printDetailedLabourReport(
          context: context,
          seasonRecord: seasonRecord!,
          rokadList: rokadList,
          majoorList: majoorList,
          anajList: anajList.where((a) => a.isLabourWithdrawal).toList(),
          totalLabourShare: labourShare!,
          labourNet: labourNet!,
          dateRange: rangeDisplay,
        );
      }
    }
  }

  Future<void> _handleOwnerPrint() async {
    if (seasonRecord != null && ownerShare != null) {
      final selectedRange = await _showPrintDateOptionDialog();
      if (selectedRange != null) {
        final startStr = DateFormat('dd MMM yyyy').format(selectedRange.start);
        final endStr = DateFormat('dd MMM yyyy').format(selectedRange.end);
        final rangeDisplay = '$startStr - $endStr';

        await PrintHelper.printDetailedOwnerReport(
          context: context,
          seasonRecord: seasonRecord!,
          kharchaList: kharchaList,
          majoorList: majoorList,
          totalOwnerShare: ownerShare!,
          ownerNet: ownerNet!,
          dateRange: rangeDisplay,
        );
      }
    }
  }

  Future<DateTimeRange?> _showPrintDateOptionDialog() async {
    final now = DateTime.now();
    // Fiscal Year: 1/4 to 31/3
    final currentFiscalYear = now.month < 4 ? now.year - 1 : now.year;
    final fiscalStart = DateTime(currentFiscalYear, 4, 1);
    final fiscalEnd = DateTime(currentFiscalYear + 1, 3, 31);

    final result = await showDialog<dynamic>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('common.print_options'.tr(), style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.calendar_today_rounded, color: AppTheme.primaryColor),
              title: Text('common.current_year'.tr()),
              subtitle: Text('${DateFormat('dd/MM/yyyy').format(fiscalStart)} - ${DateFormat('dd/MM/yyyy').format(fiscalEnd)}'),
              onTap: () => Navigator.pop(context, DateTimeRange(start: fiscalStart, end: fiscalEnd)),
            ),
            ListTile(
              leading: const Icon(Icons.date_range_rounded, color: AppTheme.accentColor),
              title: Text('common.custom_range'.tr()),
              subtitle: Text('common.select_dates'.tr()),
              onTap: () => Navigator.pop(context, 'CUSTOM'),
            ),
          ],
        ),
      ),
    );

    if (result == 'CUSTOM') {
      return await showDateRangePicker(
        context: context,
        firstDate: DateTime(2020),
        lastDate: DateTime(2030),
        initialDateRange: DateTimeRange(start: fiscalStart, end: fiscalEnd),
        builder: (context, child) {
          return Theme(
            data: Theme.of(context).copyWith(
              colorScheme: ColorScheme.light(
                primary: AppTheme.primaryColor,
                onPrimary: Colors.white,
                surface: Colors.white,
                onSurface: Colors.black,
              ),
            ),
            child: child!,
          );
        },
      );
    }
    
    return result as DateTimeRange?;
  }

  void _calculate({bool silent = false}) {
    if (seasonRecord == null || seasonRecord!.labourBhag <= 0) {
      setState(() {
        labourShare = null;
        labourNet = null;
        ownerShare = null;
        ownerNet = null;
      });
      return;
    }

    double totalIncome = totalProductSales;
    // Old logic: divide total income by the bhag divisor (e.g. 4 for 1/4th)
    labourShare = totalIncome / seasonRecord!.labourBhag;

    double labourDeductions = totalRokad + totalLabourGrainWithdrawal;
    double ownerDeductions = totalGeneralKharcha;

    if (seasonRecord!.cropType == 'potato') {
      ownerDeductions += totalMajoorUpad;
    } else {
      labourDeductions += totalMajoorUpad;
    }

    // labourNet = Share - Deductions
    labourNet = labourShare! - labourDeductions;

    ownerShare = totalIncome - labourShare!;
    ownerNet = ownerShare! - ownerDeductions;

    setState(() {});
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
              // Header with Print Button
              // Professional Header
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 24),
                decoration: const BoxDecoration(
                  gradient: AppTheme.primaryGradient,
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(40),
                    bottomRight: Radius.circular(40),
                  ),
                ),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
                      onPressed: () => Navigator.pop(context),
                    ),
                    Expanded(
                      child: Text(
                        'hisab.title'.tr(),
                        style: GoogleFonts.outfit(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    if (labourShare != null)
                      IconButton(
                        icon: const Icon(Icons.print_rounded, color: Colors.white),
                        onPressed: _printReport,
                        tooltip: 'common.print'.tr(),
                      ),
                  ],
                ),
              ),

              Expanded(
                child: isLoading
                    ? _buildSkeletonLoader()
                    : SingleChildScrollView(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Total Sales Income Premium Card
                      Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF2C3E50), Color(0xFF34495E)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF2C3E50).withOpacity(0.3),
                              blurRadius: 16,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            Text(
                              'hisab.total_sales_income'.tr().toUpperCase(),
                              style: GoogleFonts.outfit(
                                color: Colors.white.withOpacity(0.7),
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.5,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              '₹${totalProductSales.toStringAsFixed(2)}',
                              style: GoogleFonts.outfit(
                                color: Colors.white,
                                fontSize: 42,
                                fontWeight: FontWeight.w900,
                                letterSpacing: -1,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(30),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.inventory_2_rounded, color: Colors.white, size: 16),
                                  const SizedBox(width: 8),
                                  Text(
                                    '${'dashboard.product_sales'.tr()}: ₹${totalProductSales.toStringAsFixed(0)}',
                                    style: GoogleFonts.outfit(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),

                      if (labourShare != null) ...[
                        // Labour Share Premium Section
                        _buildPremiumSectionCard(
                          title: 'hisab.labour_share_title'.tr(),
                          icon: Icons.person_rounded,
                          iconColor: AppTheme.primaryColor,
                          onPrint: _handleLabourPrint,
                          children: [
                            _buildPremiumRow('hisab.labour_share_title'.tr(), labourShare!, isTotal: true, color: AppTheme.primaryColor),
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 16),
                              child: Divider(height: 1),
                            ),
                            Text(
                              'hisab.labour_deductions'.tr(),
                              style: GoogleFonts.outfit(
                                color: Colors.grey.shade600,
                                fontWeight: FontWeight.w800,
                                fontSize: 13,
                                letterSpacing: 1,
                              ),
                            ),
                            const SizedBox(height: 16),
                            _buildPremiumRow('hisab.total_rokad'.tr(), -totalRokad, isDeduction: true),
                            if (seasonRecord?.cropType != 'potato') ...[
                              const SizedBox(height: 12),
                              _buildPremiumRow('hisab.total_majoor_upad'.tr(), -totalMajoorUpad, isDeduction: true),
                            ],
                            const SizedBox(height: 12),
                            _buildPremiumRow('hisab.grain_taken_labour'.tr(), -totalLabourGrainWithdrawal, isDeduction: true),
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 16),
                              child: Divider(height: 1),
                            ),
                            _buildPremiumNetRow(labourNet! >= 0 ? 'hisab.labour_net_profit'.tr() : 'hisab.labour_net_loss'.tr(), labourNet!, AppTheme.primaryColor),
                          ],
                        ),
                        const SizedBox(height: 24),

                        // Owner Share Premium Section
                        _buildPremiumSectionCard(
                          title: 'hisab.owner_share_title'.tr(),
                          icon: Icons.business_center_rounded,
                          iconColor: AppTheme.accentColor,
                          onPrint: _handleOwnerPrint,
                          children: [
                            _buildPremiumRow('hisab.owner_share_title'.tr(), ownerShare!, isTotal: true, color: AppTheme.accentColor),
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 16),
                              child: Divider(height: 1),
                            ),
                            _buildPremiumRow('hisab.total_general_expense'.tr(), -totalGeneralKharcha, isDeduction: true),
                            if (seasonRecord?.cropType == 'potato') ...[
                              const SizedBox(height: 12),
                              _buildPremiumRow('hisab.total_majoor_upad'.tr(), -totalMajoorUpad, isDeduction: true),
                            ],
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 16),
                              child: Divider(height: 1),
                            ),
                            _buildPremiumNetRow(ownerNet! >= 0 ? 'hisab.owner_net_profit'.tr() : 'hisab.owner_net_loss'.tr(), ownerNet!, AppTheme.accentColor),
                          ],
                        ),
                        const SizedBox(height: 24),
                        
                        _buildResultCard(),
                        
                      ] else ...[
                        Center(
                          child: Padding(
                            padding: const EdgeInsets.all(32.0),
                            child: Column(
                              children: [
                                Icon(Icons.calculate_outlined, size: 64, color: Colors.grey.shade400),
                                const SizedBox(height: 16),
                                Text(
                                  'hisab.no_share_defined'.tr(),
                                  style: GoogleFonts.outfit(
                                    color: Colors.grey.shade500,
                                    fontSize: 16,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildResultCard() {
    if (labourNet == null || ownerNet == null) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.green.shade900, Colors.green.shade800, Colors.black87],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.green.withValues(alpha: 0.2),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            'hisab.result'.tr(),
            style: GoogleFonts.outfit(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: Column(
                  children: [
                    Icon(Icons.person_outline, color: Colors.grey.shade400, size: 28),
                    const SizedBox(height: 12),
                    Text(
                      labourNet! > 0 ? 'hisab.labour_takes'.tr() : 'hisab.labour_gives'.tr(),
                      style: GoogleFonts.outfit(
                        color: Colors.grey.shade300,
                        fontSize: 13,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '₹${labourNet!.abs().toStringAsFixed(0)}',
                      style: GoogleFonts.outfit(
                        color: Colors.greenAccent.shade200,
                        fontSize: 28,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 1,
                height: 80,
                color: Colors.grey.shade700,
              ),
              Expanded(
                child: Column(
                  children: [
                    Icon(Icons.business_center_outlined, color: Colors.grey.shade400, size: 28),
                    const SizedBox(height: 12),
                    Text(
                      ownerNet! > 0 ? 'hisab.owner_takes'.tr() : 'hisab.owner_gives'.tr(),
                      style: GoogleFonts.outfit(
                        color: Colors.grey.shade300,
                        fontSize: 13,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '₹${ownerNet!.abs().toStringAsFixed(0)}',
                      style: GoogleFonts.outfit(
                        color: Colors.greenAccent.shade200,
                        fontSize: 28,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPremiumSectionCard({
    required String title,
    required IconData icon,
    required Color iconColor,
    required List<Widget> children,
    VoidCallback? onPrint,
  }) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: iconColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: iconColor, size: 22),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  title,
                  style: GoogleFonts.outfit(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.textPrimary,
                  ),
                ),
              ),
              if (onPrint != null)
                IconButton(
                  icon: Icon(Icons.print_rounded, color: iconColor),
                  onPressed: onPrint,
                  tooltip: 'common.print'.tr(),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
            ],
          ),
          const SizedBox(height: 24),
          ...children,
        ],
      ),
    );
  }

  Widget _buildPremiumRow(String label, double value, {bool isTotal = false, bool isDeduction = false, Color? color}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            label,
            style: GoogleFonts.outfit(
              color: isTotal ? AppTheme.textPrimary : Colors.grey.shade600,
              fontSize: isTotal ? 16 : 14,
              fontWeight: isTotal ? FontWeight.bold : FontWeight.w500,
            ),
          ),
        ),
        Text(
          '${isDeduction ? '- ' : ''}₹${value.abs().toStringAsFixed(2)}',
          style: GoogleFonts.outfit(
            color: isDeduction ? AppTheme.errorColor : (color ?? AppTheme.textPrimary),
            fontSize: isTotal ? 18 : 15,
            fontWeight: isTotal ? FontWeight.w800 : FontWeight.w600,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }

  Widget _buildPremiumNetRow(String label, double value, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: GoogleFonts.outfit(
              color: color,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(
            '₹${value.toStringAsFixed(2)}',
            style: GoogleFonts.outfit(
              color: color,
              fontSize: 24,
              fontWeight: FontWeight.w900,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSkeletonLoader() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: List.generate(4, (index) => Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Shimmer.fromColors(
            baseColor: Colors.grey.shade300,
            highlightColor: Colors.grey.shade100,
            child: Container(
              height: 160,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
              ),
            ),
          ),
        )),
      ),
    );
  }

  @override
  void dispose() {
    super.dispose();
  }
}
