import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import '../models/Invoice.dart';
import '../models/InvoiceItem.dart';
import '../models/invoice_template.dart';
import '../models/client.dart';
import '../models/transport.dart';
import '../repositories/invoice_repository.dart';
import '../repositories/client_repository.dart';
import '../repositories/transport_repository.dart';
import 'package:get/get.dart';

class PdfService extends GetxService {
  late InvoiceRepository _invoiceRepository;
  late ClientRepository _clientRepository;
  late TransportRepository _transportRepository;

  @override
  void onInit() {
    super.onInit();
    _invoiceRepository = Get.find<InvoiceRepository>();
    _clientRepository = Get.find<ClientRepository>();
    _transportRepository = Get.find<TransportRepository>();
  }

  Future<Uint8List> generateInvoicePdf(Invoice invoice, InvoiceTemplate template) async {
    final pdf = pw.Document();
    
    // Load invoice data
    final items = await _invoiceRepository.getInvoiceItems(invoice.id!);
    final client = await _clientRepository.getById(invoice.clientId);
    final transport = invoice.transportId != null 
        ? await _transportRepository.getById(invoice.transportId!)
        : null;

    // Generate PDF based on template type
    switch (template.templateType.toLowerCase()) {
      case 'classic':
        pdf.addPage(pw.Page(
          pageFormat: PdfPageFormat.a4,
          build: (pw.Context context) => _buildClassicTemplate(invoice, client, transport, items),
        ));
        break;
      case 'modern':
        pdf.addPage(_buildModernTemplate(invoice, items, client, transport));
        break;
      case 'minimal':
        pdf.addPage(_buildMinimalTemplate(invoice, items, client, transport));
        break;
      case 'corporate':
        pdf.addPage(_buildCorporateTemplate(invoice, items, client, transport));
        break;
      default:
        pdf.addPage(pw.Page(
          pageFormat: PdfPageFormat.a4,
          build: (pw.Context context) => _buildClassicTemplate(invoice, client, transport, items),
        ));
    }

    return pdf.save();
  }

