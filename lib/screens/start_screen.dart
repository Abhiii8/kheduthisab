import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/season_record.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import 'package:provider/provider.dart';
import '../providers/settings_provider.dart';
import 'dashboard_screen.dart';
import 'settings_screen.dart';
import 'login_screen.dart';
import '../utils/app_theme.dart';
import 'package:shimmer/shimmer.dart';
import 'apmc_prices_screen.dart';
import '../utils/print_helper.dart';

class StartScreen extends StatefulWidget {
  const StartScreen({super.key});

  @override
  State<StartScreen> createState() => _StartScreenState();
}

class _StartScreenState extends State<StartScreen> with TickerProviderStateMixin {
  int? selectedYear;
  String? selectedSeason;
  String selectedCropType = 'general';
  final TextEditingController labourNameController = TextEditingController();
  final TextEditingController labourBhagController = TextEditingController();
  final FocusNode labourNameFocusNode = FocusNode();
  final FocusNode labourBhagFocusNode = FocusNode();
  List<SeasonRecord> oldRecords = [];
  int? selectedYearFilter;
  bool isLoading = false;
  bool showAddForm = false;
  SeasonRecord? editingRecord;

  // Dashboard data
  double totalRokad = 0;
  double totalMajoorUpad = 0;
  double totalAnajIncome = 0;
  double totalProductSales = 0;
  double totalGeneralKharcha = 0;

  String filterMode = 'year';
  int filterYear = DateTime.now().year;
  String filterSeason = 'monsoon';
  List<SeasonRecord> filteredRecordsForList = [];

  late AnimationController _headerAnimController;
  late AnimationController _cardAnimController;
  late Animation<double> _headerAnimation;
  late Animation<double> _cardAnimation;

  // Design tokens aligned with AppTheme
  static const Color _bg = AppTheme.surfaceColor;
  static const Color _surface = Colors.white;
  static const Color _card = Colors.white;
  static const Color _accent = AppTheme.primaryColor;
  static const Color _accentLight = Color(0xFF10B981); // Emerald 500
  static const Color _accentDim = Color(0xFF047857); // Emerald 700
  static const Color _gold = AppTheme.accentColor;
  static const Color _textPrimary = AppTheme.textPrimary;
  static const Color _textSecondary = AppTheme.textSecondary;
  static const Color _textMuted = Color(0xFF94A3B8); // Slate 400
  static const Color _border = Color(0xFFE2E8F0); // Slate 200

  @override
  void initState() {
    super.initState();
    selectedYear = DateTime.now().year;
    selectedSeason = 'monsoon';

    _headerAnimController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _cardAnimController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    _headerAnimation = CurvedAnimation(
      parent: _headerAnimController,
      curve: Curves.easeOutCubic,
    );
    _cardAnimation = CurvedAnimation(
      parent: _cardAnimController,
      curve: Curves.easeOutCubic,
    );

    _loadAllData();
    _headerAnimController.forward();
    Future.delayed(const Duration(milliseconds: 200), () {
      _cardAnimController.forward();
    });
  }

  @override
  void dispose() {
    _headerAnimController.dispose();
    _cardAnimController.dispose();
    labourNameController.dispose();
    labourBhagController.dispose();
    labourNameFocusNode.dispose();
    labourBhagFocusNode.dispose();
    super.dispose();
  }

  Future<void> _loadAllData() async {
    final userId = await AuthService.getUserId();
    if (userId == null) {
      if (mounted) setState(() => isLoading = false);
      return;
    }

    // 1. Instantly load from cache
    final cachedRecords = await ApiService.getSeasons(userId, fromCache: true);
    if (cachedRecords.isNotEmpty) {
      await _processRecords(cachedRecords, fromCache: true);
    } else {
      if (mounted) setState(() => isLoading = true);
    }

    // 2. Load from network
    final networkRecords = await ApiService.getSeasons(userId, fromCache: false);
    await _processRecords(networkRecords, fromCache: false);
    
    if (mounted) setState(() => isLoading = false);
  }

