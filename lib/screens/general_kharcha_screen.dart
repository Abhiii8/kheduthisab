import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:shimmer/shimmer.dart';
import 'package:intl/intl.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/general_kharcha.dart';
import '../models/season_record.dart';
import '../services/api_service.dart';
import '../utils/app_theme.dart';
import '../widgets/premium_card.dart';
import '../widgets/styled_form_sheet.dart';
import '../widgets/styled_voice_field.dart';
import '../utils/print_helper.dart';

class GeneralKharchaScreen extends StatefulWidget {
  final SeasonRecord seasonRecord;

  const GeneralKharchaScreen({super.key, required this.seasonRecord});

  @override
  State<GeneralKharchaScreen> createState() => _GeneralKharchaScreenState();
}

class _GeneralKharchaScreenState extends State<GeneralKharchaScreen> {
  List<GeneralKharcha> kharchaList = [];
  bool isLoading = true;
  double totalKharcha = 0;

  final List<String> categories = [
    'seeds',
    'fertilizer',
    'tractor',
    'diesel',
    'water',
    'other',
  ];

  @override
  void initState() {
    super.initState();
    _loadKharcha();
  }

  Future<void> _loadKharcha() async {
    // 1. Cache
    final cachedList = await ApiService.getKharcha(widget.seasonRecord.id!, fromCache: true);
    if (cachedList.isNotEmpty) {
      if (mounted) {
        setState(() {
          kharchaList = cachedList;
          totalKharcha = cachedList.fold(0.0, (sum, k) => sum + k.amount);
          isLoading = false;
        });
      }
    } else {
      if (mounted) setState(() => isLoading = true);
    }

    // 2. Network
    final list = await ApiService.getKharcha(widget.seasonRecord.id!, fromCache: false);
    if (mounted) {
      setState(() {
        kharchaList = list;
        totalKharcha = list.fold(0.0, (sum, k) => sum + k.amount);
        isLoading = false;
      });
    }
  }

  Future<void> _showAddEditSheet({GeneralKharcha? kharcha}) async {
    final dateController = TextEditingController(
      text: kharcha != null ? DateFormat('yyyy-MM-dd').format(kharcha.date) : DateFormat('yyyy-MM-dd').format(DateTime.now()),
    );
    final amountController = TextEditingController(text: kharcha?.amount.toString() ?? '');
    final noteController = TextEditingController(text: kharcha?.note ?? '');
    String selectedCategory = kharcha?.category ?? categories[0];
    bool isSaving = false;

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return StyledFormSheet(
              title: kharcha == null ? 'kharcha.add_entry'.tr() : 'kharcha.edit'.tr(),
              actions: [
                ElevatedButton(
                  onPressed: isSaving ? null : () async {
                    if (dateController.text.isEmpty || amountController.text.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('common.required'.tr())),
                      );
                      return;
                    }

                    setModalState(() => isSaving = true);

                    final kharchaEntry = GeneralKharcha(
                      id: kharcha?.id,
                      seasonRecordId: widget.seasonRecord.id!,
                      date: DateFormat('yyyy-MM-dd').parse(dateController.text),
                      amount: double.tryParse(amountController.text) ?? 0,
                      category: selectedCategory,
                      note: noteController.text.isEmpty ? null : noteController.text,
                    );

                    if (kharchaEntry.id == null) {
                      await ApiService.saveKharcha(kharchaEntry);
                    } else {
                      await ApiService.saveKharcha(kharchaEntry);
                    }

                    if (mounted) {
                      setModalState(() => isSaving = false);
                      Navigator.pop(context);
                      _loadKharcha();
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
                    : Text('kharcha.save'.tr(), style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
                ),
              ],
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  StyledTextField(
                    controller: dateController,
                    label: 'kharcha.date'.tr(),
                    icon: Icons.calendar_today_rounded,
                    readOnly: true,
                    onTap: () async {
                      final date = await showDatePicker(
                        context: context,
                        initialDate: kharcha?.date ?? DateTime.now(),
                        firstDate: DateTime(2020),
                        lastDate: DateTime.now(),
                      );
                      if (date != null) {
                        dateController.text = DateFormat('yyyy-MM-dd').format(date);
                      }
                    },
                  ),
                  const SizedBox(height: 20),
                  StyledTextField(
                    controller: amountController,
                    label: 'kharcha.amount'.tr(),
                    icon: Icons.currency_rupee_rounded,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  ),
                  const SizedBox(height: 20),
                  Padding(
                    padding: const EdgeInsets.only(left: 4, bottom: 8),
                    child: Text(
                      'kharcha.category'.tr(),
                      style: GoogleFonts.outfit(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Colors.grey.shade600,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        isExpanded: true,
                        value: selectedCategory,
                        items: categories.map((cat) {
                          return DropdownMenuItem(
                            value: cat,
                            child: Text('kharcha.categories.$cat'.tr(), style: GoogleFonts.outfit(fontWeight: FontWeight.w600)),
                          );
                        }).toList(),
                        onChanged: (value) {
                          if (value != null) {
                            setModalState(() => selectedCategory = value);
                          }
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  StyledVoiceField(
                    controller: noteController,
                    label: 'general_kharcha.note_optional'.tr(),
                    icon: Icons.note_rounded,
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _deleteKharcha(GeneralKharcha kharcha) async {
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
      await ApiService.deleteRecord('general_kharcha', kharcha.id!);
      _loadKharcha();
    }
  }

  Future<void> _printReport() async {
    if (kharchaList.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('common.no_data'.tr())),
      );
      return;
    }
    await PrintHelper.printKharchaReport(
      context,
      widget.seasonRecord,
      kharchaList,
      totalKharcha,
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
                        'kharcha.title'.tr(),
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
                    colors: [Color(0xFFE74C3C), Color(0xFFC0392B)],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'kharcha.total_kharcha'.tr().toUpperCase(),
                            style: GoogleFonts.outfit(
                              color: Colors.white.withOpacity(0.6),
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '₹${totalKharcha.toStringAsFixed(2)}',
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
                          Icons.receipt_long_rounded,
                          color: Colors.white,
                          size: 32,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                child: kharchaList.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.receipt_long, size: 64, color: Colors.grey[400]),
                        const SizedBox(height: 16),
                        Text(
                          'kharcha.no_entries'.tr(),
                          style: TextStyle(color: Colors.grey[600], fontSize: 16),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: kharchaList.length,
                    itemBuilder: (context, index) {
                      final kharcha = kharchaList[index];
                      return PremiumCard(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(
                            '₹${kharcha.amount.toStringAsFixed(2)}',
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
                                    DateFormat('dd MMM yyyy').format(kharcha.date),
                                    style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'kharcha.categories.${kharcha.category}'.tr(),
                                style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                              ),
                            ],
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.edit_rounded, color: AppTheme.secondaryColor, size: 20),
                                onPressed: () => _showAddEditSheet(kharcha: kharcha),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent, size: 20),
                                onPressed: () => _deleteKharcha(kharcha),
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
          'kharcha.add_entry'.tr(),
          style: GoogleFonts.outfit(fontWeight: FontWeight.w700, color: Colors.white),
        ),
      ),
    );
  }
}
