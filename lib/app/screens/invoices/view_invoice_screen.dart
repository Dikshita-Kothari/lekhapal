import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../components/app_header.dart';
import '../../components/app_button.dart';
import '../../components/template_selection_dialog.dart';
import '../../theme/app_theme.dart';
import '../../providers/theme_provider.dart';
import '../../controllers/invoice_controller.dart';
import '../../controllers/template_controller.dart';
import '../../models/Invoice.dart';
import '../../models/InvoiceItem.dart';
import '../../models/client.dart';
import '../../models/transport.dart';
import '../../services/pdf_service.dart';

class ViewInvoiceScreen extends StatefulWidget {
  final Invoice invoice;

  const ViewInvoiceScreen({
    Key? key,
    required this.invoice,
  }) : super(key: key);

  @override
  State<ViewInvoiceScreen> createState() => _ViewInvoiceScreenState();
}

class _ViewInvoiceScreenState extends State<ViewInvoiceScreen> {
  late InvoiceController _invoiceController;
  List<InvoiceItem> _invoiceItems = [];
  Client? _client;
  Transport? _transport;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _invoiceController = Get.find<InvoiceController>();
    _loadInvoiceData();
  }

  void _loadInvoiceData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // Load invoice items
      _invoiceItems = await _invoiceController.getInvoiceItems(widget.invoice.id!);
      
      // Load client data
      _client = _invoiceController.clients.firstWhereOrNull((c) => c.id == widget.invoice.clientId);
      
      // Load transport data if exists
      if (widget.invoice.transportId != null) {
        _transport = _invoiceController.transports.firstWhereOrNull((t) => t.id == widget.invoice.transportId);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading invoice data: $e'),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _toggleTheme() {
    final themeProvider = ThemeProvider.of(context);
    if (themeProvider != null) {
      themeProvider.toggleTheme();
    }
  }

  void _editInvoice() async {
    final result = await Navigator.pushNamed(
      context,
      '/createInvoice',
      arguments: widget.invoice,
    );
    if (result == true) {
      Navigator.pop(context, true); // Return to list with refresh signal
    }
  }

  void _deleteInvoice() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Delete Invoice'),
          content: Text('Are you sure you want to delete invoice ${widget.invoice.invoiceNo}?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Delete', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      final success = await _invoiceController.deleteInvoice(widget.invoice.id!);
      if (success) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Invoice deleted successfully'),
              backgroundColor: AppTheme.successStart,
            ),
          );
        }
        Navigator.pop(context, true); // Return to list with refresh signal
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('Failed to delete invoice'),
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
          );
        }
      }
    }
  }

  void _downloadInvoice() async {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return TemplateSelectionDialog(
          title: 'Download Invoice',
          actionText: 'Download PDF',
          invoice: widget.invoice,
          onTemplateSelected: (template) async {
            try {
              final pdfService = Get.find<PdfService>();
              await pdfService.downloadPdf(widget.invoice, template);
              
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Invoice downloaded with ${template.name} template'),
                    backgroundColor: AppTheme.successStart,
                  ),
                );
              }
            } catch (e) {
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Failed to download invoice: $e'),
                    backgroundColor: Theme.of(context).colorScheme.error,
                  ),
                );
              }
            }
          },
        );
      },
    );
  }

  void _printInvoice() {
    // Simulate print
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Invoice sent to printer!'),
          backgroundColor: AppTheme.successStart,
        ),
      );
    }
  }

  void _shareInvoice() async {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return TemplateSelectionDialog(
          title: 'Share Invoice',
          actionText: 'Share PDF',
          invoice: widget.invoice,
          onTemplateSelected: (template) async {
            try {
              final pdfService = Get.find<PdfService>();
              await pdfService.sharePdf(widget.invoice, template);
              
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Invoice shared with ${template.name} template'),
                    backgroundColor: AppTheme.successStart,
                  ),
                );
              }
            } catch (e) {
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Failed to share invoice: $e'),
                    backgroundColor: Theme.of(context).colorScheme.error,
                  ),
                );
              }
            }
          },
        );
      },
    );
  }

  void _markAsPaid() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Mark as Paid'),
          content: const Text('Are you sure you want to mark this invoice as paid?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Mark as Paid'),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      final updatedInvoice = widget.invoice.copyWith(status: 'paid');
      final success = await _invoiceController.updateInvoice(updatedInvoice, _invoiceItems);
      
      if (success) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Invoice marked as paid'),
              backgroundColor: AppTheme.successStart,
            ),
          );
        }
        Navigator.pop(context, true); // Return to list with refresh signal
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('Failed to update invoice status'),
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        body: SafeArea(
          child: Column(
            children: [
              AppHeader(
                title: 'Invoice Details',
                showBackButton: true,
                isDarkMode: ThemeProvider.of(context)?.isDarkMode ?? false,
                showThemeToggle: false,
                showProfile: false,
                showLogout: false,
              ),
              const Expanded(
                child: Center(child: CircularProgressIndicator()),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            AppHeader(
              title: 'Invoice Details',
              showBackButton: true,
              isDarkMode: ThemeProvider.of(context)?.isDarkMode ?? false,
              showThemeToggle: false,
              showProfile: false,
              showLogout: false,
            ),
            
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppTheme.spacingXl),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Invoice Header
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(AppTheme.spacingXxl),
                      decoration: BoxDecoration(
                        gradient: AppTheme.primaryGradient,
                        borderRadius: BorderRadius.circular(AppTheme.borderRadiusLarge),
                        boxShadow: [AppTheme.getShadow(context)],
                      ),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'INVOICE',
                                    style: TextStyle(
                                      fontSize: AppTheme.fontSizeXl,
                                      fontWeight: AppTheme.fontWeightBold,
                                      color: Colors.white,
                                    ),
                                  ),
                                  const SizedBox(height: AppTheme.spacingXs),
                                  Text(
                                    widget.invoice.invoiceNo,
                                    style: const TextStyle(
                                      fontSize: AppTheme.fontSizeMd,
                                      color: Colors.white70,
                                    ),
                                  ),
                                ],
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppTheme.spacingLg,
                                  vertical: AppTheme.spacingXs,
                                ),
                                decoration: BoxDecoration(
                                  color: _getStatusColor(widget.invoice.status).withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(AppTheme.borderRadiusSmall),
                                  border: Border.all(
                                    color: _getStatusColor(widget.invoice.status),
                                    width: 1,
                                  ),
                                ),
                                child: Text(
                                  widget.invoice.status.toUpperCase(),
                                  style: TextStyle(
                                    fontSize: AppTheme.fontSizeXs,
                                    fontWeight: AppTheme.fontWeightSemiBold,
                                    color: _getStatusColor(widget.invoice.status),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppTheme.spacingLg),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Date:',
                                    style: TextStyle(
                                      fontSize: AppTheme.fontSizeSm,
                                      color: Colors.white70,
                                    ),
                                  ),
                                  Text(
                                    widget.invoice.date,
                                    style: const TextStyle(
                                      fontSize: AppTheme.fontSizeMd,
                                      fontWeight: AppTheme.fontWeightSemiBold,
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  const Text(
                                    'Due Date:',
                                    style: TextStyle(
                                      fontSize: AppTheme.fontSizeSm,
                                      color: Colors.white70,
                                    ),
                                  ),
                                  Text(
                                    widget.invoice.dueDate ?? 'Not Set',
                                    style: const TextStyle(
                                      fontSize: AppTheme.fontSizeMd,
                                      fontWeight: AppTheme.fontWeightSemiBold,
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    
                    const SizedBox(height: AppTheme.spacingXl),
                    
                    // Client Information
                    _buildSectionCard(
                      'Bill To',
                      [
                        Text(
                          _client?.name ?? 'Unknown Client',
                          style: TextStyle(
                            fontSize: AppTheme.fontSizeLg,
                            fontWeight: AppTheme.fontWeightSemiBold,
                            color: AppTheme.getTextColor(context),
                          ),
                        ),
                        const SizedBox(height: AppTheme.spacingXs),
                        Text(
                          _client?.email ?? '',
                          style: TextStyle(
                            fontSize: AppTheme.fontSizeSm,
                            color: AppTheme.getSecondaryTextColor(context),
                          ),
                        ),
                        if (_client?.mobileNo != null) ...[
                          const SizedBox(height: AppTheme.spacingXs),
                          Text(
                            _client!.mobileNo ?? '',
                            style: TextStyle(
                              fontSize: AppTheme.fontSizeSm,
                              color: AppTheme.getSecondaryTextColor(context),
                            ),
                          ),
                        ],
                        if (_client?.address != null) ...[
                          const SizedBox(height: AppTheme.spacingXs),
                          Text(
                            _client!.address ?? '',
                            style: TextStyle(
                              fontSize: AppTheme.fontSizeSm,
                              color: AppTheme.getSecondaryTextColor(context),
                            ),
                          ),
                        ],
                      ],
                    ),
                    
                    if (_transport != null) ...[
                      const SizedBox(height: AppTheme.spacingLg),
                      
                      // Transport Information
                      _buildSectionCard(
                        'Transport Details',
                        [
                          Text(
                            _transport!.name,
                            style: TextStyle(
                              fontSize: AppTheme.fontSizeLg,
                              fontWeight: AppTheme.fontWeightSemiBold,
                              color: AppTheme.getTextColor(context),
                            ),
                          ),
                          const SizedBox(height: AppTheme.spacingXs),
                          Text(
                            'Vehicle No: ${_transport!.no}',
                            style: TextStyle(
                              fontSize: AppTheme.fontSizeSm,
                              color: AppTheme.getSecondaryTextColor(context),
                            ),
                          ),
                        ],
                      ),
                    ],
                    
                    const SizedBox(height: AppTheme.spacingLg),
                    
                    // Invoice Items
                    _buildSectionCard(
                      'Items',
                      [
                        ..._invoiceItems.map((item) {
                          return Container(
                            margin: const EdgeInsets.only(bottom: AppTheme.spacingMd),
                            padding: const EdgeInsets.all(AppTheme.spacingLg),
                            decoration: BoxDecoration(
                              color: AppTheme.getCardColor(context),
                              borderRadius: BorderRadius.circular(AppTheme.borderRadiusSmall),
                              border: Border.all(color: AppTheme.getBorderColor(context)),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        item.itemName,
                                        style: TextStyle(
                                          fontSize: AppTheme.fontSizeMd,
                                          fontWeight: AppTheme.fontWeightSemiBold,
                                          color: AppTheme.getTextColor(context),
                                        ),
                                      ),
                                    ),
                                    Text(
                                      '₹${item.amount.toStringAsFixed(2)}',
                                      style: const TextStyle(
                                        fontSize: AppTheme.fontSizeLg,
                                        fontWeight: AppTheme.fontWeightBold,
                                        color: AppTheme.primaryStart,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: AppTheme.spacingXs),
                                Text(
                                  item.productId != null ? 'Product Item' : 'Custom Item',
                                  style: TextStyle(
                                    fontSize: AppTheme.fontSizeSm,
                                    color: AppTheme.getSecondaryTextColor(context),
                                  ),
                                ),
                                const SizedBox(height: AppTheme.spacingSm),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'Qty: ${item.quantity}',
                                      style: TextStyle(
                                        fontSize: AppTheme.fontSizeSm,
                                        color: AppTheme.getSecondaryTextColor(context),
                                      ),
                                    ),
                                    Text(
                                      '₹${item.rate.toStringAsFixed(2)} each',
                                      style: TextStyle(
                                        fontSize: AppTheme.fontSizeSm,
                                        color: AppTheme.getSecondaryTextColor(context),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ],
                    ),
                    
                    const SizedBox(height: AppTheme.spacingLg),
                    
                    // Invoice Summary
                    _buildSectionCard(
                      'Summary',
                      [
                        _buildSummaryRow('Subtotal', '₹${_calculateSubtotal().toStringAsFixed(2)}'),
                        _buildSummaryRow('GST (${widget.invoice.gst}%)', '₹${_calculateGST().toStringAsFixed(2)}'),
                        const Divider(),
                        _buildSummaryRow('Total', '₹${widget.invoice.total.toStringAsFixed(2)}', isTotal: true),
                      ],
                    ),
                    
                    if (widget.invoice.notes != null && widget.invoice.notes!.isNotEmpty) ...[
                      const SizedBox(height: AppTheme.spacingLg),
                      
                      // Notes
                      _buildSectionCard(
                        'Notes',
                        [
                          Text(
                            widget.invoice.notes!,
                            style: TextStyle(
                              fontSize: AppTheme.fontSizeSm,
                              color: AppTheme.getTextColor(context),
                            ),
                          ),
                        ],
                      ),
                    ],
                    
                    const SizedBox(height: AppTheme.spacingXl),
                    
                    // Action Buttons
                    Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: AppButton(
                                text: 'Edit Invoice',
                                onPressed: _editInvoice,
                                gradient: AppTheme.primaryGradient,
                              ),
                            ),
                            const SizedBox(width: AppTheme.spacingLg),
                            Expanded(
                              child: AppButton(
                                text: 'Delete',
                                onPressed: _deleteInvoice,
                                gradient: AppTheme.warningGradient,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppTheme.spacingLg),
                        AppButton(
                          text: 'Download PDF',
                          onPressed: () => _downloadInvoice(),
                          gradient: AppTheme.primaryGradient,
                          fullWidth: true,
                        ),
                        const SizedBox(height: AppTheme.spacingMd),
                        AppButton(
                          text: 'Share Invoice',
                          onPressed: () => _shareInvoice(),
                          gradient: AppTheme.secondaryGradient,
                          fullWidth: true,
                        ),
                        if (widget.invoice.status != 'paid') ...[
                          const SizedBox(height: AppTheme.spacingLg),
                          SizedBox(
                            width: double.infinity,
                            child: AppButton(
                              text: 'Mark as Paid',
                              onPressed: _markAsPaid,
                              gradient: AppTheme.successGradient,
                            ),
                          ),
                        ],
                      ],
                    ),
                    
                    const SizedBox(height: AppTheme.spacingXl),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  double _calculateSubtotal() {
    return _invoiceItems.fold(0.0, (sum, item) => sum + item.amount);
  }

  double _calculateGST() {
    final subtotal = _calculateSubtotal();
    return subtotal * (widget.invoice.gst / 100);
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'paid':
        return Colors.green;
      case 'sent':
        return Colors.blue;
      case 'pending':
        return Colors.orange;
      case 'draft':
        return Colors.grey;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  Widget _buildSectionCard(String title, List<Widget> children) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppTheme.spacingXxl),
      decoration: BoxDecoration(
        color: AppTheme.getCardColor(context),
        borderRadius: BorderRadius.circular(AppTheme.borderRadiusLarge),
        border: Border.all(color: AppTheme.getBorderColor(context)),
        boxShadow: [AppTheme.getShadow(context)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: AppTheme.fontSizeLg,
              fontWeight: AppTheme.fontWeightSemiBold,
              color: AppTheme.getTextColor(context),
            ),
          ),
          const SizedBox(height: AppTheme.spacingLg),
          ...children,
        ],
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value, {bool isTotal = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppTheme.spacingXs),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: isTotal ? AppTheme.fontSizeMd : AppTheme.fontSizeSm,
              fontWeight: isTotal ? AppTheme.fontWeightSemiBold : AppTheme.fontWeightMedium,
              color: AppTheme.getTextColor(context),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: isTotal ? AppTheme.fontSizeLg : AppTheme.fontSizeMd,
              fontWeight: isTotal ? AppTheme.fontWeightBold : AppTheme.fontWeightSemiBold,
              color: isTotal ? AppTheme.primaryStart : AppTheme.getTextColor(context),
            ),
          ),
        ],
      ),
    );
  }
}
