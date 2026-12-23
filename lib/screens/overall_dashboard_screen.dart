import 'package:flutter/material.dart';
import '../utils/app_theme.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:easy_localization/easy_localization.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import '../models/season_record.dart';
import '../widgets/premium_card.dart';
import 'dashboard_screen.dart';
import 'package:shimmer/shimmer.dart';

class OverallDashboardScreen extends StatefulWidget {
  const OverallDashboardScreen({super.key});

  @override
  State<OverallDashboardScreen> createState() => _OverallDashboardScreenState();
}

class _OverallDashboardScreenState extends State<OverallDashboardScreen> {
  List<SeasonRecord> allSeasons = [];
  double totalRokad = 0;
  double totalMajoorUpad = 0;
  double totalAnajIncome = 0;
  double totalProductSales = 0;
  double totalGeneralKharcha = 0;
  bool isLoading = true;
  
  int? selectedYear;
  String? selectedSeason;

  @override
  void initState() {
    super.initState();
    _loadOverallData();
  }

  Future<void> _loadOverallData() async {
    final userId = await AuthService.getUserId();
    if (userId == null) {
      if (mounted) setState(() => isLoading = false);
      return;
    }

    // 1. Instantly load from cache
    final cachedSeasons = await ApiService.getSeasons(userId, fromCache: true);
    if (cachedSeasons.isNotEmpty) {
      await _processSeasons(cachedSeasons, fromCache: true);
    } else {
      if (mounted) setState(() => isLoading = true);
    }

    // 2. Load from network
    final networkSeasons = await ApiService.getSeasons(userId, fromCache: false);
    await _processSeasons(networkSeasons, fromCache: false);
    
    if (mounted) setState(() => isLoading = false);
  }

  Future<void> _processSeasons(List<SeasonRecord> seasons, {required bool fromCache}) async {
    double rokadTotal = 0;
    double majoorTotal = 0;
    double anajTotal = 0;
    double salesTotal = 0;
    double kharchaTotal = 0;

    for (var season in seasons) {
      final rokadList = await ApiService.getRokad(season.id!, fromCache: fromCache);
      final majoorList = await ApiService.getMajoor(season.id!, fromCache: fromCache);
      final anajList = await ApiService.getAnaj(season.id!, fromCache: fromCache);
      final salesList = await ApiService.getSales(season.id!, fromCache: fromCache);
      final kharchaList = await ApiService.getKharcha(season.id!, fromCache: fromCache);

      rokadTotal += rokadList.fold(0.0, (sum, r) => sum + r.amount);
      majoorTotal += majoorList.fold(0.0, (sum, m) => sum + m.total);
      anajTotal += anajList.fold(0.0, (sum, a) => sum + a.totalIncome);
      salesTotal += salesList.fold(0.0, (sum, s) => sum + s.totalAmount);
      kharchaTotal += kharchaList.fold(0.0, (sum, k) => sum + k.amount);
    }

    if (mounted) {
      setState(() {
        allSeasons = seasons;
        totalRokad = rokadTotal;
        totalMajoorUpad = majoorTotal;
        totalAnajIncome = anajTotal;
        totalProductSales = salesTotal;
        totalGeneralKharcha = kharchaTotal;
      });
    }
  }

