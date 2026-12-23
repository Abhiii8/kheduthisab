import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:shimmer/shimmer.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../models/product_sale.dart';
import '../models/season_record.dart';
import '../services/api_service.dart';
import '../utils/app_theme.dart';
import '../utils/print_helper.dart';
import '../widgets/premium_card.dart';
import '../widgets/styled_form_sheet.dart';
import '../widgets/styled_voice_field.dart';
import '../providers/settings_provider.dart';

class ProductSalesScreen extends StatefulWidget {
  final SeasonRecord seasonRecord;

  const ProductSalesScreen({super.key, required this.seasonRecord});

  @override
  State<ProductSalesScreen> createState() => _ProductSalesScreenState();
}

class _ProductSalesScreenState extends State<ProductSalesScreen> {
  List<ProductSale> salesList = [];
  double totalSales = 0;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    // 1. Cache
    final cachedList = await ApiService.getSales(widget.seasonRecord.id!, fromCache: true);
    if (cachedList.isNotEmpty) {
      if (mounted) {
        setState(() {
          salesList = cachedList;
          totalSales = cachedList.fold(0.0, (sum, s) => sum + s.totalAmount);
          isLoading = false;
        });
      }
    } else {
      if (mounted) setState(() => isLoading = true);
    }

    // 2. Network
    final list = await ApiService.getSales(widget.seasonRecord.id!, fromCache: false);
    if (mounted) {
      setState(() {
        salesList = list;
        totalSales = list.fold(0.0, (sum, s) => sum + s.totalAmount);
        isLoading = false;
      });
    }
  }

  Future<void> _printReport() async {
    await PrintHelper.printProductSalesReport(
      context,
      widget.seasonRecord,
      salesList,
      totalSales,
    );
  }

  Future<void> _showAddEditSheet({ProductSale? sale}) async {
    final settings = Provider.of<SettingsProvider>(context, listen: false);
    
    final dateController = TextEditingController(
      text: sale != null
          ? DateFormat('yyyy-MM-dd').format(sale.saleDate)
          : DateFormat('yyyy-MM-dd').format(DateTime.now()),
    );
    final productNameController = TextEditingController(text: sale?.productName ?? '');
    final quantityController = TextEditingController(
      text: sale != null 
          ? (sale.unit == 'kg' ? (sale.quantity * settings.kgPerMann).toStringAsFixed(2) : sale.quantity.toStringAsFixed(2))
          : ''
    );
    final priceController = TextEditingController(text: sale?.pricePerMann.toString() ?? '');
    final totalAmountController = TextEditingController(text: sale?.totalAmount.toString() ?? '');
    final buyerController = TextEditingController(text: sale?.buyerName ?? '');
    final noteController = TextEditingController(text: sale?.note ?? '');

    String selectedUnit = sale?.unit ?? settings.defaultUnit;
    bool isLumpsum = sale?.isLumpsum ?? false;
    bool isSaving = false;

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => StyledFormSheet(
          title: sale == null ? 'product_sales.add_sale'.tr() : 'product_sales.edit'.tr(),
          actions: [
            ElevatedButton(
              onPressed: isSaving ? null : () async {
                if (dateController.text.isEmpty || productNameController.text.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('common.required'.tr())),
                  );
                  return;
                }

                if (isLumpsum && totalAmountController.text.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('product_sales.enter_total'.tr())),
                  );
                  return;
                }

                if (!isLumpsum && (quantityController.text.isEmpty || priceController.text.isEmpty)) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('product_sales.enter_quantity_price'.tr())),
                  );
                  return;
                }

                setModalState(() => isSaving = true);

                final quantity = double.tryParse(quantityController.text) ?? 0;
                final price = double.tryParse(priceController.text) ?? 0;
                final totalAmount = double.tryParse(totalAmountController.text) ?? 0;
                
                double storedQuantity = selectedUnit == 'kg' 
                    ? (quantity / settings.kgPerMann) 
                    : quantity;

                final saleEntry = ProductSale(
                  id: sale?.id,
                  seasonRecordId: widget.seasonRecord.id!,
                  saleDate: DateFormat('yyyy-MM-dd').parse(dateController.text),
                  productName: productNameController.text.trim(),
                  quantity: isLumpsum ? 0 : storedQuantity,
                  pricePerMann: isLumpsum ? 0 : price,
                  totalAmount: isLumpsum ? totalAmount : (storedQuantity * price),
                  buyerName: buyerController.text.isEmpty ? null : buyerController.text.trim(),
                  note: noteController.text.isEmpty ? null : noteController.text,
                  unit: selectedUnit,
                  isLumpsum: isLumpsum,
                );

                if (saleEntry.id == null) {
                  await ApiService.saveSale(saleEntry);
                } else {
                  await ApiService.saveSale(saleEntry);
                }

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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              StyledTextField(
                controller: dateController,
                label: 'product_sales.sale_date'.tr(),
                icon: Icons.calendar_today_rounded,
                readOnly: true,
                onTap: () async {
                  final date = await showDatePicker(
                    context: context,
                    initialDate: sale?.saleDate ?? DateTime.now(),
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
                controller: productNameController,
                label: 'product_sales.product_name'.tr(),
                icon: Icons.inventory_2_rounded,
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
                  controller: totalAmountController,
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
                  controller: priceController,
                  label: 'product_sales.price_per_mann'.tr(),
                  icon: Icons.currency_rupee_rounded,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                ),
              ],
              const SizedBox(height: 20),
              StyledTextField(
                controller: buyerController,
                label: 'product_sales.buyer_name'.tr(),
                icon: Icons.person_rounded,
              ),
              const SizedBox(height: 20),
              StyledVoiceField(
                controller: noteController,
                label: 'product_sales.note'.tr(),
                icon: Icons.notes_rounded,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _deleteSale(ProductSale sale) async {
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
      await ApiService.deleteRecord('product_sales', sale.id!);
      _loadData();
    }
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
                        'product_sales.title'.tr(),
                        style: GoogleFonts.outfit(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    if (salesList.isNotEmpty)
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
                // Total Card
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
                            'product_sales.total_sales'.tr().toUpperCase(),
                            style: GoogleFonts.outfit(
                              color: Colors.white.withOpacity(0.6),
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '₹${totalSales.toStringAsFixed(2)}',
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
                          Icons.shopping_cart_rounded,
                          color: Colors.white,
                          size: 32,
                        ),
                      ),
                    ],
                  ),
                ),
                // List
                Expanded(
                  child: salesList.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.shopping_cart_outlined, size: 64, color: Colors.grey[400]),
                                const SizedBox(height: 16),
                                Text(
                                  'product_sales.no_sales'.tr(),
                                  style: TextStyle(color: Colors.grey[600], fontSize: 16),
                                ),
                              ],
                            ),
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            itemCount: salesList.length,
                            itemBuilder: (context, index) {
                              final sale = salesList[index];
                              return PremiumCard(
                                margin: const EdgeInsets.only(bottom: 12),
                                child: ListTile(
                                  contentPadding: EdgeInsets.zero,
                                  title: Text(
                                    sale.productName,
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
                                      Text(
                                        '${DateFormat('dd MMM yyyy').format(sale.saleDate)} • ${sale.isLumpsum ? 'common.lumpsum'.tr() : (sale.unit == 'kg' ? (sale.quantity * Provider.of<SettingsProvider>(context, listen: false).kgPerMann).toStringAsFixed(2) + ' ' + 'common.kg'.tr() : sale.quantity.toStringAsFixed(2) + ' ' + 'common.mann'.tr())}',
                                        style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '₹${sale.totalAmount.toStringAsFixed(2)}',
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
                                        onPressed: () => _showAddEditSheet(sale: sale),
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent, size: 20),
                                        onPressed: () => _deleteSale(sale),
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
          'product_sales.add_sale'.tr(),
          style: GoogleFonts.outfit(fontWeight: FontWeight.w700, color: Colors.white),
        ),
      ),
    );
  }
}
