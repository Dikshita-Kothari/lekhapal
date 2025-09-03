import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../components/app_header.dart';
import '../../components/app_button.dart';
import '../../theme/app_theme.dart';
import '../../providers/theme_provider.dart';

class ViewInvoiceScreen extends StatefulWidget {
  final Map<String, dynamic> invoice;

  const ViewInvoiceScreen({
    Key? key,
    required this.invoice,
  }) : super(key: key);

  @override
  State<ViewInvoiceScreen> createState() => _ViewInvoiceScreenState();
}

class _ViewInvoiceScreenState extends State<ViewInvoiceScreen> {
  void _toggleTheme() {
    final themeProvider = ThemeProvider.of(context);
    if (themeProvider != null) {
      themeProvider.toggleTheme();
    }
  }

  void _editInvoice() {
    Navigator.pushNamed(
      context,
      '/edit-invoice',
      arguments: {'invoice': widget.invoice},
    ).then((result) {
      if (result != null) {
        setState(() {
          // Update invoice data if edited
        });
      }
    });
  }

  void _downloadInvoice() {
    // Simulate download
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Invoice downloaded successfully!'),
        backgroundColor: AppTheme.successStart,
      ),
    );
  }

  void _printInvoice() {
    // Simulate print
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Invoice sent to printer!'),
        backgroundColor: AppTheme.successStart,
      ),
    );
  }

  void _shareInvoice() {
    // Simulate share
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Invoice shared successfully!'),
        backgroundColor: AppTheme.successStart,
      ),
    );
  }

  void _markAsPaid() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Mark as Paid'),
          content: const Text('Are you sure you want to mark this invoice as paid?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                setState(() {
                  widget.invoice['status'] = 'paid';
                });
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Invoice marked as paid'),
                    backgroundColor: AppTheme.successStart,
                  ),
                );
              },
              child: const Text('Mark as Paid'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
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
                                    widget.invoice['invoiceNumber'] ?? 'N/A',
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
                                  color: _getStatusColor(widget.invoice['status']).withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(AppTheme.borderRadiusSmall),
                                  border: Border.all(
                                    color: _getStatusColor(widget.invoice['status']),
                                    width: 1,
                                  ),
                                ),
                                child: Text(
                                  widget.invoice['status']?.toUpperCase() ?? 'UNKNOWN',
                                  style: TextStyle(
                                    fontSize: AppTheme.fontSizeXs,
                                    fontWeight: AppTheme.fontWeightSemiBold,
                                    color: _getStatusColor(widget.invoice['status']),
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
                                    widget.invoice['date'] ?? 'N/A',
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
                                    widget.invoice['dueDate'] ?? 'N/A',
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
                          widget.invoice['clientName'] ?? 'Unknown Client',
                          style: TextStyle(
                            fontSize: AppTheme.fontSizeLg,
                            fontWeight: AppTheme.fontWeightSemiBold,
                            color: AppTheme.getTextColor(context),
                          ),
                        ),
                        const SizedBox(height: AppTheme.spacingXs),
                        Text(
                          widget.invoice['clientEmail'] ?? '',
                          style: TextStyle(
                            fontSize: AppTheme.fontSizeSm,
                            color: AppTheme.getSecondaryTextColor(context),
                          ),
                        ),
                        if (widget.invoice['clientPhone'] != null) ...[
                          const SizedBox(height: AppTheme.spacingXs),
                          Text(
                            widget.invoice['clientPhone'],
                            style: TextStyle(
                              fontSize: AppTheme.fontSizeSm,
                              color: AppTheme.getSecondaryTextColor(context),
                            ),
                          ),
                        ],
                      ],
                    ),
                    
                    const SizedBox(height: AppTheme.spacingLg),
                    
                    // Invoice Items
                    _buildSectionCard(
                      'Items',
                      [
                        ...(widget.invoice['items'] as List<Map<String, dynamic>>? ?? []).map((item) {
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
                                        item['name'] ?? 'Unknown Item',
                                        style: TextStyle(
                                          fontSize: AppTheme.fontSizeMd,
                                          fontWeight: AppTheme.fontWeightSemiBold,
                                          color: AppTheme.getTextColor(context),
                                        ),
                                      ),
                                    ),
                                    Text(
                                      '\$${item['total']?.toStringAsFixed(2) ?? '0.00'}',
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
                                  item['description'] ?? '',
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
                                      'Qty: ${item['quantity'] ?? 1}',
                                      style: TextStyle(
                                        fontSize: AppTheme.fontSizeSm,
                                        color: AppTheme.getSecondaryTextColor(context),
                                      ),
                                    ),
                                    Text(
                                      '\$${item['price']?.toStringAsFixed(2) ?? '0.00'} each',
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
                        _buildSummaryRow('Subtotal', '\$${widget.invoice['subtotal']?.toStringAsFixed(2) ?? '0.00'}'),
                        _buildSummaryRow('Tax (${widget.invoice['taxRate'] ?? 0}%)', '\$${widget.invoice['tax']?.toStringAsFixed(2) ?? '0.00'}'),
                        const Divider(),
                        _buildSummaryRow('Total', '\$${widget.invoice['total']?.toStringAsFixed(2) ?? '0.00'}', isTotal: true),
                      ],
                    ),
                    
                    if (widget.invoice['notes'] != null && widget.invoice['notes'].isNotEmpty) ...[
                      const SizedBox(height: AppTheme.spacingLg),
                      
                      // Notes
                      _buildSectionCard(
                        'Notes',
                        [
                          Text(
                            widget.invoice['notes'],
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
                                text: 'Download',
                                onPressed: _downloadInvoice,
                                gradient: AppTheme.successGradient,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppTheme.spacingLg),
                        Row(
                          children: [
                            Expanded(
                              child: AppButton(
                                text: 'Print',
                                onPressed: _printInvoice,
                                gradient: AppTheme.warningGradient,
                              ),
                            ),
                            const SizedBox(width: AppTheme.spacingLg),
                            Expanded(
                              child: AppButton(
                                text: 'Share',
                                onPressed: _shareInvoice,
                                gradient: AppTheme.secondaryGradient,
                              ),
                            ),
                          ],
                        ),
                        if (widget.invoice['status'] != 'paid') ...[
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

  Color _getStatusColor(String? status) {
    switch (status?.toLowerCase()) {
      case 'paid':
        return Colors.green;
      case 'pending':
        return Colors.orange;
      case 'overdue':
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