  void _openSeason(SeasonRecord record) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DashboardScreen(seasonRecord: record),
      ),
    );
  }

  void _showPrintDialog() {
    // TODO: Implement print functionality
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('common.coming_soon'.tr()),
        backgroundColor: const Color(0xFF4CAF50),
      ),
    );
  }

  Widget _buildSkeletonDashboard() {
    return Column(
      children: [
        // Skeleton Header
        Shimmer.fromColors(
          baseColor: Colors.grey.shade300,
          highlightColor: Colors.grey.shade100,
          child: Container(
            width: double.infinity,
            height: 180,
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(40),
                bottomRight: Radius.circular(40),
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: [
                // Skeleton Cards Row 1
                Row(
                  children: [
                    Expanded(child: _buildSkeletonCard()),
                    const SizedBox(width: 12),
                    Expanded(child: _buildSkeletonCard()),
                  ],
                ),
                const SizedBox(height: 12),
                // Skeleton Cards Row 2
                Row(
                  children: [
                    Expanded(child: _buildSkeletonCard()),
                    const SizedBox(width: 12),
                    Expanded(child: _buildSkeletonCard()),
                  ],
                ),
                const SizedBox(height: 12),
                // Skeleton General Expense & Print
                Row(
                  children: [
                    Expanded(child: _buildSkeletonCard()),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Shimmer.fromColors(
                        baseColor: Colors.grey.shade300,
                        highlightColor: Colors.grey.shade100,
                        child: Container(
                          height: 125,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                // Skeleton Add New Season
                Shimmer.fromColors(
                  baseColor: Colors.grey.shade300,
                  highlightColor: Colors.grey.shade100,
                  child: Container(
                    height: 60,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                // Skeleton Labour List
                Shimmer.fromColors(
                  baseColor: Colors.grey.shade300,
                  highlightColor: Colors.grey.shade100,
                  child: Container(
                    height: 200,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSkeletonCard() {
    return Shimmer.fromColors(
      baseColor: Colors.grey.shade300,
      highlightColor: Colors.grey.shade100,
      child: Container(
        height: 125,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE8F5E9),
      body: SafeArea(
        child: isLoading
            ? _buildSkeletonDashboard()
            : Column(
                children: [
                  // Professional Header
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 24),
                    decoration: const BoxDecoration(
                      gradient: AppTheme.primaryGradient,
                      borderRadius: BorderRadius.only(
                        bottomLeft: Radius.circular(40),
                        bottomRight: Radius.circular(40),
                      ),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'app_title'.tr().toUpperCase(),
                                  style: GoogleFonts.outfit(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white.withOpacity(0.6),
                                    letterSpacing: 2,
                                  ),
                                ),
                                Text(
                                  'dashboard.overall_title'.tr(),
                                  style: GoogleFonts.outfit(
                                    fontSize: 28,
                                    fontWeight: FontWeight.w900,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                            Container(
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: IconButton(
                                icon: const Icon(Icons.language_rounded, color: Colors.white),
                                onPressed: () {},
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        Row(
                          children: [
                            Expanded(
                              child: _buildHeaderSelector(
                                icon: Icons.calendar_today_rounded,
                                label: 'dashboard.season'.tr(),
                                value: selectedSeason != null ? 'seasons.${selectedSeason!.toLowerCase()}'.tr() : 'common.select'.tr(),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _buildHeaderSelector(
                                icon: Icons.person_rounded,
                                label: 'dashboard.labour'.tr(),
                                value: allSeasons.isNotEmpty ? allSeasons.first.labourName : 'common.select'.tr(),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // Content
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Column(
                        children: [
                          // Summary Cards Row 1
                          Row(
                            children: [
                              Expanded(
                                child: _buildSummaryCard(
                                  'dashboard.total_anaj_income'.tr(),
                                  '₹ ${totalAnajIncome.toStringAsFixed(2)}',
                                  const Color(0xFFFFB74D),
                                  Icons.agriculture,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _buildSummaryCard(
                                  'dashboard.total_product_sales'.tr(),
                                  '₹ ${totalProductSales.toStringAsFixed(2)}',
                                  const Color(0xFF66BB6A),
                                  Icons.shopping_cart,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),

                          // Summary Cards Row 2
                          Row(
                            children: [
                              Expanded(
                                child: _buildSummaryCard(
                                  'dashboard.total_rokad'.tr(),
                                  '₹ ${totalRokad.toStringAsFixed(2)}',
                                  const Color(0xFF4CAF50),
                                  Icons.account_balance_wallet,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _buildSummaryCard(
                                  'dashboard.total_majoor_upad'.tr(),
                                  '₹ ${totalMajoorUpad.toStringAsFixed(2)}',
                                  const Color(0xFFF44336),
                                  Icons.people,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),

                          // General Expense and Print Button
                          Row(
                            children: [
                              Expanded(
                                child: _buildSummaryCard(
                                  'dashboard.total_expenses'.tr(),
                                  '₹ ${totalGeneralKharcha.toStringAsFixed(2)}',
                                  const Color(0xFFFFB74D),
                                  Icons.receipt_long,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: GestureDetector(
                                  onTap: _showPrintDialog,
                                  child: Container(
                                    height: 125,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF66BB6A),
                                      borderRadius: BorderRadius.circular(16),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withOpacity(0.1),
                                          blurRadius: 8,
                                          offset: const Offset(0, 4),
                                        ),
                                      ],
                                    ),
                                    child: Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Icon(Icons.print, color: Colors.white, size: 40),
                                        const SizedBox(height: 8),
                                        Text(
                                          'dashboard.print_dashboard'.tr(),
                                          textAlign: TextAlign.center,
                                          style: GoogleFonts.zain(
                                            fontSize: 14,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),

                          // Add New Season Button
                          PremiumCard(
                            margin: EdgeInsets.zero,
                            gradient: const LinearGradient(
                              colors: [AppTheme.primaryColor, AppTheme.secondaryColor],
                            ),
                            onTap: () => Navigator.pop(context),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.add_circle_rounded, color: Colors.white),
                                const SizedBox(width: 12),
                                Text(
                                  'dashboard.add_new_season'.tr(),
                                  style: GoogleFonts.outfit(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 24),

                          // Labour Names Section
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.05),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(Icons.people, color: const Color(0xFF2E7D32), size: 24),
                                    const SizedBox(width: 8),
                                    Text(
                                      'dashboard.labour_names'.tr(),
                                      style: GoogleFonts.zain(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                        color: const Color(0xFF2E7D32),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16),
                                if (allSeasons.isEmpty)
                                  Center(
                                    child: Padding(
                                      padding: const EdgeInsets.all(20),
                                      child: Text(
                                        'dashboard.no_labour'.tr(),
                                        style: GoogleFonts.zain(
                                          fontSize: 14,
                                          color: Colors.grey,
                                        ),
                                      ),
                                    ),
                                  )
                                else
                                  ...allSeasons.take(3).map((season) {
                                    return Container(
                                      margin: const EdgeInsets.only(bottom: 8),
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        gradient: const LinearGradient(
                                          colors: [Color(0xFFFFF8E1), Color(0xFFFFECB3)],
                                        ),
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(
                                          color: const Color(0xFFFFB74D),
                                          width: 1,
                                        ),
                                      ),
                                      child: Row(
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.all(8),
                                            decoration: BoxDecoration(
                                              color: Colors.white,
                                              borderRadius: BorderRadius.circular(8),
                                            ),
                                            child: Icon(
                                              Icons.description,
                                              color: const Color(0xFFFF9800),
                                              size: 20,
                                            ),
                                          ),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  'dashboard.click_to_add'.tr(),
                                                  style: GoogleFonts.zain(
                                                    fontSize: 11,
                                                    color: const Color(0xFF795548),
                                                  ),
                                                ),
                                                const SizedBox(height: 2),
                                                Text(
                                                  season.labourName,
                                                  style: GoogleFonts.zain(
                                                    fontSize: 14,
                                                    fontWeight: FontWeight.bold,
                                                    color: const Color(0xFF2E7D32),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          IconButton(
                                            icon: const Icon(Icons.arrow_forward_ios, size: 16),
                                            color: const Color(0xFF795548),
                                            onPressed: () => _openSeason(season),
                                          ),
                                        ],
                                      ),
                                    );
                                  }),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildHeaderSelector({required IconData icon, required String label, required String value}) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.white, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label.toUpperCase(),
                  style: GoogleFonts.outfit(
                    color: Colors.white.withOpacity(0.5),
                    fontSize: 8,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1,
                  ),
                ),
                Text(
                  value,
                  style: GoogleFonts.outfit(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const Icon(Icons.keyboard_arrow_down_rounded, color: Colors.white54, size: 16),
        ],
      ),
    );
  }

  Widget _buildSummaryCard(String title, String amount, Color color, IconData icon) {
    return PremiumCard(
      margin: EdgeInsets.zero,
      color: Colors.white,
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: 16),
              ),
              const Icon(Icons.more_vert_rounded, color: Colors.grey, size: 14),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            title.toUpperCase(),
            style: GoogleFonts.outfit(
              fontSize: 8,
              fontWeight: FontWeight.w800,
              color: Colors.grey.shade500,
              letterSpacing: 0.5,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              amount,
              style: GoogleFonts.outfit(
                fontSize: 16,
                fontWeight: FontWeight.w900,
                color: AppTheme.primaryColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