  pw.Widget _buildClassicTemplate(Invoice invoice, Client? client, Transport? transport, List<InvoiceItem> items) {
    // Calculate totals
    double subtotal = items.fold(0.0, (sum, item) => sum + (item.quantity * item.rate));
    double gstAmount = subtotal * (invoice.gst / 100);
    double total = subtotal + gstAmount;

    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        // Main border container
        pw.Container(
          decoration: pw.BoxDecoration(
            border: pw.Border.all(color: PdfColors.black, width: 2),
          ),
          child: pw.Column(
            children: [
              // Company header with border
              pw.Container(
                width: double.infinity,
                padding: pw.EdgeInsets.all(8),
                decoration: pw.BoxDecoration(
                  border: pw.Border(bottom: pw.BorderSide(color: PdfColors.black, width: 1)),
                ),
                child: pw.Center(
                  child: pw.Text(
                    'YOUR COMPANY NAME',
                    style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold),
                  ),
                ),
              ),
              
              // Company details row with border
              pw.Container(
                padding: pw.EdgeInsets.all(6),
                decoration: pw.BoxDecoration(
                  border: pw.Border(bottom: pw.BorderSide(color: PdfColors.black, width: 1)),
                ),
                child: pw.Text(
                  'Your Company Address, City, State - PIN Code\nCountry',
                  textAlign: pw.TextAlign.center,
                  style: pw.TextStyle(fontSize: 10),
                ),
              ),
              
              // GSTIN and Email row with border
              pw.Container(
                padding: pw.EdgeInsets.all(6),
                decoration: pw.BoxDecoration(
                  border: pw.Border(bottom: pw.BorderSide(color: PdfColors.black, width: 1)),
                ),
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text('GSTIN/UIN : YOUR_GSTIN_NUMBER', style: pw.TextStyle(fontSize: 10)),
                    pw.Text('Email : your@email.com', style: pw.TextStyle(fontSize: 10)),
                  ],
                ),
              ),
              
              // Phone and State row with border
              pw.Container(
                padding: pw.EdgeInsets.all(6),
                decoration: pw.BoxDecoration(
                  border: pw.Border(bottom: pw.BorderSide(color: PdfColors.black, width: 1)),
                ),
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text('Phone No. : YOUR_PHONE_NUMBER', style: pw.TextStyle(fontSize: 10)),
                    pw.Text('State : Your State', style: pw.TextStyle(fontSize: 10)),
                  ],
                ),
              ),
              
              // Buyer and Invoice details row
              pw.Row(
                children: [
                  // Left side - Buyer details
                  pw.Expanded(
                    child: pw.Container(
                      padding: pw.EdgeInsets.all(6),
                      decoration: pw.BoxDecoration(
                        border: pw.Border(
                          right: pw.BorderSide(color: PdfColors.black, width: 1),
                          bottom: pw.BorderSide(color: PdfColors.black, width: 1),
                        ),
                      ),
                      child: pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Text('Buyer No. : ${client?.id ?? 'N/A'}', style: pw.TextStyle(fontSize: 10)),
                          if (client != null) ...[
                            pw.Text(client.name, style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold)),
                            if (client.address != null) pw.Text(client.address!, style: pw.TextStyle(fontSize: 9)),
                          ],
                          if (client?.gstNo != null) 
                            pw.Text('GSTIN/UIN : ${client!.gstNo}', style: pw.TextStyle(fontSize: 9)),
                          if (client?.state != null)
                            pw.Text('State : ${client!.state}', style: pw.TextStyle(fontSize: 9)),
                        ],
                      ),
                    ),
                  ),
                  // Right side - Invoice details
                  pw.Expanded(
                    child: pw.Container(
                      padding: pw.EdgeInsets.all(6),
                      decoration: pw.BoxDecoration(
                        border: pw.Border(bottom: pw.BorderSide(color: PdfColors.black, width: 1)),
                      ),
                      child: pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Text('Invoice No. : ${invoice.invoiceNo}', style: pw.TextStyle(fontSize: 10)),
                          pw.Text('Date : ${invoice.date}', style: pw.TextStyle(fontSize: 10)),
                          pw.Text('Article : 5', style: pw.TextStyle(fontSize: 10)),
                          if (transport != null)
                            pw.Text('Transport : ${transport.name}', style: pw.TextStyle(fontSize: 10)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              
              // TAX INVOICE header
              pw.Container(
                width: double.infinity,
                padding: pw.EdgeInsets.all(8),
                decoration: pw.BoxDecoration(
                  border: pw.Border(bottom: pw.BorderSide(color: PdfColors.black, width: 1)),
                ),
                child: pw.Center(
                  child: pw.Text(
                    'TAX INVOICE',
                    style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
                  ),
                ),
              ),
              
              // Items table
              pw.Table(
                border: pw.TableBorder.all(color: PdfColors.black, width: 1),
                children: [
                  // Header row
                  pw.TableRow(
                    children: [
                      pw.Container(
                        padding: pw.EdgeInsets.all(4),
                        child: pw.Text('Sr\nNo.', style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold), textAlign: pw.TextAlign.center),
                      ),
                      pw.Container(
                        padding: pw.EdgeInsets.all(4),
                        child: pw.Text('Description of Goods', style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold), textAlign: pw.TextAlign.center),
                      ),
                      pw.Container(
                        padding: pw.EdgeInsets.all(4),
                        child: pw.Text('HSN/SAC', style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold), textAlign: pw.TextAlign.center),
                      ),
                      pw.Container(
                        padding: pw.EdgeInsets.all(4),
                        child: pw.Text('Quantity', style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold), textAlign: pw.TextAlign.center),
                      ),
                      pw.Container(
                        padding: pw.EdgeInsets.all(4),
                        child: pw.Text('Rate', style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold), textAlign: pw.TextAlign.center),
                      ),
                      pw.Container(
                        padding: pw.EdgeInsets.all(4),
                        child: pw.Text('Amount', style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold), textAlign: pw.TextAlign.center),
                      ),
                    ],
                  ),
                  // Data rows
                  ...items.asMap().entries.map((entry) {
                    int index = entry.key;
                    InvoiceItem item = entry.value;
                    double amount = item.quantity * item.rate;
                    
                    return pw.TableRow(
                      children: [
                        pw.Container(
                          padding: pw.EdgeInsets.all(4),
                          height: 30,
                          child: pw.Text('${index + 1}', style: pw.TextStyle(fontSize: 9), textAlign: pw.TextAlign.center),
                        ),
                        pw.Container(
                          padding: pw.EdgeInsets.all(4),
                          height: 30,
                          child: pw.Text(item.itemName ?? 'Item ${index + 1}', style: pw.TextStyle(fontSize: 9)),
                        ),
                        pw.Container(
                          padding: pw.EdgeInsets.all(4),
                          height: 30,
                          child: pw.Text('39232910', style: pw.TextStyle(fontSize: 9), textAlign: pw.TextAlign.center),
                        ),
                        pw.Container(
                          padding: pw.EdgeInsets.all(4),
                          height: 30,
                          child: pw.Text('${item.quantity.toStringAsFixed(0)}', style: pw.TextStyle(fontSize: 9), textAlign: pw.TextAlign.center),
                        ),
                        pw.Container(
                          padding: pw.EdgeInsets.all(4),
                          height: 30,
                          child: pw.Text('${item.rate.toStringAsFixed(2)}', style: pw.TextStyle(fontSize: 9), textAlign: pw.TextAlign.right),
                        ),
                        pw.Container(
                          padding: pw.EdgeInsets.all(4),
                          height: 30,
                          child: pw.Text('${amount.toStringAsFixed(0)}', style: pw.TextStyle(fontSize: 9), textAlign: pw.TextAlign.right),
                        ),
                      ],
                    );
                  }).toList(),
                  // Empty rows to fill space (minimum 5 rows total)
                  ...List.generate(
                    (5 - items.length).clamp(0, 5),
                    (index) => pw.TableRow(
                      children: List.generate(6, (i) => pw.Container(
                        padding: pw.EdgeInsets.all(4),
                        height: 30,
                        child: pw.Text(''),
                      )),
                    ),
                  ),
                  // Subtotal row
                  pw.TableRow(
                    children: [
                      pw.Container(padding: pw.EdgeInsets.all(4), child: pw.Text('')),
                      pw.Container(padding: pw.EdgeInsets.all(4), child: pw.Text('')),
                      pw.Container(padding: pw.EdgeInsets.all(4), child: pw.Text('')),
                      pw.Container(padding: pw.EdgeInsets.all(4), child: pw.Text('')),
                      pw.Container(padding: pw.EdgeInsets.all(4), child: pw.Text('')),
                      pw.Container(
                        padding: pw.EdgeInsets.all(4),
                        child: pw.Text('${subtotal.toStringAsFixed(0)}', style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold), textAlign: pw.TextAlign.right),
                      ),
                    ],
                  ),
                ],
              ),
              
              // GST and Total rows
              pw.Row(
                children: [
                  pw.Expanded(
                    flex: 4,
                    child: pw.Container(
                      padding: pw.EdgeInsets.all(6),
                      decoration: pw.BoxDecoration(
                        border: pw.Border(
                          right: pw.BorderSide(color: PdfColors.black, width: 1),
                          bottom: pw.BorderSide(color: PdfColors.black, width: 1),
                        ),
                      ),
                      child: pw.Text('Output IGST ${invoice.gst.toStringAsFixed(0)}%', style: pw.TextStyle(fontSize: 10)),
                    ),
                  ),
                  pw.Expanded(
                    flex: 1,
                    child: pw.Container(
                      padding: pw.EdgeInsets.all(6),
                      decoration: pw.BoxDecoration(
                        border: pw.Border(bottom: pw.BorderSide(color: PdfColors.black, width: 1)),
                      ),
                      child: pw.Text('${gstAmount.toStringAsFixed(0)}', style: pw.TextStyle(fontSize: 10), textAlign: pw.TextAlign.right),
                    ),
                  ),
                ],
              ),
              
              // Total amount in words and total
              pw.Row(
                children: [
                  pw.Expanded(
                    flex: 4,
                    child: pw.Container(
                      padding: pw.EdgeInsets.all(6),
                      decoration: pw.BoxDecoration(
                        border: pw.Border(
                          right: pw.BorderSide(color: PdfColors.black, width: 1),
                          bottom: pw.BorderSide(color: PdfColors.black, width: 1),
                        ),
                      ),
                      child: pw.Text(_numberToWords(total.toInt()) + ' Rupees', style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold)),
                    ),
                  ),
                  pw.Expanded(
                    flex: 1,
                    child: pw.Container(
                      padding: pw.EdgeInsets.all(6),
                      decoration: pw.BoxDecoration(
                        border: pw.Border(bottom: pw.BorderSide(color: PdfColors.black, width: 1)),
                      ),
                      child: pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.end,
                        children: [
                          pw.Text('Total', style: pw.TextStyle(fontSize: 9)),
                          pw.Text('${total.toStringAsFixed(0)}', style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              
              // Footer with declaration and bank details
              pw.Row(
                children: [
                  pw.Expanded(
                    child: pw.Container(
                      padding: pw.EdgeInsets.all(6),
                      decoration: pw.BoxDecoration(
                        border: pw.Border(right: pw.BorderSide(color: PdfColors.black, width: 1)),
                      ),
                      child: pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Text('Declaration', style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold)),
                          pw.Text('We declare that this invoice shows the actual\nprice of the goods described and that all\nparticulars are true and correct.', style: pw.TextStyle(fontSize: 8)),
                        ],
                      ),
                    ),
                  ),
                  pw.Expanded(
                    child: pw.Container(
                      padding: pw.EdgeInsets.all(6),
                      child: pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Text('Company\'s bank details', style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold)),
                          pw.Text('Bank Name : YOUR BANK NAME', style: pw.TextStyle(fontSize: 8)),
                          pw.Text('A/C No. : YOUR_ACCOUNT_NUMBER', style: pw.TextStyle(fontSize: 8)),
                          pw.Text('Branch & IFS Code : YOUR_IFSC_CODE', style: pw.TextStyle(fontSize: 8)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              
              // Signature section
              pw.Container(
                width: double.infinity,
                padding: pw.EdgeInsets.all(8),
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text(''),
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.end,
                      children: [
                        pw.Text('For Your Company Name', style: pw.TextStyle(fontSize: 9)),
                        pw.SizedBox(height: 20),
                        pw.Text('Authorised Signatory', style: pw.TextStyle(fontSize: 9)),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  pw.Page _buildModernTemplate(Invoice invoice, List<InvoiceItem> items, Client? client, Transport? transport) {
    return pw.Page(
      pageFormat: PdfPageFormat.a4,
      build: (pw.Context context) {
        return pw.Column(
          children: [
            // Modern header with gradient effect
            pw.Container(
              width: double.infinity,
              padding: const pw.EdgeInsets.all(30),
              decoration: pw.BoxDecoration(
                gradient: pw.LinearGradient(
                  colors: [PdfColor.fromHex('#f093fb'), PdfColor.fromHex('#f5576c')],
                ),
                borderRadius: const pw.BorderRadius.all(pw.Radius.circular(15)),
              ),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text('INVOICE', style: pw.TextStyle(
                    fontSize: 32,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColors.white,
                  )),
                  pw.SizedBox(height: 10),
                  pw.Text('#${invoice.invoiceNo}', style: pw.TextStyle(
                    fontSize: 20,
                    color: PdfColors.white,
                  )),
                ],
              ),
            ),
            pw.SizedBox(height: 30),
            
            // Client and invoice info in cards
            pw.Row(
              children: [
                pw.Expanded(
                  child: pw.Container(
                    padding: const pw.EdgeInsets.all(20),
                    decoration: pw.BoxDecoration(
                      border: pw.Border.all(color: PdfColor.fromHex('#e2e8f0')),
                      borderRadius: const pw.BorderRadius.all(pw.Radius.circular(10)),
                    ),
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text('BILL TO', style: pw.TextStyle(
                          fontWeight: pw.FontWeight.bold,
                          color: PdfColor.fromHex('#667eea'),
                        )),
                        pw.SizedBox(height: 10),
                        if (client != null) ...[
                          pw.Text(client.name, style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                          if (client.email != null) pw.Text(client.email!),
                          if (client.mobileNo != null) pw.Text(client.mobileNo!),
                          if (client.address != null) pw.Text(client.address!),
                        ],
                      ],
                    ),
                  ),
                ),
                pw.SizedBox(width: 20),
                pw.Expanded(
                  child: pw.Container(
                    padding: const pw.EdgeInsets.all(20),
                    decoration: pw.BoxDecoration(
                      border: pw.Border.all(color: PdfColor.fromHex('#e2e8f0')),
                      borderRadius: const pw.BorderRadius.all(pw.Radius.circular(10)),
                    ),
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text('INVOICE DETAILS', style: pw.TextStyle(
                          fontWeight: pw.FontWeight.bold,
                          color: PdfColor.fromHex('#667eea'),
                        )),
                        pw.SizedBox(height: 10),
                        pw.Text('Date: ${invoice.date}'),
                        if (invoice.dueDate != null)
                          pw.Text('Due Date: ${invoice.dueDate}'),
                        pw.Text('Status: ${invoice.status}'),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            pw.SizedBox(height: 30),
            
            // Items table
            _buildItemsTable(items),
            pw.SizedBox(height: 20),
            
            // Total section
            _buildTotalSection(invoice),
            
            if (invoice.notes != null && invoice.notes!.isNotEmpty) ...[
              pw.SizedBox(height: 20),
              pw.Container(
                width: double.infinity,
                padding: const pw.EdgeInsets.all(15),
                decoration: pw.BoxDecoration(
                  color: PdfColor.fromHex('#f8fafc'),
                  borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
                ),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text('Notes:', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                    pw.SizedBox(height: 5),
                    pw.Text(invoice.notes!),
                  ],
                ),
              ),
            ],
          ],
        );
      },
    );
  }

  pw.Page _buildMinimalTemplate(Invoice invoice, List<InvoiceItem> items, Client? client, Transport? transport) {
    return pw.Page(
      pageFormat: PdfPageFormat.a4,
      build: (pw.Context context) {
        return pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            // Minimal header
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text('Invoice', style: pw.TextStyle(
                  fontSize: 28,
                  fontWeight: pw.FontWeight.bold,
                )),
                pw.Text('#${invoice.invoiceNo}', style: pw.TextStyle(
                  fontSize: 18,
                  color: PdfColor.fromHex('#718096'),
                )),
              ],
            ),
            pw.Container(
              height: 2,
              width: double.infinity,
              color: PdfColor.fromHex('#e2e8f0'),
              margin: const pw.EdgeInsets.symmetric(vertical: 20),
            ),
            
            // Simple layout
            pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Expanded(
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      if (client != null) ...[
                        pw.Text(client.name, style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                        if (client.email != null) pw.Text(client.email!),
                        if (client.mobileNo != null) pw.Text(client.mobileNo!),
                        if (client.address != null) pw.Text(client.address!),
                      ],
                    ],
                  ),
                ),
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.end,
                  children: [
                    pw.Text('${invoice.date}'),
                    if (invoice.dueDate != null)
                      pw.Text('Due: ${invoice.dueDate}'),
                    pw.Text('${invoice.status}'),
                  ],
                ),
              ],
            ),
            pw.SizedBox(height: 40),
            
            // Simple items table
            _buildItemsTable(items),
            pw.SizedBox(height: 20),
            
            // Simple total
            _buildTotalSection(invoice),
            
            if (invoice.notes != null && invoice.notes!.isNotEmpty) ...[
              pw.SizedBox(height: 30),
              pw.Text(invoice.notes!),
            ],
          ],
        );
      },
    );
  }

  pw.Page _buildCorporateTemplate(Invoice invoice, List<InvoiceItem> items, Client? client, Transport? transport) {
    return pw.Page(
      pageFormat: PdfPageFormat.a4,
      build: (pw.Context context) {
        return pw.Column(
          children: [
            // Corporate header
            pw.Container(
              width: double.infinity,
              padding: const pw.EdgeInsets.all(25),
              decoration: pw.BoxDecoration(
                color: PdfColor.fromHex('#1a202c'),
                borderRadius: const pw.BorderRadius.all(pw.Radius.circular(5)),
              ),
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text('INVOICE', style: pw.TextStyle(
                        fontSize: 28,
                        fontWeight: pw.FontWeight.bold,
                        color: PdfColors.white,
                      )),
                      pw.Text('Professional Invoice', style: pw.TextStyle(
                        fontSize: 12,
                        color: PdfColor.fromHex('#a0aec0'),
                      )),
                    ],
                  ),
                  pw.Text('#${invoice.invoiceNo}', style: pw.TextStyle(
                    fontSize: 24,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColors.white,
                  )),
                ],
              ),
            ),
            pw.SizedBox(height: 30),
            
            // Professional layout
            pw.Row(
              children: [
                pw.Expanded(
                  flex: 2,
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text('BILL TO:', style: pw.TextStyle(
                        fontWeight: pw.FontWeight.bold,
                        fontSize: 12,
                        color: PdfColor.fromHex('#4a5568'),
                      )),
                      pw.SizedBox(height: 10),
                      if (client != null) ...[
                        pw.Text(client.name, style: pw.TextStyle(
                          fontWeight: pw.FontWeight.bold,
                          fontSize: 16,
                        )),
                        pw.SizedBox(height: 5),
                        if (client.email != null) pw.Text(client.email!),
                        if (client.mobileNo != null) pw.Text(client.mobileNo!),
                        if (client.address != null) pw.Text(client.address!),
                      ],
                    ],
                  ),
                ),
                pw.Expanded(
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: [
                      pw.Text('INVOICE DATE:', style: pw.TextStyle(
                        fontWeight: pw.FontWeight.bold,
                        fontSize: 12,
                        color: PdfColor.fromHex('#4a5568'),
                      )),
                      pw.Text(invoice.date, style: pw.TextStyle(fontSize: 14)),
                      pw.SizedBox(height: 10),
                      if (invoice.dueDate != null) ...[
                        pw.Text('DUE DATE:', style: pw.TextStyle(
                          fontWeight: pw.FontWeight.bold,
                          fontSize: 12,
                          color: PdfColor.fromHex('#4a5568'),
                        )),
                        pw.Text(invoice.dueDate!, style: pw.TextStyle(fontSize: 14)),
                        pw.SizedBox(height: 10),
                      ],
                      pw.Text('STATUS:', style: pw.TextStyle(
                        fontWeight: pw.FontWeight.bold,
                        fontSize: 12,
                        color: PdfColor.fromHex('#4a5568'),
                      )),
                      pw.Text(invoice.status, style: pw.TextStyle(fontSize: 14)),
                    ],
                  ),
                ),
              ],
            ),
            pw.SizedBox(height: 30),
            
            // Professional items table
            _buildItemsTable(items),
            pw.SizedBox(height: 20),
            
            // Professional total section
            _buildTotalSection(invoice),
            
            if (invoice.notes != null && invoice.notes!.isNotEmpty) ...[
              pw.SizedBox(height: 25),
              pw.Container(
                width: double.infinity,
                padding: const pw.EdgeInsets.all(15),
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(color: PdfColor.fromHex('#e2e8f0')),
                  borderRadius: const pw.BorderRadius.all(pw.Radius.circular(5)),
                ),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text('NOTES & TERMS:', style: pw.TextStyle(
                      fontWeight: pw.FontWeight.bold,
                      fontSize: 12,
                      color: PdfColor.fromHex('#4a5568'),
                    )),
                    pw.SizedBox(height: 8),
                    pw.Text(invoice.notes!),
                  ],
                ),
              ),
            ],
          ],
        );
      },
    );
  }

  pw.Widget _buildItemsTable(List<InvoiceItem> items) {
    return pw.Table(
      border: pw.TableBorder.all(color: PdfColor.fromHex('#e2e8f0')),
      children: [
        // Header
        pw.TableRow(
          decoration: pw.BoxDecoration(color: PdfColor.fromHex('#f8fafc')),
          children: [
            pw.Padding(
              padding: const pw.EdgeInsets.all(8),
              child: pw.Text('Item', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
            ),
            pw.Padding(
              padding: const pw.EdgeInsets.all(8),
              child: pw.Text('Qty', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
            ),
            pw.Padding(
              padding: const pw.EdgeInsets.all(8),
              child: pw.Text('Rate', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
            ),
            pw.Padding(
              padding: const pw.EdgeInsets.all(8),
              child: pw.Text('Amount', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
            ),
          ],
        ),
        // Items
        ...items.map((item) => pw.TableRow(
          children: [
            pw.Padding(
              padding: const pw.EdgeInsets.all(8),
              child: pw.Text(item.itemName),
            ),
            pw.Padding(
              padding: const pw.EdgeInsets.all(8),
              child: pw.Text('${item.quantity}'),
            ),
            pw.Padding(
              padding: const pw.EdgeInsets.all(8),
              child: pw.Text('₹${item.rate.toStringAsFixed(2)}'),
            ),
            pw.Padding(
              padding: const pw.EdgeInsets.all(8),
              child: pw.Text('₹${item.amount.toStringAsFixed(2)}'),
            ),
          ],
        )).toList(),
      ],
    );
  }

  pw.Widget _buildTotalSection(Invoice invoice) {
    // Calculate subtotal from total and GST
    final subtotal = invoice.total / (1 + (invoice.gst / 100));
    final gstAmount = invoice.total - subtotal;
    
    return pw.Align(
      alignment: pw.Alignment.centerRight,
      child: pw.Container(
        width: 200,
        child: pw.Column(
          children: [
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text('Subtotal:'),
                pw.Text('₹${subtotal.toStringAsFixed(2)}'),
              ],
            ),
            pw.SizedBox(height: 5),
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text('GST (${invoice.gst}%):'),
                pw.Text('₹${gstAmount.toStringAsFixed(2)}'),
              ],
            ),
            pw.Container(
              height: 1,
              color: PdfColor.fromHex('#e2e8f0'),
              margin: const pw.EdgeInsets.symmetric(vertical: 8),
            ),
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text('Total:', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                pw.Text('₹${invoice.total.toStringAsFixed(2)}', 
                  style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> downloadPdf(Invoice invoice, InvoiceTemplate template) async {
    final pdfData = await generateInvoicePdf(invoice, template);
    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdfData,
      name: 'Invoice_${invoice.invoiceNo}_${template.name}',
    );
  }

  Future<void> sharePdf(Invoice invoice, InvoiceTemplate template) async {
    final pdfData = await generateInvoicePdf(invoice, template);
    final tempDir = await getTemporaryDirectory();
    final file = File('${tempDir.path}/Invoice_${invoice.invoiceNo}_${template.name}.pdf');
    await file.writeAsBytes(pdfData);
    
    await Share.shareXFiles(
      [XFile(file.path)],
      text: 'Invoice #${invoice.invoiceNo}',
      subject: 'Invoice #${invoice.invoiceNo}',
    );
  }

  // Helper method to convert numbers to words
  String _numberToWords(int number) {
    if (number == 0) return 'Zero';
    
    List<String> ones = ['', 'One', 'Two', 'Three', 'Four', 'Five', 'Six', 'Seven', 'Eight', 'Nine', 'Ten', 'Eleven', 'Twelve', 'Thirteen', 'Fourteen', 'Fifteen', 'Sixteen', 'Seventeen', 'Eighteen', 'Nineteen'];
    List<String> tens = ['', '', 'Twenty', 'Thirty', 'Forty', 'Fifty', 'Sixty', 'Seventy', 'Eighty', 'Ninety'];
    
    String result = '';
    
    if (number >= 100000) {
      int lakhs = number ~/ 100000;
      result += '${ones[lakhs]} Lakh ';
      number %= 100000;
    }
    
    if (number >= 1000) {
      int thousands = number ~/ 1000;
      if (thousands >= 20) {
        result += '${tens[thousands ~/ 10]} ';
        if (thousands % 10 != 0) result += '${ones[thousands % 10]} ';
      } else {
        result += '${ones[thousands]} ';
      }
      result += 'Thousand ';
      number %= 1000;
    }
    
    if (number >= 100) {
      result += '${ones[number ~/ 100]} Hundred ';
      number %= 100;
    }
    
    if (number >= 20) {
      result += '${tens[number ~/ 10]} ';
      if (number % 10 != 0) result += '${ones[number % 10]} ';
    } else if (number > 0) {
      result += '${ones[number]} ';
    }
    
    return result.trim();
  }
}
