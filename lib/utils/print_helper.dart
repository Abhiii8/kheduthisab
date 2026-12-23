import 'dart:math';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:easy_localization/easy_localization.dart';
import '../models/season_record.dart';
import '../models/rokad.dart';
import '../models/majoor_upad.dart';
import '../models/anaj_upad.dart';
import '../models/general_kharcha.dart';
import '../models/product_sale.dart';

class _LedgerEntry {
  final String particulars;
  final double amount;
  final bool isCredit;
  final DateTime? date;
  final String? vchNo;
  final String? type;
  final List<String>? subDetails;

  _LedgerEntry(
    this.particulars, 
    this.amount, {
    required this.isCredit, 
    this.date, 
    this.vchNo, 
    this.type, 
    this.subDetails,
  });
}

class PrintHelper {
  static Future<pw.Font> _getGujaratiFont() async {
    return await PdfGoogleFonts.notoSansGujaratiRegular();
  }

  static Future<pw.Font> _getGujaratiFontBold() async {
    return await PdfGoogleFonts.notoSansGujaratiBold();
  }

  static Future<void> printDashboardReport(
    BuildContext context,
    String title,
    double totalAnajIncome,
    double totalProductSales,
    double totalRokad,
    double totalMajoorUpad,
    double totalGeneralKharcha,
  ) async {
    final font = await _getGujaratiFont();
    final fontBold = await _getGujaratiFontBold();
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Center(
                child: pw.Text(
                  'KHEDUT HISAB DASHBOARD REPORT',
                  style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 18),
                ),
              ),
              pw.SizedBox(height: 10),
              pw.Center(
                child: pw.Text(
                  title,
                  style: pw.TextStyle(font: fontBold, fontSize: 14),
                ),
              ),
              pw.SizedBox(height: 30),
              pw.Table(
                border: pw.TableBorder.all(color: PdfColors.grey300, width: 1),
                children: [
                  pw.TableRow(
                    decoration: const pw.BoxDecoration(color: PdfColors.grey200),
                    children: [
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8),
                        child: pw.Text('Particulars', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 12)),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8),
                        child: pw.Text('Amount (Rs.)', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 12), textAlign: pw.TextAlign.right),
                      ),
                    ],
                  ),
                  _buildDashboardRow('dashboard.total_anaj_income'.tr(), totalAnajIncome, font),
                  _buildDashboardRow('dashboard.total_product_sales'.tr(), totalProductSales, font),
                  _buildDashboardRow('dashboard.total_rokad'.tr(), totalRokad, font),
                  _buildDashboardRow('dashboard.total_majoor_upad'.tr(), totalMajoorUpad, font),
                  _buildDashboardRow('dashboard.total_expenses'.tr(), totalGeneralKharcha, font),
                ],
              ),
              pw.SizedBox(height: 40),
              pw.Align(
                alignment: pw.Alignment.centerRight,
                child: pw.Text(
                  'Generated on: ${DateFormat('dd-MM-yyyy HH:mm').format(DateTime.now())}',
                  style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey700),
                ),
              ),
            ],
          );
        },
      ),
    );

    await Printing.layoutPdf(onLayout: (PdfPageFormat format) async => pdf.save());
  }

  static pw.TableRow _buildDashboardRow(String label, double amount, pw.Font font) {
    return pw.TableRow(
      children: [
        pw.Padding(
          padding: const pw.EdgeInsets.all(8),
          child: pw.Text(label, style: pw.TextStyle(font: font, fontSize: 12)),
        ),
        pw.Padding(
          padding: const pw.EdgeInsets.all(8),
          child: pw.Text(NumberFormat('#,##,###.00').format(amount), style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 12), textAlign: pw.TextAlign.right),
        ),
      ],
    );
  }

  static Future<void> printRokadReport(
    BuildContext context,
    SeasonRecord seasonRecord,
    List<Rokad> rokadList,
    double totalRokad,
  ) async {
    final font = await _getGujaratiFont();
    final fontBold = await _getGujaratiFontBold();
    final pdf = pw.Document();

    final List<_LedgerEntry> entries = [];
    int idx = 1;
    for (var r in rokadList) {
      entries.add(_LedgerEntry(
        'dashboard.rokad_entry'.tr(), 
        r.amount, 
        isCredit: false, 
        date: r.date,
        type: 'Payment',
        vchNo: 'R/${idx++}',
        subDetails: r.note != null ? [r.note!] : null,
      ));
    }

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(30),
        theme: pw.ThemeData.withFont(base: font, bold: fontBold),
        build: (pw.Context context) {
          return [
            _buildTallyHeader('rokad.title'.tr(), seasonRecord),
            pw.SizedBox(height: 20),
            _buildTallyLedgerTable(entries, 'rokad.title'.tr(), -totalRokad, accountName: 'rokad.title'.tr(), year: seasonRecord.year.toString()),
            pw.SizedBox(height: 40),
            _buildTallyFooter(),
          ];
        },
      ),
    );

    await Printing.layoutPdf(onLayout: (PdfPageFormat format) async => pdf.save());
  }

  static Future<void> printMajoorReport(
    BuildContext context,
    SeasonRecord seasonRecord,
    List<MajoorUpad> majoorList,
    double totalMajoorUpad,
  ) async {
    final font = await _getGujaratiFont();
    final fontBold = await _getGujaratiFontBold();
    final pdf = pw.Document();

    final List<_LedgerEntry> entries = [];
    int idx = 1;
    for (var m in majoorList) {
      entries.add(_LedgerEntry(
        'dashboard.majoor_upad'.tr(), 
        m.total, 
        isCredit: false, 
        date: m.date,
        type: 'Payment',
        vchNo: 'M/${idx++}',
        subDetails: m.note != null ? [m.note!] : (m.isLumpsum ? null : ['Count: ${m.labourCount}', 'Per Day: Rs. ${m.perDayAmount}']),
      ));
    }

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(30),
        theme: pw.ThemeData.withFont(base: font, bold: fontBold),
        build: (pw.Context context) {
          return [
            _buildTallyHeader('majoor.title'.tr(), seasonRecord),
            pw.SizedBox(height: 20),
            _buildTallyLedgerTable(entries, 'majoor.title'.tr(), -totalMajoorUpad, accountName: 'majoor.title'.tr(), year: seasonRecord.year.toString()),
            pw.SizedBox(height: 40),
            _buildTallyFooter(),
          ];
        },
      ),
    );

    await Printing.layoutPdf(onLayout: (PdfPageFormat format) async => pdf.save());
  }

  static Future<void> printAnajReport(
    BuildContext context,
    SeasonRecord seasonRecord,
    List<AnajUpad> anajList,
    double totalAnajIncome,
  ) async {
    final font = await _getGujaratiFont();
    final fontBold = await _getGujaratiFontBold();
    final pdf = pw.Document();

    final List<_LedgerEntry> entries = [];
    int idx = 1;
    for (var a in anajList) {
      entries.add(_LedgerEntry(
        a.cropName,
        a.totalIncome, 
        isCredit: true,
        date: null,
        type: 'Grain',
        vchNo: 'G/${idx++}',
        subDetails: [
          'Qty: ${a.productionMann} ${a.unit.toUpperCase()}',
          'Price: Rs. ${a.pricePerMann} / ${a.unit.toUpperCase()}'
        ],
      ));
    }

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(30),
        theme: pw.ThemeData.withFont(base: font, bold: fontBold),
        build: (pw.Context context) {
          return [
            _buildTallyHeader('anaj.title'.tr(), seasonRecord),
            pw.SizedBox(height: 20),
            _buildTallyLedgerTable(entries, 'anaj.title'.tr(), totalAnajIncome, accountName: 'anaj.title'.tr(), year: seasonRecord.year.toString()),
            pw.SizedBox(height: 40),
            _buildTallyFooter(),
          ];
        },
      ),
    );

    await Printing.layoutPdf(onLayout: (PdfPageFormat format) async => pdf.save());
  }

  static Future<void> printKharchaReport(
    BuildContext context,
    SeasonRecord seasonRecord,
    List<GeneralKharcha> kharchaList,
    double totalKharcha,
  ) async {
    final font = await _getGujaratiFont();
    final fontBold = await _getGujaratiFontBold();
    final pdf = pw.Document();

    final List<_LedgerEntry> entries = [];
    int idx = 1;
    for (var k in kharchaList) {
      entries.add(_LedgerEntry(
        'kharcha.categories.${k.category}'.tr(), 
        k.amount, 
        isCredit: false, 
        date: k.date,
        type: 'Expense',
        vchNo: 'E/${idx++}',
        subDetails: k.note != null ? [k.note!] : null,
      ));
    }

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(30),
        theme: pw.ThemeData.withFont(base: font, bold: fontBold),
        build: (pw.Context context) {
          return [
            _buildTallyHeader('kharcha.title'.tr(), seasonRecord),
            pw.SizedBox(height: 20),
            _buildTallyLedgerTable(entries, 'kharcha.title'.tr(), -totalKharcha, accountName: 'kharcha.title'.tr(), year: seasonRecord.year.toString()),
            pw.SizedBox(height: 40),
            _buildTallyFooter(),
          ];
        },
      ),
    );

    await Printing.layoutPdf(onLayout: (PdfPageFormat format) async => pdf.save());
  }

  static Future<void> printFinalHisabReport(
    BuildContext context,
    SeasonRecord seasonRecord,
    List<Rokad> rokadList,
    List<MajoorUpad> majoorList,
    List<AnajUpad> anajList,
    List<GeneralKharcha> kharchaList,
    double labourShare,
    double labourNet,
    double ownerShare,
    double ownerNet,
    double totalLabourGrainWithdrawal, {
    String? dateRange,
  }) async {
    final font = await _getGujaratiFont();
    final fontBold = await _getGujaratiFontBold();

    final pdf = pw.Document();

    // Prepare Labour Ledger Entries
    final List<_LedgerEntry> labourEntries = [];
    labourEntries.add(_LedgerEntry(
      'hisab.labour_gross_share'.tr(), 
      labourShare, 
      isCredit: true,
      type: 'Share',
      vchNo: 'S/${seasonRecord.year.toString().substring(2)}',
    ));
    
    int idx = 1;
    for (var r in rokadList) {
      labourEntries.add(_LedgerEntry(
        'dashboard.rokad_entry'.tr(), 
        r.amount, 
        isCredit: false, 
        date: r.date,
        type: 'Payment',
        vchNo: 'R/${idx++}',
        subDetails: r.note != null ? [r.note!] : null,
      ));
    }
    idx = 1;
    if (seasonRecord.cropType != 'potato') {
      for (var m in majoorList) {
        labourEntries.add(_LedgerEntry(
          'dashboard.majoor_upad'.tr(), 
          m.total, 
          isCredit: false, 
          date: m.date,
          type: 'Payment',
          vchNo: 'M/${idx++}',
          subDetails: m.note != null ? [m.note!] : null,
        ));
      }
    }
    idx = 1;
    for (var a in anajList) {
      labourEntries.add(_LedgerEntry(
        a.cropName,
        a.totalIncome, 
        isCredit: false,
        type: 'Grain',
        vchNo: 'G/${idx++}',
        subDetails: [
          'Qty: ${a.productionMann} ${a.unit.toUpperCase()}',
          'Price: Rs. ${a.pricePerMann} / ${a.unit.toUpperCase()}'
        ],
      ));
    }
    
    // Sort labour entries
    labourEntries.sort((a, b) {
      if (a.date == null && b.date == null) return 0;
      if (a.date == null) return -1;
      if (b.date == null) return 1;
      return a.date!.compareTo(b.date!);
    });

    // Prepare Owner Ledger Entries
    final List<_LedgerEntry> ownerEntries = [];
    ownerEntries.add(_LedgerEntry(
      'hisab.owner_gross_share'.tr(), 
      ownerShare, 
      isCredit: true,
      type: 'Share',
      vchNo: 'S/${seasonRecord.year.toString().substring(2)}',
    ));
    
    idx = 1;
    for (var k in kharchaList) {
      ownerEntries.add(_LedgerEntry(
        'kharcha.categories.${k.category}'.tr(), 
        k.amount, 
        isCredit: false, 
        date: k.date,
        type: 'Expense',
        vchNo: 'E/${idx++}',
        subDetails: k.note != null ? [k.note!] : null,
      ));
    }

    if (seasonRecord.cropType == 'potato') {
      idx = 1;
      for (var m in majoorList) {
        ownerEntries.add(_LedgerEntry(
          'dashboard.majoor_upad'.tr(), 
          m.total, 
          isCredit: false, 
          date: m.date,
          type: 'Expense',
          vchNo: 'M/${idx++}',
          subDetails: m.note != null ? [m.note!] : null,
        ));
      }
    }
    
    // Sort owner entries
    ownerEntries.sort((a, b) {
      if (a.date == null && b.date == null) return 0;
      if (a.date == null) return -1;
      if (b.date == null) return 1;
      return a.date!.compareTo(b.date!);
    });

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(30),
        theme: pw.ThemeData.withFont(base: font, bold: fontBold),
        header: (pw.Context context) => _buildTallyHeader('app_title'.tr(), seasonRecord, dateRange),
        build: (pw.Context context) {
          return [
            pw.SizedBox(height: 20),
            _buildTallyLedgerTable(
              labourEntries,
              'hisab.labour_statement'.tr(),
              labourNet,
              accountName: seasonRecord.labourName,
              dateRange: dateRange,
              year: seasonRecord.year.toString(),
            ),
            pw.Spacer(),
            _buildTallyFooter(),
          ];
        },
      ),
    );

    // Page 2: Owner Statement
    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(30),
        theme: pw.ThemeData.withFont(base: font, bold: fontBold),
        header: (pw.Context context) => _buildTallyHeader('app_title'.tr(), seasonRecord, dateRange),
        build: (pw.Context context) {
          return [
            pw.SizedBox(height: 20),
            _buildTallyLedgerTable(
              ownerEntries,
              'hisab.owner_statement'.tr(),
              ownerNet,
              accountName: 'hisab.owner'.tr(),
              dateRange: dateRange,
              year: seasonRecord.year.toString(),
            ),
            pw.SizedBox(height: 30),
            _buildTallySummary(labourNet, ownerNet),
            pw.Spacer(),
            _buildTallyFooter(),
          ];
        },
      ),
    );

    await Printing.layoutPdf(onLayout: (PdfPageFormat format) async => pdf.save());
  }


  static pw.Widget _buildHeader(String title, SeasonRecord seasonRecord) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(20),
      decoration: const pw.BoxDecoration(
        color: PdfColors.green900,
        borderRadius: pw.BorderRadius.all(pw.Radius.circular(8)),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            'app_title'.tr(),
            style: pw.TextStyle(
              fontSize: 24,
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.white,
            ),
          ),
          pw.SizedBox(height: 8),
          pw.Text(
            title,
            style: const pw.TextStyle(
              fontSize: 18,
              color: PdfColors.white,
            ),
          ),
          pw.SizedBox(height: 12),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text(
                '${'dashboard.year'.tr()}: ${seasonRecord.year}',
                style: const pw.TextStyle(color: PdfColors.white),
              ),
              pw.Text(
                '${'dashboard.season'.tr()}: ${'seasons.${seasonRecord.season}'.tr()}',
                style: const pw.TextStyle(color: PdfColors.white),
              ),
              pw.Text(
                '${'dashboard.labour'.tr()}: ${seasonRecord.labourName}',
                style: const pw.TextStyle(color: PdfColors.white),
              ),
            ],
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildSummaryCard(String title, double amount) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(16),
      decoration: const pw.BoxDecoration(
        color: PdfColors.grey200,
        borderRadius: pw.BorderRadius.all(pw.Radius.circular(8)),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(
            title,
            style: pw.TextStyle(
              fontSize: 16,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
          pw.Text(
            'Rs.${amount.toStringAsFixed(2)}',
            style: pw.TextStyle(
              fontSize: 20,
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.green900,
            ),
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildRokadTable(List<Rokad> rokadList) {
    return pw.Table(
      border: pw.TableBorder.all(color: PdfColors.grey400),
      children: [
        pw.TableRow(
          decoration: const pw.BoxDecoration(color: PdfColors.grey300),
          children: [
            _buildTableCell('rokad.date'.tr(), isHeader: true),
            _buildTableCell('rokad.amount'.tr(), isHeader: true),
            _buildTableCell('rokad.note'.tr(), isHeader: true),
          ],
        ),
        ...rokadList.map((rokad) => pw.TableRow(
              children: [
                _buildTableCell(DateFormat('dd MMM yyyy').format(rokad.date)),
                _buildTableCell('â‚¹${rokad.amount.toStringAsFixed(2)}'),
                _buildTableCell(rokad.note ?? '-'),
              ],
            )),
      ],
    );
  }

  static pw.Widget _buildMajoorTable(List<MajoorUpad> majoorList) {
    return pw.Table(
      border: pw.TableBorder.all(color: PdfColors.grey400),
      children: [
        pw.TableRow(
          decoration: const pw.BoxDecoration(color: PdfColors.grey300),
          children: [
            _buildTableCell('majoor.date'.tr(), isHeader: true),
            _buildTableCell('majoor.labour_count'.tr(), isHeader: true),
            _buildTableCell('majoor.per_day_amount'.tr(), isHeader: true),
            _buildTableCell('majoor.total'.tr(), isHeader: true),
            _buildTableCell('majoor.note'.tr(), isHeader: true),
          ],
        ),
        ...majoorList.map((majoor) => pw.TableRow(
              children: [
                _buildTableCell(DateFormat('dd MMM yyyy').format(majoor.date)),
                _buildTableCell(majoor.isLumpsum ? '-' : majoor.labourCount.toString()),
                _buildTableCell(majoor.isLumpsum ? '-' : 'Rs. ${majoor.perDayAmount.toStringAsFixed(2)}'),
                _buildTableCell('Rs. ${majoor.total.toStringAsFixed(2)}'),
                _buildTableCell(majoor.note ?? '-'),
              ],
            )),
      ],
    );
  }

  static pw.Widget _buildAnajTable(List<AnajUpad> anajList) {
    return pw.Table(
      border: pw.TableBorder.all(color: PdfColors.grey400),
      children: [
        pw.TableRow(
          decoration: const pw.BoxDecoration(color: PdfColors.grey300),
          children: [
            _buildTableCell('anaj.crop_name'.tr(), isHeader: true),
            _buildTableCell('anaj.production_mann'.tr(), isHeader: true),
            _buildTableCell('anaj.price_per_mann'.tr(), isHeader: true),
            _buildTableCell('anaj.total_income'.tr(), isHeader: true),
          ],
        ),
        ...anajList.map((anaj) => pw.TableRow(
              children: [
                _buildTableCell(anaj.cropName),
                _buildTableCell(anaj.isLumpsum ? '-' : '${anaj.productionMann.toStringAsFixed(2)} ${anaj.unit.toUpperCase()}'),
                _buildTableCell(anaj.isLumpsum ? '-' : 'Rs. ${anaj.pricePerMann.toStringAsFixed(2)}'),
                _buildTableCell('Rs. ${anaj.totalIncome.toStringAsFixed(2)}'),
              ],
            )),
      ],
    );
  }

  static pw.Widget _buildKharchaTable(List<GeneralKharcha> kharchaList) {
    return pw.Table(
      border: pw.TableBorder.all(color: PdfColors.grey400),
      children: [
        pw.TableRow(
          decoration: const pw.BoxDecoration(color: PdfColors.grey300),
          children: [
            _buildTableCell('kharcha.date'.tr(), isHeader: true),
            _buildTableCell('kharcha.category'.tr(), isHeader: true),
            _buildTableCell('kharcha.amount'.tr(), isHeader: true),
            _buildTableCell('kharcha.note'.tr(), isHeader: true),
          ],
        ),
        ...kharchaList.map((kharcha) => pw.TableRow(
              children: [
                _buildTableCell(DateFormat('dd MMM yyyy').format(kharcha.date)),
                _buildTableCell('kharcha.categories.${kharcha.category}'.tr()),
                _buildTableCell('â‚¹${kharcha.amount.toStringAsFixed(2)}'),
                _buildTableCell(kharcha.note ?? '-'),
              ],
            )),
      ],
    );
  }

  static Future<void> printProductSalesReport(
    BuildContext context,
    SeasonRecord seasonRecord,
    List<ProductSale> salesList,
    double totalSales,
  ) async {
    final font = await _getGujaratiFont();
    final fontBold = await _getGujaratiFontBold();
    final pdf = pw.Document();

    final List<_LedgerEntry> entries = [];
    int idx = 1;
    for (var sale in salesList) {
      entries.add(_LedgerEntry(
        sale.productName, 
        sale.totalAmount, 
        isCredit: true, 
        date: sale.saleDate,
        type: 'Sale',
        vchNo: 'P/${idx++}',
        subDetails: [
          if (sale.buyerName != null) 'Buyer: ${sale.buyerName}',
          sale.isLumpsum ? 'Lumpsum' : 'Qty: ${sale.quantity} ${sale.unit.toUpperCase()} @ Rs.${sale.pricePerMann}',
        ],
      ));
    }

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(30),
        theme: pw.ThemeData.withFont(base: font, bold: fontBold),
        build: (pw.Context context) {
          return [
            _buildTallyHeader('product_sales.title'.tr(), seasonRecord),
            pw.SizedBox(height: 20),
            _buildTallyLedgerTable(entries, 'product_sales.title'.tr(), totalSales, accountName: 'product_sales.title'.tr(), year: seasonRecord.year.toString()),
            pw.SizedBox(height: 40),
            _buildTallyFooter(),
          ];
        },
      ),
    );

    await Printing.layoutPdf(onLayout: (PdfPageFormat format) async => pdf.save());
  }

  static pw.Widget _buildProductSalesTable(List<ProductSale> salesList) {
    return pw.Table(
      border: pw.TableBorder.all(color: PdfColors.grey400),
      children: [
        pw.TableRow(
          decoration: const pw.BoxDecoration(color: PdfColors.grey300),
          children: [
            _buildTableCell('product_sales.sale_date'.tr(), isHeader: true),
            _buildTableCell('product_sales.product_name'.tr(), isHeader: true),
            _buildTableCell('product_sales.quantity_mann'.tr(), isHeader: true),
            _buildTableCell('product_sales.price_per_mann'.tr(), isHeader: true),
            _buildTableCell('product_sales.total_amount'.tr(), isHeader: true),
            _buildTableCell('product_sales.buyer_name'.tr(), isHeader: true),
          ],
        ),
        ...salesList.map((sale) => pw.TableRow(
              children: [
                _buildTableCell(DateFormat('dd MMM yyyy').format(sale.saleDate)),
                _buildTableCell(sale.productName),
                _buildTableCell(sale.isLumpsum ? '-' : '${sale.quantity.toStringAsFixed(2)} ${sale.unit.toUpperCase()}'),
                _buildTableCell(sale.isLumpsum ? '-' : 'Rs. ${sale.pricePerMann.toStringAsFixed(2)}'),
                _buildTableCell('Rs. ${sale.totalAmount.toStringAsFixed(2)}'),
                _buildTableCell(sale.buyerName ?? '-'),
              ],
            )),
      ],
    );
  }

  static pw.Widget _buildTableCell(String text, {bool isHeader = false}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(8),
      child: pw.Text(
        text,
        style: pw.TextStyle(
          fontSize: isHeader ? 12 : 10,
          fontWeight: isHeader ? pw.FontWeight.bold : pw.FontWeight.normal,
        ),
      ),
    );
  }

  static pw.Widget _buildFooter() {
    return pw.Container(
      padding: const pw.EdgeInsets.all(16),
      child: pw.Text(
        'Generated on ${DateFormat('dd MMM yyyy, hh:mm a').format(DateTime.now())}',
        style: pw.TextStyle(
          fontSize: 10,
          color: PdfColors.grey600,
        ),
        textAlign: pw.TextAlign.center,
      ),
    );
  }

  static Future<void> printDetailedLabourReport({
    required BuildContext context,
    required SeasonRecord seasonRecord,
    required List<Rokad> rokadList,
    required List<MajoorUpad> majoorList,
    required List<AnajUpad> anajList,
    required double totalLabourShare,
    required double labourNet,
    String? dateRange,
  }) async {
    final font = await _getGujaratiFont();
    final fontBold = await _getGujaratiFontBold();
    final pdf = pw.Document();

    // Prepare ledger entries
    final List<_LedgerEntry> entries = [];
    
    // Credit (Income)
    entries.add(_LedgerEntry(
      'hisab.labour_gross_share'.tr(), 
      totalLabourShare, 
      isCredit: true,
      type: 'Share',
      vchNo: 'S/${seasonRecord.year.toString().substring(2)}',
    ));
    
    // Debit (Expenses/Upad)
    int idx = 1;
    for (var r in rokadList) {
      entries.add(_LedgerEntry(
        'dashboard.rokad_entry'.tr(), 
        r.amount, 
        isCredit: false, 
        date: r.date,
        type: 'Payment',
        vchNo: 'R/${idx++}',
        subDetails: r.note != null ? [r.note!] : null,
      ));
    }
    idx = 1;
    if (seasonRecord.cropType != 'potato') {
      for (var m in majoorList) {
        entries.add(_LedgerEntry(
          'dashboard.majoor_upad'.tr(), 
          m.total, 
          isCredit: false, 
          date: m.date,
          type: 'Payment',
          vchNo: 'M/${idx++}',
          subDetails: m.note != null ? [m.note!] : null,
        ));
      }
    }
    idx = 1;
    for (var a in anajList) {
      entries.add(_LedgerEntry(
        a.cropName,
        a.totalIncome, 
        isCredit: false,
        type: 'Grain',
        vchNo: 'G/${idx++}',
        subDetails: [
          'Qty: ${a.productionMann} ${a.unit.toUpperCase()}',
          'Price: Rs. ${a.pricePerMann} / ${a.unit.toUpperCase()}'
        ],
      ));
    }

    // Sort by date if available
    entries.sort((a, b) {
      if (a.date == null && b.date == null) return 0;
      if (a.date == null) return -1;
      if (b.date == null) return 1;
      return a.date!.compareTo(b.date!);
    });

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(30),
        theme: pw.ThemeData.withFont(base: font, bold: fontBold),
        build: (pw.Context context) {
          return [
            _buildTallyHeader('hisab.labour_statement'.tr(), seasonRecord, dateRange),
            pw.SizedBox(height: 20),
            _buildTallyLedgerTable(entries, 'hisab.labour_statement'.tr(), labourNet, accountName: seasonRecord.labourName, dateRange: dateRange, year: seasonRecord.year.toString()),
            pw.SizedBox(height: 40),
            _buildTallyFooter(),
          ];
        },
      ),
    );

    await Printing.layoutPdf(onLayout: (PdfPageFormat format) async => pdf.save());
  }

  static Future<void> printDetailedOwnerReport({
    required BuildContext context,
    required SeasonRecord seasonRecord,
    required List<GeneralKharcha> kharchaList,
    required List<MajoorUpad>? majoorList,
    required double totalOwnerShare,
    required double ownerNet,
    String? dateRange,
  }) async {
    final font = await _getGujaratiFont();
    final fontBold = await _getGujaratiFontBold();
    final pdf = pw.Document();

    // Prepare ledger entries
    final List<_LedgerEntry> entries = [];
    
    // Credit (Income)
    entries.add(_LedgerEntry(
      'hisab.owner_gross_share'.tr(), 
      totalOwnerShare, 
      isCredit: true,
      type: 'Share',
      vchNo: 'S/${seasonRecord.year.toString().substring(2)}',
    ));
    
    // Debit (Expenses)
    int idx = 1;
    for (var k in kharchaList) {
      entries.add(_LedgerEntry(
        'kharcha.categories.${k.category}'.tr(), 
        k.amount, 
        isCredit: false, 
        date: k.date,
        type: 'Expense',
        vchNo: 'E/${idx++}',
        subDetails: k.note != null ? [k.note!] : null,
      ));
    }

    if (seasonRecord.cropType == 'potato' && majoorList != null) {
      idx = 1;
      for (var m in majoorList) {
        entries.add(_LedgerEntry(
          'dashboard.majoor_upad'.tr(), 
          m.total, 
          isCredit: false, 
          date: m.date,
          type: 'Expense',
          vchNo: 'M/${idx++}',
          subDetails: m.note != null ? [m.note!] : null,
        ));
      }
    }

    // Sort
    entries.sort((a, b) {
      if (a.date == null && b.date == null) return 0;
      if (a.date == null) return -1;
      if (b.date == null) return 1;
      return a.date!.compareTo(b.date!);
    });

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(30),
        theme: pw.ThemeData.withFont(base: font, bold: fontBold),
        build: (pw.Context context) {
          return [
            _buildTallyHeader('hisab.owner_statement'.tr(), seasonRecord, dateRange),
            pw.SizedBox(height: 20),
            _buildTallyLedgerTable(entries, 'hisab.owner_statement'.tr(), ownerNet, accountName: 'hisab.owner'.tr(), dateRange: dateRange, year: seasonRecord.year.toString()),
            pw.SizedBox(height: 40),
            _buildTallyFooter(),
          ];
        },
      ),
    );

    await Printing.layoutPdf(onLayout: (PdfPageFormat format) async => pdf.save());
  }

  static pw.Widget _buildTallyHeader(String title, SeasonRecord seasonRecord, [String? dateRange]) {
    return pw.Column(
      children: [
        pw.Text(
          'app_title'.tr(),
          style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold),
        ),
        pw.Text(title, style: const pw.TextStyle(fontSize: 14)),
        if (dateRange != null)
          pw.Text(dateRange, style: const pw.TextStyle(fontSize: 10)),
        pw.SizedBox(height: 10),
        pw.Container(height: 1, color: PdfColors.black),
        pw.SizedBox(height: 5),
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text('${'dashboard.labour'.tr()}: ${seasonRecord.labourName}', style: const pw.TextStyle(fontSize: 10)),
            pw.Text('${'dashboard.year'.tr()}: ${seasonRecord.year}', style: const pw.TextStyle(fontSize: 10)),
            pw.Text('${'dashboard.season'.tr()}: ${'seasons.${seasonRecord.season}'.tr()}', style: const pw.TextStyle(fontSize: 10)),
          ],
        ),
        pw.SizedBox(height: 5),
        pw.Container(height: 1, color: PdfColors.black),
      ],
    );
  }

  static pw.Widget _buildTallyLedgerTable(List<_LedgerEntry> entries, String title, double balance, {required String accountName, String? dateRange, required String year}) {
    double runningBalance = 0;
    final double totalDebit = entries.where((e) => !e.isCredit).fold(0, (sum, e) => sum + e.amount);
    final double totalCredit = entries.where((e) => e.isCredit).fold(0, (sum, e) => sum + e.amount);
    final double maxTotal = max(totalDebit + (balance < 0 ? balance.abs() : 0), totalCredit + (balance >= 0 ? balance.abs() : 0));

    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        // Tally Style Header
        pw.Center(
          child: pw.Column(
            children: [
              pw.Text('L E D G E R', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 14, letterSpacing: 2)),
              if (dateRange != null)
                pw.Text('( $dateRange )', style: const pw.TextStyle(fontSize: 10)),
              pw.Text('Account : $accountName', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 12)),
              pw.Text('Year: $year', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10)),
              pw.SizedBox(height: 10),
            ],
          ),
        ),
        pw.Table(
          border: const pw.TableBorder(
            horizontalInside: pw.BorderSide(color: PdfColors.grey300, width: 0.5),
            bottom: pw.BorderSide(color: PdfColors.black, width: 1),
            top: pw.BorderSide(color: PdfColors.black, width: 1),
          ),
          columnWidths: {
            0: const pw.FixedColumnWidth(60), // Date
            1: const pw.FixedColumnWidth(40), // Type
            2: const pw.FixedColumnWidth(50), // Vch No
            3: const pw.FlexColumnWidth(),   // Particulars
            4: const pw.FixedColumnWidth(70), // Debit
            5: const pw.FixedColumnWidth(70), // Credit
            6: const pw.FixedColumnWidth(80), // Balance
          },
          children: [
            // Header Row
            pw.TableRow(
              decoration: const pw.BoxDecoration(border: pw.Border(bottom: pw.BorderSide(color: PdfColors.black, width: 1))),
              children: [
                _buildTallyCell('Date', isHeader: true),
                _buildTallyCell('Type', isHeader: true),
                _buildTallyCell('Vch No.', isHeader: true),
                _buildTallyCell('Particulars', isHeader: true),
                _buildTallyCell('Debit (Rs.)', isHeader: true, alignRight: true),
                _buildTallyCell('Credit (Rs.)', isHeader: true, alignRight: true),
                _buildTallyCell('Balance (Rs.)', isHeader: true, alignRight: true),
              ],
            ),
            // Data Rows
            ...entries.map((e) {
              if (e.isCredit) {
                runningBalance += e.amount;
              } else {
                runningBalance -= e.amount;
              }
              
              return pw.TableRow(
                children: [
                  _buildTallyCell(e.date != null ? DateFormat('dd-MM-yyyy').format(e.date!) : ''),
                  _buildTallyCell(e.type ?? ''),
                  _buildTallyCell(e.vchNo ?? ''),
                  pw.Padding(
                    padding: const pw.EdgeInsets.all(5),
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(e.particulars, style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 9)),
                        if (e.subDetails != null)
                          ...e.subDetails!.map((detail) => pw.Padding(
                            padding: const pw.EdgeInsets.only(left: 10, top: 2),
                            child: pw.Text(detail, style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey700)),
                          )),
                      ],
                    ),
                  ),
                  _buildTallyCell(!e.isCredit ? NumberFormat('#,##,###.00').format(e.amount) : '', alignRight: true),
                  _buildTallyCell(e.isCredit ? NumberFormat('#,##,###.00').format(e.amount) : '', alignRight: true),
                  _buildTallyCell(
                    '${NumberFormat('#,##,###.00').format(runningBalance.abs())} ${runningBalance >= 0 ? 'Cr' : 'Dr'}', 
                    alignRight: true, 
                    isBold: true
                  ),
                ],
              );
            }),
            // Summary Totals inside the table for alignment
            pw.TableRow(
              decoration: const pw.BoxDecoration(border: pw.Border(top: pw.BorderSide(color: PdfColors.black, width: 1))),
              children: [
                _buildTallyCell(''), _buildTallyCell(''), _buildTallyCell(''),
                _buildTallyCell('Total', alignRight: true, isBold: true),
                _buildTallyCell(NumberFormat('#,##,###.00').format(totalDebit), alignRight: true, isBold: true),
                _buildTallyCell(NumberFormat('#,##,###.00').format(totalCredit), alignRight: true, isBold: true),
                _buildTallyCell(''),
              ],
            ),
            pw.TableRow(
              children: [
                _buildTallyCell(''), _buildTallyCell(''), _buildTallyCell(''),
                _buildTallyCell(balance >= 0 ? 'Credit Balance' : 'Debit Balance', alignRight: true, isBold: true),
                _buildTallyCell(balance < 0 ? NumberFormat('#,##,###.00').format(balance.abs()) : '', alignRight: true, isBold: true),
                _buildTallyCell(balance >= 0 ? NumberFormat('#,##,###.00').format(balance.abs()) : '', alignRight: true, isBold: true),
                _buildTallyCell(''),
              ],
            ),
            pw.TableRow(
              decoration: const pw.BoxDecoration(border: pw.Border(top: pw.BorderSide(color: PdfColors.black, width: 1), bottom: pw.BorderSide(color: PdfColors.black, width: 1))),
              children: [
                _buildTallyCell(''), _buildTallyCell(''), _buildTallyCell(''),
                _buildTallyCell('Grand Total', alignRight: true, isBold: true),
                _buildTallyCell(NumberFormat('#,##,###.00').format(maxTotal), alignRight: true, isBold: true),
                _buildTallyCell(NumberFormat('#,##,###.00').format(maxTotal), alignRight: true, isBold: true),
                _buildTallyCell(''),
              ],
            ),
          ],
        ),
      ],
    );
  }

  static pw.Widget _buildTallySummary(double labourNet, double ownerNet) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(12),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.black, width: 2),
      ),
      child: pw.Column(
        children: [
          pw.Text('hisab.final_settlement_summary'.tr().toUpperCase(), style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 16)),
          pw.SizedBox(height: 10),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text(labourNet >= 0 ? 'hisab.labour_receivable'.tr() : 'hisab.labour_payable'.tr()),
              pw.Text('Rs. ${NumberFormat('#,##,###.00').format(labourNet.abs())}', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 18)),
            ],
          ),
          pw.Divider(color: PdfColors.grey),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text(ownerNet >= 0 ? 'hisab.owner_receivable'.tr() : 'hisab.owner_payable'.tr()),
              pw.Text('Rs. ${NumberFormat('#,##,###.00').format(ownerNet.abs())}', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 18)),
            ],
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildTallyCell(String text, {bool isHeader = false, bool isBold = false, bool alignRight = false}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(5),
      child: pw.Text(
        text,
        textAlign: alignRight ? pw.TextAlign.right : pw.TextAlign.left,
        style: pw.TextStyle(
          fontSize: 10,
          fontWeight: (isHeader || isBold) ? pw.FontWeight.bold : pw.FontWeight.normal,
        ),
      ),
    );
  }

  static pw.Widget _buildTallyFooter() {
    return pw.Column(
      children: [
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Column(
              children: [
                pw.SizedBox(height: 40),
                pw.Container(width: 120, height: 1, color: PdfColors.black),
                pw.Text('hisab.labour_signature'.tr(), style: const pw.TextStyle(fontSize: 10)),
              ],
            ),
            pw.Column(
              children: [
                pw.SizedBox(height: 40),
                pw.Container(width: 120, height: 1, color: PdfColors.black),
                pw.Text('hisab.owner_signature'.tr(), style: const pw.TextStyle(fontSize: 10)),
              ],
            ),
          ],
        ),
        pw.SizedBox(height: 20),
        pw.Text(
          'Generated via Khedut Hisab - Smart Farming Ledger',
          style: pw.TextStyle(fontSize: 8, color: PdfColors.grey600, fontStyle: pw.FontStyle.italic),
        ),
      ],
    );
  }
}
