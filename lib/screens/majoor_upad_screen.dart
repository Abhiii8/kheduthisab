import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:shimmer/shimmer.dart';
import 'package:intl/intl.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/season_record.dart';
import '../models/majoor_upad.dart';
import '../services/api_service.dart';
import '../utils/app_theme.dart';
import '../widgets/premium_card.dart';
import '../widgets/styled_form_sheet.dart';
import '../widgets/styled_voice_field.dart';
import '../utils/print_helper.dart';

class MajoorUpadScreen extends StatefulWidget {
  final SeasonRecord seasonRecord;

  const MajoorUpadScreen({super.key, required this.seasonRecord});

  @override
  State<MajoorUpadScreen> createState() => _MajoorUpadScreenState();
}

class _MajoorUpadScreenState extends State<MajoorUpadScreen> {
  List<MajoorUpad> majoorList = [];
  bool isLoading = true;
  double totalMajoorUpad = 0;

  @override
  void initState() {
    super.initState();
    _loadMajoorUpad();
  }

  Future<void> _loadMajoorUpad() async {
    // 1. Cache
    final cachedList = await ApiService.getMajoor(widget.seasonRecord.id!, fromCache: true);
    if (cachedList.isNotEmpty) {
      if (mounted) {
        setState(() {
          majoorList = cachedList;
          totalMajoorUpad = cachedList.fold(0.0, (sum, m) => sum + m.total);
          isLoading = false;
        });
      }
    } else {
      if (mounted) setState(() => isLoading = true);
    }

    // 2. Network
    final list = await ApiService.getMajoor(widget.seasonRecord.id!, fromCache: false);
    if (mounted) {
      setState(() {
        majoorList = list;
        totalMajoorUpad = list.fold(0.0, (sum, m) => sum + m.total);
        isLoading = false;
      });
    }
  }

