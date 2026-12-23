import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shimmer/shimmer.dart';
import 'package:provider/provider.dart';
import '../models/anaj_upad.dart';
import '../models/season_record.dart';
import '../services/api_service.dart';
import '../utils/app_theme.dart';
import '../widgets/premium_card.dart';
import '../widgets/styled_form_sheet.dart';
import '../providers/settings_provider.dart';
import '../utils/print_helper.dart';

class AnajUpadScreen extends StatefulWidget {
  final SeasonRecord seasonRecord;

  const AnajUpadScreen({super.key, required this.seasonRecord});

  @override
  State<AnajUpadScreen> createState() => _AnajUpadScreenState();
}

class _AnajUpadScreenState extends State<AnajUpadScreen> {
  List<AnajUpad> anajList = [];
  bool isLoading = true;
  double totalAnajIncome = 0;

  @override
  void initState() {
    super.initState();
    _loadAnajUpad();
  }

  Future<void> _loadAnajUpad() async {
    // 1. Cache
    final cachedList = await ApiService.getAnaj(widget.seasonRecord.id!, fromCache: true);
    if (cachedList.isNotEmpty) {
      if (mounted) {
        setState(() {
          anajList = cachedList;
          totalAnajIncome = cachedList.fold(0.0, (sum, a) => sum + a.totalIncome);
          isLoading = false;
        });
      }
    } else {
      if (mounted) setState(() => isLoading = true);
    }

    // 2. Network
    final list = await ApiService.getAnaj(widget.seasonRecord.id!, fromCache: false);
    if (mounted) {
      setState(() {
        anajList = list;
        totalAnajIncome = list.fold(0.0, (sum, a) => sum + a.totalIncome);
        isLoading = false;
      });
    }
  }