  Future<void> _processRecords(List<SeasonRecord> records, {required bool fromCache}) async {
    double rokadTotal = 0;
    double majoorTotal = 0;
    double anajTotal = 0;
    double salesTotal = 0;
    double kharchaTotal = 0;
    List<SeasonRecord> filtered = [];

    for (var season in records) {
      bool matches = false;
      if (filterMode == 'year') {
        matches = (season.year == filterYear);
      } else {
        matches = (season.season == filterSeason);
      }
      
      if (matches) {
        filtered.add(season);
        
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
    }

    if (mounted) {
      setState(() {
        oldRecords = records;
        filteredRecordsForList = filtered;
        totalRokad = rokadTotal;
        totalMajoorUpad = majoorTotal;
        totalAnajIncome = anajTotal;
        totalProductSales = salesTotal;
        totalGeneralKharcha = kharchaTotal;
      });
    }
  }

  Future<void> _continue() async {
    if (selectedYear == null ||
        selectedSeason == null ||
        labourNameController.text.trim().isEmpty ||
        labourBhagController.text.trim().isEmpty) {
      _showSnackBar('common.required'.tr(), isError: true);
      return;
    }
    final labourBhag = double.tryParse(labourBhagController.text);
    if (labourBhag == null) {
      _showSnackBar('Invalid bhag values', isError: true);
      return;
    }
    setState(() => isLoading = true);

    final record = SeasonRecord(
      id: editingRecord?.id,
      year: selectedYear!,
      season: selectedSeason!,
      labourName: labourNameController.text.trim(),
      labourBhag: labourBhag,
      totalBhag: 1.0,
      cropType: selectedCropType,
    );

    final userId = await AuthService.getUserId();
    if (userId == null) {
      _showSnackBar('auth.session_expired'.tr(), isError: true);
      setState(() => isLoading = false);
      return;
    }

    if (editingRecord != null) {
      await ApiService.saveSeason(record, userId);
      _showSnackBar('common.saved'.tr());
      await _loadAllData();
      setState(() {
        showAddForm = false;
        editingRecord = null;
        isLoading = false;
      });
    } else {
      final id = await ApiService.saveSeason(record, userId);
      if (id != null) {
        final updatedRecord = record.copyWith(id: id);
        setState(() => isLoading = false);
        if (mounted) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => DashboardScreen(seasonRecord: updatedRecord),
            ),
          ).then((_) async {
            _loadAllData();
          });
        }
      } else {
        setState(() => isLoading = false);
        _showSnackBar('auth.save_failed'.tr(), isError: true);
      }
    }
  }

  void _openOldRecord(SeasonRecord record) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DashboardScreen(seasonRecord: record),
      ),
    );
  }

  void _showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: GoogleFonts.outfit(fontWeight: FontWeight.w600, color: Colors.white),
        ),
        backgroundColor: isError ? const Color(0xFFD32F2F) : _accentDim,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: Stack(
          children: [
            if (isLoading && oldRecords.isEmpty)
              _buildSkeletonLoader()
            else
              showAddForm ? _buildAddForm() : _buildMainScreen(),
          ],
        ),
      ),
    );
  }

  Widget _buildSkeletonLoader() {
    return SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header Skeleton
          Shimmer.fromColors(
            baseColor: Colors.grey.shade300,
            highlightColor: Colors.grey.shade100,
            child: Container(
              margin: const EdgeInsets.all(20),
              padding: const EdgeInsets.all(20),
              height: 160,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(32),
              ),
            ),
          ),
          // Filter Row Skeleton
          Shimmer.fromColors(
            baseColor: Colors.grey.shade300,
            highlightColor: Colors.grey.shade100,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(height: 14, width: 80, color: Colors.white),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(child: Container(height: 48, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)))),
                      const SizedBox(width: 8),
                      Expanded(child: Container(height: 48, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)))),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          // Grid Skeleton
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Expanded(child: _buildSkeletonCard()),
                const SizedBox(width: 16),
                Expanded(child: _buildSkeletonCard()),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Expanded(child: _buildSkeletonCard()),
                const SizedBox(width: 16),
                Expanded(child: _buildSkeletonCard()),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSkeletonCard() {
    return Shimmer.fromColors(
      baseColor: Colors.grey.shade300,
      highlightColor: Colors.grey.shade100,
      child: Container(
        height: 120,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
        ),
      ),
    );
  }

  Widget _buildMainScreen() {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 800),
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FadeTransition(
                opacity: _headerAnimation,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0, -0.3),
                    end: Offset.zero,
                  ).animate(_headerAnimation),
                  child: _buildHeader(),
                ),
              ),

              FadeTransition(
                opacity: _cardAnimation,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
                  child: Column(
                    children: [
                      _buildFilterRow(),
                      const SizedBox(height: 24),
                      _buildStatsGrid(),
                      const SizedBox(height: 20),
                      _buildPrintReportAction(),
                      const SizedBox(height: 20),
                      _buildAddButton(),
                      const SizedBox(height: 28),
                      if (filteredRecordsForList.isNotEmpty) _buildRecordsList(),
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

  // ── HEADER ──────────────────────────────────────────────────────────────────
  Widget _buildHeader() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: _border.withOpacity(0.5)),
        boxShadow: [
          BoxShadow(
            color: _textMuted.withOpacity(0.05),
            blurRadius: 20,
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
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: _border),
                  image: const DecorationImage(
                    image: AssetImage('assets/KhedutHisab.png'),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'KHEDUT HISAB',
                        style: GoogleFonts.outfit(
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                          color: _textPrimary,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: _accent,
                          ),
                        ),
                        const SizedBox(width: 6),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            'start.dashboard_active'.tr(),
                            style: GoogleFonts.outfit(
                              fontSize: 11,
                              color: _accent,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              _headerActionBtn(Icons.storefront_rounded, () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const ApmcPricesScreen()),
                );
              }),
              const SizedBox(width: 6),
              _headerActionBtn(Icons.settings_rounded, () => Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SettingsScreen()),
              )),
              const SizedBox(width: 6),
              _headerActionBtn(Icons.logout_rounded, () async {
                await AuthService.logout();
                if (mounted) {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (context) => const LoginScreen()),
                  );
                }
              }, isDestructive: true),
            ],
          ),
        ],
      ),
    );
  }

  Widget _headerActionBtn(IconData icon, VoidCallback onTap, {bool isDestructive = false}) {
    final color = isDestructive ? const Color(0xFFE53935) : _textSecondary;
    final bgColor = isDestructive ? const Color(0xFFE53935).withOpacity(0.08) : _surface;
    
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isDestructive ? Colors.transparent : _border,
          ),
        ),
        child: Icon(
          icon,
          color: color,
          size: 20,
        ),
      ),
    );
  }

  Widget _headerIconBtn(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: _card,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: _border),
        ),
        child: Icon(icon, color: _textSecondary, size: 18),
      ),
    );
  }

  // ── FILTER ROW ───────────────────────────────────────────────────────────────
  Widget _buildFilterRow() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'start.filter_by'.tr(),
          style: GoogleFonts.outfit(
            fontSize: 12,
            fontWeight: FontWeight.w800,
            color: _textMuted,
            letterSpacing: 2,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            _filterToggle(
              'start.year_wise'.tr(),
              Icons.calendar_month_rounded,
              filterMode == 'year',
              () {
                setState(() => filterMode = 'year');
                _loadAllData();
              },
            ),
            const SizedBox(width: 12),
            _filterToggle(
              'start.season_wise'.tr(),
              Icons.eco_rounded,
              filterMode == 'season',
              () {
                setState(() => filterMode = 'season');
                _loadAllData();
              },
            ),
          ],
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 42,
          child: _buildYearChips(),
        ),
        if (filterMode == 'season') ...[
          const SizedBox(height: 12),
          SizedBox(
            height: 42,
            child: _buildSeasonChips(),
          ),
        ],
      ],
    );
  }

  Widget _filterToggle(String label, IconData icon, bool active, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: active ? _accent : _surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: active ? _accent : _border.withOpacity(0.8),
              width: 1.5,
            ),
            boxShadow: active
                ? [
                    BoxShadow(
                      color: _accent.withOpacity(0.25),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : [
                    BoxShadow(
                      color: _textMuted.withOpacity(0.02),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 16,
                color: active ? Colors.white : _textSecondary,
              ),
              const SizedBox(width: 8),
              Text(
                label.toUpperCase(),
                style: GoogleFonts.outfit(
                  fontSize: 13,
                  fontWeight: active ? FontWeight.w800 : FontWeight.w600,
                  color: active ? Colors.white : _textSecondary,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildYearChips() {
    final settings = Provider.of<SettingsProvider>(context);
    return ListView.builder(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      itemCount: 5,
      itemBuilder: (context, index) {
        final year = 2026 - index;
        final isSelected = filterYear == year;
        final yearDisplay = settings.isFiscalYearEnabled
            ? '$year-${(year + 1).toString().substring(2)}'
            : year.toString();

        return Padding(
          padding: const EdgeInsets.only(right: 8),
          child: GestureDetector(
            onTap: () {
              setState(() => filterYear = year);
              _loadAllData();
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 18),
              decoration: BoxDecoration(
                color: isSelected ? _accent : _surface,
                borderRadius: BorderRadius.circular(100),
                border: Border.all(
                  color: isSelected ? _accent : _border,
                ),
              ),
              child: Center(
                child: Text(
                  yearDisplay,
                  style: GoogleFonts.outfit(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: isSelected ? _bg : _textSecondary,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildSeasonChips() {
    final seasons = ['monsoon', 'winter', 'summer'];
    return ListView.builder(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      itemCount: seasons.length,
      itemBuilder: (context, index) {
        final season = seasons[index];
        final isSelected = filterSeason == season;
        return Padding(
          padding: const EdgeInsets.only(right: 8),
          child: GestureDetector(
            onTap: () {
              setState(() => filterSeason = season);
              _loadAllData();
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 18),
              decoration: BoxDecoration(
                color: isSelected ? _accent : _surface,
                borderRadius: BorderRadius.circular(100),
                border: Border.all(
                  color: isSelected ? _accent : _border,
                ),
              ),
              child: Center(
                child: Text(
                  'seasons.$season'.tr().toUpperCase(),
                  style: GoogleFonts.outfit(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: isSelected ? _bg : _textSecondary,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  // ── STATS GRID ───────────────────────────────────────────────────────────────
  Widget _buildStatsGrid() {
    return LayoutBuilder(
      builder: (context, constraints) {
        int crossAxisCount = constraints.maxWidth > 600 ? 3 : 2;
        return GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: crossAxisCount,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          childAspectRatio: 1.25,
          children: [
            _statCard('dashboard.total_anaj_income'.tr(), totalAnajIncome, Icons.grass_rounded, _accent),
            _statCard('dashboard.total_product_sales'.tr(), totalProductSales, Icons.storefront_rounded, _accentLight),
            _statCard('dashboard.total_rokad'.tr(), totalRokad, Icons.account_balance_wallet_rounded, const Color(0xFF3B82F6)),
            _statCard('dashboard.total_majoor_upad'.tr(), totalMajoorUpad, Icons.people_alt_rounded, const Color(0xFFF59E0B)),
            _statCard('dashboard.total_expenses'.tr(), totalGeneralKharcha, Icons.receipt_long_rounded, const Color(0xFFEF4444)),
          ],
        );
      },
    );
  }

  Widget _buildPrintReportAction() {
    return GestureDetector(
      onTap: () {
        final settings = Provider.of<SettingsProvider>(context, listen: false);
        final yearDisplay = settings.isFiscalYearEnabled
            ? '$filterYear-${(filterYear + 1).toString().substring(2)}'
            : filterYear.toString();
            
        String title = 'start.year_wise'.tr() + ': ' + yearDisplay;
        if (filterMode == 'season') {
          title += '  |  ' + 'start.season_wise'.tr() + ': ' + 'seasons.$filterSeason'.tr();
        }

        PrintHelper.printDashboardReport(
          context,
          title,
          totalAnajIncome,
          totalProductSales,
          totalRokad,
          totalMajoorUpad,
          totalGeneralKharcha,
        );
      },
      child: Container(
        height: 60,
        decoration: BoxDecoration(
          color: _surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _border.withOpacity(0.5)),
          boxShadow: [
            BoxShadow(
              color: _textMuted.withOpacity(0.04),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: _gold.withOpacity(0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.print_rounded, color: _gold, size: 18),
            ),
            const SizedBox(width: 12),
            Text(
              'common.print_report'.tr().toUpperCase(),
              style: GoogleFonts.outfit(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: _textPrimary,
                letterSpacing: 1.0,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _statCard(String label, double amount, IconData icon, Color iconColor) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: _border.withOpacity(0.4)),
        boxShadow: [
          BoxShadow(
            color: _textMuted.withOpacity(0.04),
            blurRadius: 15,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: iconColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: iconColor, size: 20),
              ),
              Icon(Icons.arrow_outward_rounded, color: _textMuted.withOpacity(0.5), size: 16),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: GoogleFonts.outfit(
                  fontSize: 13,
                  color: _textPrimary.withOpacity(0.75),
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 6),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  '₹${amount.toStringAsFixed(0)}',
                  style: GoogleFonts.outfit(
                    fontSize: 26,
                    fontWeight: FontWeight.w900,
                    color: _textPrimary,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _printStatCard() {
    return GestureDetector(
      onTap: () => _showSnackBar('common.coming_soon'.tr()),
      child: Container(
        height: 110,
        decoration: BoxDecoration(
          color: _gold,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.print_rounded, color: Colors.white, size: 26),
            const SizedBox(height: 8),
            Text(
              'common.print_report'.tr(),
              textAlign: TextAlign.center,
              style: GoogleFonts.outfit(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: Colors.white,
                letterSpacing: 0.5,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── ADD BUTTON ───────────────────────────────────────────────────────────────
  Widget _buildAddButton() {
    return GestureDetector(
      onTap: () {
        setState(() {
          showAddForm = true;
          editingRecord = null;
          selectedYear = filterMode == 'year' ? filterYear : DateTime.now().year;
          selectedSeason = filterMode == 'season' ? filterSeason : 'annual';
          labourNameController.clear();
          labourBhagController.clear();
        });
      },
      child: Container(
        height: 64,
        decoration: BoxDecoration(
          color: _accent,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: _accent.withOpacity(0.3),
              blurRadius: 16,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.add_rounded, color: Colors.white, size: 20),
            ),
            const SizedBox(width: 12),
            Text(
              'start.create_new'.tr().toUpperCase(),
              style: GoogleFonts.outfit(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: Colors.white,
                letterSpacing: 1.2,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── RECORDS LIST ─────────────────────────────────────────────────────────────
  Widget _buildRecordsList() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'start.past_records'.tr(),
              style: GoogleFonts.outfit(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: _textMuted,
                letterSpacing: 2,
              ),
            ),
            const SizedBox(width: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: _surface,
                borderRadius: BorderRadius.circular(100),
                border: Border.all(color: _border),
              ),
              child: Text(
                '${filteredRecordsForList.length}',
                style: GoogleFonts.outfit(
                  fontSize: 12,
                  color: _textSecondary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        ...filteredRecordsForList.map((record) => _recordCard(record)),
      ],
    );
  }

  Widget _recordCard(SeasonRecord record) {
    final settings = Provider.of<SettingsProvider>(context, listen: false);
    final yearDisplay = settings.isFiscalYearEnabled
        ? '${record.year}-${(record.year + 1).toString().substring(2)}'
        : record.year.toString();

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(24),
        child: InkWell(
          onTap: () => _openOldRecord(record),
          borderRadius: BorderRadius.circular(24),
          splashColor: _accent.withOpacity(0.1),
          highlightColor: _accent.withOpacity(0.05),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [_accent, _accent.withOpacity(0.7)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: [
                      BoxShadow(
                        color: _accent.withOpacity(0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      record.labourName.isNotEmpty
                          ? record.labourName[0].toUpperCase()
                          : '?',
                      style: GoogleFonts.outfit(
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        record.labourName,
                        style: GoogleFonts.outfit(
                          fontSize: 19,
                          fontWeight: FontWeight.w800,
                          color: _textPrimary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        children: [
                          _infoPill(yearDisplay),
                          _infoPill('seasons.${record.season}'.tr()),
                        ],
                      ),
                    ],
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    setState(() {
                      editingRecord = record;
                      selectedYear = record.year;
                      selectedSeason = record.season;
                      labourNameController.text = record.labourName;
                      labourBhagController.text = record.labourBhag.toStringAsFixed(0);
                      showAddForm = true;
                    });
                  },
                  child: Container(
                    width: 44,
                    height: 44,
                    margin: const EdgeInsets.only(right: 12),
                    decoration: BoxDecoration(
                      color: Colors.grey.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.edit_rounded, color: Colors.grey.shade600, size: 20),
                  ),
                ),
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: _accent.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.arrow_forward_ios_rounded, color: _accent, size: 18),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _infoPill(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: _accent.withOpacity(0.08),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: GoogleFonts.outfit(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: _accent,
        ),
      ),
    );
  }

  // ══════════════════════════════════════════════════════════════════════════════
  // ADD / EDIT FORM
  // ══════════════════════════════════════════════════════════════════════════════
  Widget _buildAddForm() {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              GestureDetector(
                onTap: () => setState(() {
                  showAddForm = false;
                  editingRecord = null;
                }),
                child: Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: _surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: _border),
                    boxShadow: [
                      BoxShadow(
                        color: _textPrimary.withOpacity(0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Icon(Icons.arrow_back_ios_new_rounded, color: _textPrimary, size: 18),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      (editingRecord != null ? 'edit_entry' : 'add_new_entry').tr(),
                      style: GoogleFonts.outfit(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: _textPrimary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      editingRecord != null ? 'start.update_desc'.tr() : 'start.create_desc'.tr(),
                      style: GoogleFonts.outfit(
                        fontSize: 13,
                        color: _textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 28),

          _sectionLabel('common.filter'.tr()),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: _card,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: _border.withOpacity(0.5)),
              boxShadow: [
                BoxShadow(
                  color: _textPrimary.withOpacity(0.02),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 3,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 2.2,
              children: [2026, 2025, 2024, 2023, 2022].map((year) {
                final isSelected = selectedYear == year;
                final settings = Provider.of<SettingsProvider>(context, listen: false);
                final yearDisplay = settings.isFiscalYearEnabled
                    ? '$year-${(year + 1).toString().substring(2)}'
                    : year.toString();

                return GestureDetector(
                  onTap: () => setState(() => selectedYear = year),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: isSelected ? _accent : _card,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSelected ? _accent : _border,
                      ),
                    ),
                    child: Text(
                      yearDisplay,
                      style: GoogleFonts.outfit(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: isSelected ? _bg : _textSecondary,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 20),

          _sectionLabel('dashboard.season'.tr()),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: _card,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: _border.withOpacity(0.5)),
              boxShadow: [
                BoxShadow(
                  color: _textPrimary.withOpacity(0.02),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              children: [
                {
                  'key': 'monsoon',
                  'label': 'seasons.monsoon'.tr(),
                  'icon': Icons.water_drop_rounded,
                  'color': const Color(0xFF64B5F6),
                },
                {
                  'key': 'winter',
                  'label': 'seasons.winter'.tr(),
                  'icon': Icons.ac_unit_rounded,
                  'color': const Color(0xFF80DEEA),
                },
                {
                  'key': 'summer',
                  'label': 'seasons.summer'.tr(),
                  'icon': Icons.wb_sunny_rounded,
                  'color': const Color(0xFFFFCC80),
                },
                {
                  'key': 'annual',
                  'label': 'Annual (Full Year)',
                  'icon': Icons.calendar_month_rounded,
                  'color': _accentLight,
                },
              ].map((s) {
                final isSelected = selectedSeason == s['key'];
                final color = s['color'] as Color;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: GestureDetector(
                    onTap: () => setState(() => selectedSeason = s['key'] as String?),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      decoration: BoxDecoration(
                        color: isSelected ? color.withOpacity(0.12) : _card,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: isSelected ? color.withOpacity(0.5) : _border,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(s['icon'] as IconData,
                              color: isSelected ? color : _textMuted, size: 18),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Text(
                              s['label'] as String,
                              style: GoogleFonts.outfit(
                                fontSize: 16,
                                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                                color: isSelected ? color : _textSecondary,
                              ),
                            ),
                          ),
                          if (isSelected)
                            Container(
                              width: 20,
                              height: 20,
                              decoration: BoxDecoration(
                                color: color,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.check_rounded,
                                  color: Colors.white, size: 12),
                            ),
                        ],
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          _sectionLabel('common.crop_type'.tr()),
          const SizedBox(height: 10),
          Column(
            children: [
              GestureDetector(
                onTap: () {
                  setState(() {
                    selectedCropType = 'general';
                  });
                },
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: selectedCropType == 'general' ? _accent.withOpacity(0.12) : _card,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: selectedCropType == 'general' ? _accent.withOpacity(0.5) : _border,
                      width: selectedCropType == 'general' ? 2 : 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.agriculture_rounded,
                        color: selectedCropType == 'general' ? _accent : _textSecondary,
                        size: 24,
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Text(
                          'common.general_farming'.tr(),
                          style: GoogleFonts.outfit(
                            fontSize: 16,
                            fontWeight: selectedCropType == 'general' ? FontWeight.w700 : FontWeight.w500,
                            color: selectedCropType == 'general' ? _accent : _textSecondary,
                          ),
                        ),
                      ),
                      if (selectedCropType == 'general')
                        Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(
                            color: _accent,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.check_rounded, color: Colors.white, size: 14),
                        ),
                    ],
                  ),
                ),
              ),
              GestureDetector(
                onTap: () {
                  setState(() {
                    selectedCropType = 'potato';
                  });
                },
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
                  decoration: BoxDecoration(
                    color: selectedCropType == 'potato' ? _accent.withOpacity(0.12) : _card,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: selectedCropType == 'potato' ? _accent.withOpacity(0.5) : _border,
                      width: selectedCropType == 'potato' ? 2 : 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.eco_rounded,
                        color: selectedCropType == 'potato' ? _accent : _textSecondary,
                        size: 24,
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Text(
                          'common.potato_farming'.tr(),
                          style: GoogleFonts.outfit(
                            fontSize: 16,
                            fontWeight: selectedCropType == 'potato' ? FontWeight.w700 : FontWeight.w500,
                            color: selectedCropType == 'potato' ? _accent : _textSecondary,
                          ),
                        ),
                      ),
                      if (selectedCropType == 'potato')
                        Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(
                            color: _accent,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.check_rounded, color: Colors.white, size: 14),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          _sectionLabel('labour_name'.tr()),
          const SizedBox(height: 10),
          _buildInputField(
            controller: labourNameController,
            focusNode: labourNameFocusNode,
            hint: 'enter_labour_name'.tr(),
            icon: Icons.person_outline_rounded,
          ),
          const SizedBox(height: 20),

          _sectionLabel('labour_bhag'.tr()),
          const SizedBox(height: 10),
          _buildInputField(
            controller: labourBhagController,
            focusNode: labourBhagFocusNode,
            hint: 'enter_labour_bhag'.tr(),
            icon: Icons.calculate_outlined,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
          ),
          const SizedBox(height: 32),

          GestureDetector(
            onTap: _continue,
            child: Container(
              height: 64,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [_accentDim, _accent, _accentLight],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(100),
                boxShadow: [
                  BoxShadow(
                    color: _accent.withOpacity(0.35),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(width: 12),
                  isLoading 
                    ? const SizedBox(height: 24, width: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : Text(
                        'create_season'.tr().toUpperCase(),
                        style: GoogleFonts.outfit(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          letterSpacing: 1.5,
                        ),
                      ),
                  if (!isLoading) ...[
                    const SizedBox(width: 16),
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 18),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionLabel(String text) {
    return Text(
      text.toUpperCase(),
      style: GoogleFonts.outfit(
        fontSize: 12,
        fontWeight: FontWeight.w800,
        color: _textMuted,
        letterSpacing: 2,
      ),
    );
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required FocusNode focusNode,
    required String hint,
    required IconData icon,
    TextInputType? keyboardType,
  }) {
    return Focus(
      onFocusChange: (_) => setState(() {}),
      child: Builder(
        builder: (ctx) {
          final isFocused = focusNode.hasFocus;
          return AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            decoration: BoxDecoration(
              color: _surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isFocused ? _accent : _border,
                width: isFocused ? 2 : 1.5,
              ),
              boxShadow: isFocused
                  ? [BoxShadow(color: _accent.withOpacity(0.15), blurRadius: 15, offset: const Offset(0, 4))]
                  : [],
            ),
            child: TextField(
              controller: controller,
              focusNode: focusNode,
              keyboardType: keyboardType,
              onChanged: (_) => setState(() {}),
              onTap: () => setState(() {}),
              style: GoogleFonts.outfit(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: _textPrimary,
                letterSpacing: 0.5,
              ),
              decoration: InputDecoration(
                filled: true,
                fillColor: Colors.transparent,
                hintText: hint,
                hintStyle: GoogleFonts.outfit(
                  fontSize: 16,
                  color: _textMuted,
                  fontWeight: FontWeight.w400,
                ),
                prefixIcon: Container(
                  margin: const EdgeInsets.all(12),
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: isFocused ? _accent.withOpacity(0.15) : _card,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    icon,
                    color: isFocused ? _accent : _textSecondary,
                    size: 20,
                  ),
                ),
                prefixIconConstraints: const BoxConstraints(minWidth: 52, minHeight: 52),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 18, horizontal: 8),
              ),
            ),
          );
        },
      ),
    );
  }

  // Unused legacy helpers kept to avoid any reference errors
  Widget _buildMinimalSelector(String label, String value, IconData icon, Color color) =>
      const SizedBox.shrink();
  Widget _buildGlassCard({required Widget child, EdgeInsets? padding}) =>
      const SizedBox.shrink();
  Widget _buildPremiumSelectionCard({required String title, required Widget child}) =>
      const SizedBox.shrink();
  Widget _buildPremiumInputCard({
    required String title,
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    required FocusNode focusNode,
    TextInputType? keyboardType,
  }) =>
      const SizedBox.shrink();
}