  Future<void> _showAddEditSheet({MajoorUpad? majoor}) async {
    final dateController = TextEditingController(
      text: majoor != null ? DateFormat('yyyy-MM-dd').format(majoor.date) : DateFormat('yyyy-MM-dd').format(DateTime.now()),
    );
    final labourCountController = TextEditingController(text: majoor?.labourCount.toString() ?? '');
    final morningCountController = TextEditingController();
    final eveningCountController = TextEditingController();
    final subLabourNameController = TextEditingController(text: majoor?.subLabourName ?? '');
    final perDayAmountController = TextEditingController(text: majoor?.perDayAmount.toString() ?? '');
    final totalAmountController = TextEditingController(text: majoor?.total.toString() ?? '');
    bool isHalfDaySplit = false;
    String baseNote = majoor?.note ?? '';
    if (baseNote.contains('[SPLIT:')) {
      isHalfDaySplit = true;
      final splitMatch = RegExp(r'\[SPLIT:M=([\d\.]+),E=([\d\.]+)\]').firstMatch(baseNote);
      if (splitMatch != null) {
        morningCountController.text = splitMatch.group(1)!;
        eveningCountController.text = splitMatch.group(2)!;
      }
      baseNote = baseNote.replaceAll(RegExp(r'\[SPLIT:M=([\d\.]+),E=([\d\.]+)\]\s*'), '');
    }
    
    final noteController = TextEditingController(text: baseNote);
    bool isLumpsum = majoor?.isLumpsum ?? false;
    bool isSaving = false;
    bool isBagRate = widget.seasonRecord.cropType == 'potato';

    void Function() updateState = () {}; // placeholder for setModalState

    labourCountController.addListener(() => updateState());
    morningCountController.addListener(() => updateState());
    eveningCountController.addListener(() => updateState());
    perDayAmountController.addListener(() => updateState());
    totalAmountController.addListener(() => updateState());

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            updateState = () {
              setModalState(() {});
            };

            // Calculate live total
            double liveLabourCount = 0;
            if (isHalfDaySplit) {
              final morning = double.tryParse(morningCountController.text) ?? 0;
              final evening = double.tryParse(eveningCountController.text) ?? 0;
              liveLabourCount = (morning + evening) / 2;
            } else {
              liveLabourCount = double.tryParse(labourCountController.text) ?? 0;
            }
            final livePerDayAmount = double.tryParse(perDayAmountController.text) ?? 0;
            final liveTotal = liveLabourCount * livePerDayAmount;

            return StyledFormSheet(
              title: majoor == null ? 'majoor.add_entry'.tr() : 'majoor.edit'.tr(),
              actions: [
                ElevatedButton(
                  onPressed: isSaving ? null : () async {
                    if (dateController.text.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('common.required'.tr())),
                      );
                      return;
                    }

                    if (isLumpsum && totalAmountController.text.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('majoor.enter_total'.tr())),
                      );
                      return;
                    }

                    if (!isLumpsum && (perDayAmountController.text.isEmpty)) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('majoor.enter_count_rate'.tr())),
                      );
                      return;
                    }

                    if (isBagRate && subLabourNameController.text.trim().isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('majoor.enter_labour_name'.tr())),
                      );
                      return;
                    }

                    if (!isLumpsum && !isHalfDaySplit && labourCountController.text.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(isBagRate ? 'majoor.enter_bags_rate'.tr() : 'majoor.enter_count_rate'.tr())),
                      );
                      return;
                    }

                    setModalState(() => isSaving = true);

                    double labourCount = 0;
                    if (isHalfDaySplit) {
                      final morning = double.tryParse(morningCountController.text) ?? 0;
                      final evening = double.tryParse(eveningCountController.text) ?? 0;
                      labourCount = (morning + evening) / 2;
                    } else {
                      labourCount = double.tryParse(labourCountController.text) ?? 0;
                    }

                    final perDayAmount = double.tryParse(perDayAmountController.text) ?? 0;
                    final total = double.tryParse(totalAmountController.text) ?? 0;

                    String finalNote = noteController.text.trim();
                    if (isHalfDaySplit && !isBagRate) {
                      final m = morningCountController.text.isEmpty ? "0" : morningCountController.text;
                      final e = eveningCountController.text.isEmpty ? "0" : eveningCountController.text;
                      finalNote = "[SPLIT:M=$m,E=$e] $finalNote".trim();
                    }
                    
                    final majoorEntry = MajoorUpad(
                      id: majoor?.id,
                      seasonRecordId: widget.seasonRecord.id!,
                      date: DateFormat('yyyy-MM-dd').parse(dateController.text),
                      isLumpsum: isLumpsum,
                      labourCount: isLumpsum ? 0 : labourCount,
                      perDayAmount: isLumpsum ? 0 : perDayAmount,
                      total: isLumpsum ? total : (labourCount * perDayAmount),
                      note: finalNote.isEmpty ? null : finalNote,
                      wageType: isBagRate ? 'bag_rate' : 'daily',
                      subLabourName: isBagRate ? subLabourNameController.text.trim() : null,
                    );
                    if (majoorEntry.id == null) {
                      await ApiService.saveMajoor(majoorEntry);
                    } else {
                      await ApiService.saveMajoor(majoorEntry);
                    }

                    if (mounted) {
                      setModalState(() => isSaving = false);
                      Navigator.pop(context);
                      _loadMajoorUpad();
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: isSaving 
                    ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : Text('common.save'.tr(), style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
                ),
              ],
              child: Column(
                children: [
                  StyledTextField(
                    controller: dateController,
                    label: 'majoor.date'.tr(),
                    icon: Icons.calendar_today_rounded,
                    readOnly: true,
                    onTap: () async {
                      final date = await showDatePicker(
                        context: context,
                        initialDate: majoor?.date ?? DateTime.now(),
                        firstDate: DateTime(2020),
                        lastDate: DateTime.now(),
                      );
                      if (date != null) {
                        dateController.text = DateFormat('yyyy-MM-dd').format(date);
                      }
                    },
                  ),
                  const SizedBox(height: 20),
                  if (!isBagRate)
                    StyledToggleButton(
                      label: 'common.entry_type'.tr(),
                      value: isLumpsum,
                      onChanged: (val) => setModalState(() => isLumpsum = val),
                      falseLabel: 'common.daily_rate'.tr(),
                      trueLabel: 'common.lumpsum'.tr(),
                    ),
                  if (!isBagRate) const SizedBox(height: 20),
                  if (isLumpsum)
                    StyledTextField(
                      controller: totalAmountController,
                      label: 'common.total_amount'.tr(),
                      icon: Icons.payments_rounded,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    )
                  else if (isBagRate) ...[
                    StyledTextField(
                      controller: subLabourNameController,
                      label: 'majoor.labour_name'.tr(),
                      icon: Icons.person_rounded,
                    ),
                    const SizedBox(height: 20),
                    StyledTextField(
                      controller: labourCountController,
                      label: 'majoor.bags_filled'.tr(),
                      icon: Icons.shopping_bag_rounded,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    ),
                  ] else ...[
                    CheckboxListTile(
                      title: Text('majoor.half_day_split'.tr(), style: GoogleFonts.outfit(fontWeight: FontWeight.w600)),
                      value: isHalfDaySplit,
                      onChanged: (val) {
                        setModalState(() {
                          isHalfDaySplit = val ?? false;
                        });
                      },
                      activeColor: AppTheme.primaryColor,
                      controlAffinity: ListTileControlAffinity.leading,
                      contentPadding: EdgeInsets.zero,
                    ),
                    if (isHalfDaySplit) ...[
                      Row(
                        children: [
                          Expanded(
                            child: StyledTextField(
                              controller: morningCountController,
                              label: 'majoor.morning_labour'.tr(),
                              icon: Icons.wb_sunny_rounded,
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: StyledTextField(
                              controller: eveningCountController,
                              label: 'majoor.evening_labour'.tr(),
                              icon: Icons.nights_stay_rounded,
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            ),
                          ),
                        ],
                      ),
                    ] else ...[
                      StyledTextField(
                        controller: labourCountController,
                        label: 'majoor.labour_count'.tr(),
                        icon: Icons.people_rounded,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      ),
                    ],
                  ],
                  if (!isLumpsum) ...[
                    const SizedBox(height: 20),
                    StyledTextField(
                      controller: perDayAmountController,
                      label: isBagRate ? 'majoor.rate_per_bag'.tr() : 'majoor.per_day_amount'.tr(),
                      icon: Icons.currency_rupee_rounded,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    ),
                    if (isHalfDaySplit && !isBagRate)
                      Padding(
                        padding: const EdgeInsets.only(top: 8.0, left: 12.0),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'majoor.full_day_wage_note'.tr(),
                            style: GoogleFonts.outfit(
                              fontSize: 12,
                              color: Colors.grey[600],
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                    if (liveLabourCount > 0 || livePerDayAmount > 0) ...[
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppTheme.primaryColor.withOpacity(0.05),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppTheme.primaryColor.withOpacity(0.1)),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '${liveLabourCount.toStringAsFixed(1).replaceAll(RegExp(r'\.0$'), '')} ${isBagRate ? 'majoor.bags_filled'.tr() : 'common.days'.tr()}',
                              style: GoogleFonts.outfit(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: AppTheme.primaryColor,
                              ),
                            ),
                            Text(
                              '₹${liveTotal.toStringAsFixed(0)}',
                              style: GoogleFonts.outfit(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: AppTheme.primaryColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                  const SizedBox(height: 20),
                  StyledVoiceField(
                    controller: noteController,
                    label: 'common.note_optional'.tr(),
                    icon: Icons.note_rounded,
                    keyboardType: TextInputType.text,
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _deleteMajoorUpad(MajoorUpad majoor) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('common.confirm_delete'.tr()),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('common.no'.tr()),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('common.yes'.tr()),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await ApiService.deleteRecord('majoor_upad', majoor.id!);
      _loadMajoorUpad();
    }
  }

  Future<void> _printReport() async {
    if (majoorList.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('common.no_data'.tr())),
      );
      return;
    }
    await PrintHelper.printMajoorReport(
      context,
      widget.seasonRecord,
      majoorList,
      totalMajoorUpad,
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
              height: 120,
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

  String _buildLabourSubtitleText(MajoorUpad majoor) {
    if (majoor.note != null && majoor.note!.contains('[SPLIT:')) {
      final splitMatch = RegExp(r'\[SPLIT:M=([\d\.]+),E=([\d\.]+)\]').firstMatch(majoor.note!);
      if (splitMatch != null) {
        final m = splitMatch.group(1)!.replaceAll(RegExp(r'\.0$'), '');
        final e = splitMatch.group(2)!.replaceAll(RegExp(r'\.0$'), '');
        return '${'majoor.morning_labour'.tr()}: $m, ${'majoor.evening_labour'.tr()}: $e × ₹${majoor.perDayAmount.toStringAsFixed(2)}';
      }
    }
    return '${majoor.labourCount.toStringAsFixed(1).replaceAll(RegExp(r'\.0$'), '')} ${'majoor.labour_count'.tr()} × ₹${majoor.perDayAmount.toStringAsFixed(2)}';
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
                        'majoor.title'.tr(),
                        style: GoogleFonts.outfit(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.print_rounded, color: Colors.white),
                      onPressed: _printReport,
                      tooltip: 'common.print'.tr(),
                    ),
                  ],
                ),
              ),
              if (isLoading)
                Expanded(child: _buildSkeletonLoader())
              else ...[
                PremiumCard(
                  margin: const EdgeInsets.all(16),
                  gradient: const LinearGradient(
                    colors: [Color(0xFFE67E22), Color(0xFFD35400)],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'majoor.total_majoor_upad'.tr().toUpperCase(),
                            style: GoogleFonts.outfit(
                              color: Colors.white.withOpacity(0.6),
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '₹${totalMajoorUpad.toStringAsFixed(2)}',
                            style: GoogleFonts.outfit(
                              color: Colors.white,
                              fontSize: 32,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(
                          Icons.people_alt_rounded,
                          color: Colors.white,
                          size: 32,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: majoorList.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.people, size: 64, color: Colors.grey[400]),
                        const SizedBox(height: 16),
                        Text(
                          'majoor.no_entries'.tr(),
                          style: TextStyle(color: Colors.grey[600], fontSize: 16),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: majoorList.length,
                    itemBuilder: (context, index) {
                      final majoor = majoorList[index];
                      return PremiumCard(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(
                            '₹${majoor.total.toStringAsFixed(2)}',
                            style: GoogleFonts.outfit(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.primaryColor,
                            ),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  Icon(Icons.calendar_today_rounded, size: 12, color: Colors.grey.shade500),
                                  const SizedBox(width: 4),
                                  Text(
                                    DateFormat('dd MMM yyyy').format(majoor.date),
                                    style: TextStyle(color: Colors.grey.shade600),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                  majoor.wageType == 'bag_rate'
                                      ? '${majoor.subLabourName ?? 'Unknown'} • ${majoor.labourCount.toStringAsFixed(1).replaceAll(RegExp(r'\.0$'), '')} ${'majoor.bags_filled'.tr()} × ₹${majoor.perDayAmount.toStringAsFixed(2)}'
                                      : majoor.isLumpsum 
                                          ? 'majoor.lumpsum_entry'.tr()
                                          : _buildLabourSubtitleText(majoor),
                                  style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                                ),
                              ],
                            ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.edit_rounded, color: AppTheme.secondaryColor, size: 20),
                                onPressed: () => _showAddEditSheet(majoor: majoor),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent, size: 20),
                                onPressed: () => _deleteMajoorUpad(majoor),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddEditSheet(),
        backgroundColor: AppTheme.primaryColor,
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: Text(
          'majoor.add_entry'.tr(),
          style: GoogleFonts.outfit(fontWeight: FontWeight.w700, color: Colors.white),
        ),
      ),
    );
  }
}