  Future<void> _showAddEditSheet({AnajUpad? anaj}) async {
    final settings = Provider.of<SettingsProvider>(context, listen: false);
    
    final cropNameController = TextEditingController(text: anaj?.cropName ?? '');
    final quantityController = TextEditingController(
      text: anaj != null 
          ? (anaj.unit == 'kg' ? (anaj.productionMann * settings.kgPerMann).toStringAsFixed(2) : anaj.productionMann.toStringAsFixed(2))
          : ''
    );
    final pricePerMannController = TextEditingController(text: anaj?.pricePerMann.toString() ?? '');
    final totalIncomeController = TextEditingController(text: anaj?.totalIncome.toString() ?? '');
    
    String selectedUnit = anaj?.unit ?? settings.defaultUnit;
    bool isLumpsum = anaj?.isLumpsum ?? false;
    bool isSaving = false;

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => StyledFormSheet(
          title: anaj == null ? 'anaj.add_entry'.tr() : 'anaj.edit'.tr(),
          actions: [
            ElevatedButton(
              onPressed: isSaving ? null : () async {
                if (cropNameController.text.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('common.required'.tr())),
                  );
                  return;
                }

                if (isLumpsum && totalIncomeController.text.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('anaj.enter_total'.tr())),
                  );
                  return;
                }

                if (!isLumpsum && (quantityController.text.isEmpty || pricePerMannController.text.isEmpty)) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('anaj.enter_quantity_price'.tr())),
                  );
                  return;
                }

                setModalState(() => isSaving = true);

                final quantity = double.tryParse(quantityController.text) ?? 0;
                final pricePerMann = double.tryParse(pricePerMannController.text) ?? 0;
                final totalIncome = double.tryParse(totalIncomeController.text) ?? 0;
                
                // Convert to Mann for storage if unit is KG
                double productionMann = selectedUnit == 'kg' 
                    ? (quantity / settings.kgPerMann) 
                    : quantity;

                final anajEntry = AnajUpad(
                  id: anaj?.id,
                  seasonRecordId: widget.seasonRecord.id!,
                  cropName: cropNameController.text.trim(),
                  productionMann: isLumpsum ? 0 : productionMann,
                  pricePerMann: isLumpsum ? 0 : pricePerMann,
                  totalIncome: isLumpsum ? totalIncome : (productionMann * pricePerMann),
                  unit: selectedUnit,
                  isLabourWithdrawal: true, // Always deduct from labor
                  isLumpsum: isLumpsum,
                );

                if (anajEntry.id == null) {
                  await ApiService.saveAnaj(anajEntry);
                } else {
                  await ApiService.saveAnaj(anajEntry);
                }

                if (mounted) {
                  setModalState(() => isSaving = false);
                  Navigator.pop(context);
                  _loadAnajUpad();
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
                : Text('anaj.save'.tr(), style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
            ),
          ],
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Predefined Crop Chips
              SizedBox(
                height: 40,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: ['peanut', 'wheat', 'cotton', 'potato', 'watermelon', 'tobacco', 'millet', 'castor'].map((cropKey) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ActionChip(
                        label: Text('crops.$cropKey'.tr(), style: GoogleFonts.outfit(fontSize: 12)),
                        backgroundColor: AppTheme.primaryColor.withValues(alpha: 0.1),
                        side: BorderSide.none,
                        onPressed: () {
                          setModalState(() {
                            cropNameController.text = 'crops.$cropKey'.tr();
                          });
                        },
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 12),
              StyledTextField(
                controller: cropNameController,
                label: 'anaj.crop_name'.tr(),
                icon: Icons.eco_rounded,
              ),
              const SizedBox(height: 20),
              StyledToggleButton(
                label: 'common.entry_type'.tr(),
                value: isLumpsum,
                onChanged: (val) => setModalState(() => isLumpsum = val),
                falseLabel: 'common.calculation'.tr(),
                trueLabel: 'common.lumpsum'.tr(),
              ),
              const SizedBox(height: 20),
              if (isLumpsum)
                StyledTextField(
                  controller: totalIncomeController,
                  label: 'common.total_amount'.tr(),
                  icon: Icons.payments_rounded,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                )
              else ...[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 2,
                      child: StyledTextField(
                        controller: quantityController,
                        label: selectedUnit == 'kg' ? '${"common.quantity".tr()} (${"common.kg".tr()})' : '${"common.quantity".tr()} (${"common.mann".tr()})',
                        icon: Icons.scale_rounded,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        onChanged: (_) => setModalState(() {}),
                        helperText: selectedUnit == 'kg' 
                            ? '${(double.tryParse(quantityController.text) ?? 0) / settings.kgPerMann} ${"common.mann".tr()}' 
                            : '${(double.tryParse(quantityController.text) ?? 0) * settings.kgPerMann} ${"common.kg".tr()}',
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 1,
                      child: StyledToggleButton(
                        label: 'common.unit'.tr(),
                        value: selectedUnit == 'kg',
                        onChanged: (isKg) => setModalState(() => selectedUnit = isKg ? 'kg' : 'mann'),
                        falseLabel: 'common.mann'.tr(),
                        trueLabel: 'common.kg'.tr(),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                StyledTextField(
                  controller: pricePerMannController,
                  label: 'anaj.price_per_mann'.tr(),
                  icon: Icons.currency_rupee_rounded,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _deleteAnajUpad(AnajUpad anaj) async {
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
      await ApiService.deleteRecord('anaj_upad', anaj.id!);
      _loadAnajUpad();
    }
  }

  Future<void> _printReport() async {
    if (anajList.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('common.no_data'.tr())),
      );
      return;
    }
    await PrintHelper.printAnajReport(
      context,
      widget.seasonRecord,
      anajList,
      totalAnajIncome,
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
                        'anaj.title'.tr(),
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
              // Total Card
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
                            'anaj.total_anaj_income'.tr().toUpperCase(),
                            style: GoogleFonts.outfit(
                              color: Colors.white.withOpacity(0.6),
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '₹${totalAnajIncome.toStringAsFixed(2)}',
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
                          Icons.agriculture_rounded,
                          color: Colors.white,
                          size: 32,
                        ),
                      ),
                    ],
                  ),
                ),
                // List
                Expanded(
                child: anajList.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.agriculture, size: 64, color: Colors.grey[400]),
                        const SizedBox(height: 16),
                        Text(
                          'anaj.no_entries'.tr(),
                          style: TextStyle(color: Colors.grey[600], fontSize: 16),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: anajList.length,
                    itemBuilder: (context, index) {
                      final anaj = anajList[index];
                      return PremiumCard(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Row(
                            children: [
                              Text(
                                anaj.cropName,
                                style: GoogleFonts.outfit(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.primaryColor,
                                ),
                              ),
                            ],
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 4),
                              Text(
                                anaj.isLumpsum 
                                    ? 'common.lumpsum'.tr()
                                    : '${anaj.unit == 'kg' ? (anaj.productionMann * Provider.of<SettingsProvider>(context, listen: false).kgPerMann).toStringAsFixed(2) + ' ' + 'common.kg'.tr() : anaj.productionMann.toStringAsFixed(2) + ' ' + 'common.mann'.tr()} × ₹${anaj.pricePerMann.toStringAsFixed(2)}',
                                style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${'anaj.total_income'.tr()}: ₹${anaj.totalIncome.toStringAsFixed(2)}',
                                style: GoogleFonts.outfit(
                                  fontWeight: FontWeight.w700,
                                  color: AppTheme.secondaryColor,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.edit_rounded, color: AppTheme.secondaryColor, size: 20),
                                onPressed: () => _showAddEditSheet(anaj: anaj),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent, size: 20),
                                onPressed: () => _deleteAnajUpad(anaj),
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
          'anaj.add_entry'.tr(),
          style: GoogleFonts.outfit(fontWeight: FontWeight.w700, color: Colors.white),
        ),
      ),
    );
  }
}
