import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:shimmer/shimmer.dart';
import 'package:intl/intl.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/rokad.dart';
import '../models/season_record.dart';
import '../services/api_service.dart';
import '../utils/app_theme.dart';
import '../widgets/premium_card.dart';
import '../widgets/styled_form_sheet.dart';
import '../widgets/styled_voice_field.dart';
import '../utils/print_helper.dart';

class RokadScreen extends StatefulWidget {
  final SeasonRecord seasonRecord;

  const RokadScreen({super.key, required this.seasonRecord});

  @override
  State<RokadScreen> createState() => _RokadScreenState();
}

class _RokadScreenState extends State<RokadScreen> {
  List<Rokad> rokadList = [];
  double totalRokad = 0;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    if (widget.seasonRecord.id != null) {
      // 1. Cache
      final cachedList = await ApiService.getRokad(widget.seasonRecord.id!, fromCache: true);
      if (cachedList.isNotEmpty) {
        if (mounted) {
          setState(() {
            rokadList = cachedList;
            totalRokad = cachedList.fold(0.0, (sum, r) => sum + r.amount);
            isLoading = false;
          });
        }
      } else {
        if (mounted) setState(() => isLoading = true);
      }

      // 2. Network
      final list = await ApiService.getRokad(widget.seasonRecord.id!, fromCache: false);
      if (mounted) {
        setState(() {
          rokadList = list;
          totalRokad = list.fold(0.0, (sum, r) => sum + r.amount);
          isLoading = false;
        });
      }
    }
  }

  Future<void> _showAddEditSheet({Rokad? rokad}) async {
    final dateController = TextEditingController(
      text: rokad != null ? DateFormat('yyyy-MM-dd').format(rokad.date) : DateFormat('yyyy-MM-dd').format(DateTime.now()),
    );
    final amountController = TextEditingController(text: rokad?.amount.toString() ?? '');
    final noteController = TextEditingController(text: rokad?.note ?? '');
    bool isSaving = false;

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return StyledFormSheet(
              title: rokad == null ? 'rokad.add_entry'.tr() : 'rokad.edit'.tr(),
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

                    final rokadEntry = Rokad(
                      id: rokad?.id,
                      seasonRecordId: widget.seasonRecord.id!,
                      date: DateFormat('yyyy-MM-dd').parse(dateController.text),
                      amount: double.tryParse(amountController.text) ?? 0,
                      note: noteController.text.isEmpty ? null : noteController.text,
                    );

                    await ApiService.saveRokad(rokadEntry);

                    if (mounted) {
                      setModalState(() => isSaving = false);
                      Navigator.pop(context);
                      _loadData();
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
                    label: 'rokad.date'.tr(),
                    icon: Icons.calendar_today_rounded,
                    readOnly: true,
                    onTap: () async {
                      final date = await showDatePicker(
                        context: context,
                        initialDate: rokad?.date ?? DateTime.now(),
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
                    label: 'rokad.amount'.tr(),
                    icon: Icons.currency_rupee_rounded,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  ),
                  const SizedBox(height: 20),
                  StyledVoiceField(
                    controller: noteController,
                    label: 'rokad.note'.tr(),
                    icon: Icons.notes_rounded,
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _deleteRokad(Rokad rokad) async {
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
      await ApiService.deleteRecord('rokad', rokad.id!);
      _loadData();
    }
  }

  Future<void> _printReport() async {
    if (rokadList.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('common.no_data'.tr())),
      );
      return;
    }
    await PrintHelper.printRokadReport(
      context,
      widget.seasonRecord,
      rokadList,
      totalRokad,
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
                        'rokad.title'.tr(),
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
                    colors: [AppTheme.primaryColor, AppTheme.secondaryColor],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'rokad.total_rokad'.tr().toUpperCase(),
                            style: GoogleFonts.outfit(
                              color: Colors.white.withOpacity(0.6),
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '₹${totalRokad.toStringAsFixed(2)}',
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
                          Icons.account_balance_wallet_rounded,
                          color: Colors.white,
                          size: 32,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: rokadList.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.account_balance_wallet_outlined, size: 64, color: Colors.grey[400]),
                                const SizedBox(height: 16),
                                Text(
                                  'rokad.no_entries'.tr(),
                                  style: TextStyle(color: Colors.grey[600], fontSize: 16),
                                ),
                              ],
                            ),
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            itemCount: rokadList.length,
                            itemBuilder: (context, index) {
                              final rokad = rokadList[index];
                              return PremiumCard(
                                margin: const EdgeInsets.only(bottom: 12),
                                child: ListTile(
                                  contentPadding: EdgeInsets.zero,
                                  title: Text(
                                    '₹${rokad.amount.toStringAsFixed(2)}',
                                    style: GoogleFonts.outfit(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: AppTheme.primaryColor,
                                    ),
                                  ),
                                  subtitle: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        DateFormat('dd MMM yyyy').format(rokad.date),
                                        style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                                      ),
                                      if (rokad.note != null && rokad.note!.isNotEmpty) ...[
                                        const SizedBox(height: 4),
                                        Text(
                                          rokad.note!,
                                          style: TextStyle(color: Colors.grey.shade800, fontSize: 13, fontStyle: FontStyle.italic),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ],
                                    ],
                                  ),
                                  trailing: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton(
                                        icon: const Icon(Icons.edit_rounded, color: AppTheme.secondaryColor, size: 20),
                                        onPressed: () => _showAddEditSheet(rokad: rokad),
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent, size: 20),
                                        onPressed: () => _deleteRokad(rokad),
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
          'rokad.add_entry'.tr(),
          style: GoogleFonts.outfit(fontWeight: FontWeight.w700, color: Colors.white),
        ),
      ),
    );
  }
}
