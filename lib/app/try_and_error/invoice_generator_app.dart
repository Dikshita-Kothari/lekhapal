import 'package:flutter/material.dart' hide BackButton, FloatingActionButton;
import 'invoice_generator_theme.dart';
import 'invoice_generator_components.dart' hide SplashScreen;
import 'package:lekhapal/app/presentation/views/splash_screen.dart';

void main() {
  runApp(InvoiceGeneratorApp());
}

class InvoiceGeneratorApp extends StatefulWidget {
  const InvoiceGeneratorApp({Key? key}) : super(key: key);

  @override
  State<InvoiceGeneratorApp> createState() => _InvoiceGeneratorAppState();
}

class _InvoiceGeneratorAppState extends State<InvoiceGeneratorApp> {
  bool isDarkMode = true;
  bool showSplash = true;

  @override
  void initState() {
    super.initState();
    // Show splash for 2 seconds
    Future.delayed(const Duration(milliseconds: 2590), () {
      if (mounted) {
        setState(() {
          showSplash = false;
        });
      }
    });
  }

  void toggleTheme() {
    setState(() {
      isDarkMode = !isDarkMode;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Invoice Generator',
      theme: InvoiceGeneratorTheme.lightTheme,
      darkTheme: InvoiceGeneratorTheme.darkTheme,
      themeMode: isDarkMode ? ThemeMode.dark : ThemeMode.light,
      home: showSplash
          ?  SplashScreen()
          :  DashboardScreen(),
    );
  }
}

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({Key? key}) : super(key: key);

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  bool isDarkMode = false;

  void toggleTheme() {
    setState(() {
      isDarkMode = !isDarkMode;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(InvoiceGeneratorTheme.spacingXl),
          child: SingleChildScrollView(
            child: Column(
              children: [
                AppHeader(
                  title: 'Dashboard',
                  onThemeToggle: toggleTheme,
                  isDarkMode: isDarkMode,
                ),
                const SizedBox(height: InvoiceGeneratorTheme.spacingXxxl),

                // Quick Stats
                GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 2,
                  crossAxisSpacing: InvoiceGeneratorTheme.spacingLg,
                  mainAxisSpacing: InvoiceGeneratorTheme.spacingLg,
                  childAspectRatio: 2.5,
                  children: const [
                    StatCard(number: '12', label: 'Total Clients'),
                    StatCard(number: '8', label: 'Active Invoices'),
                    StatCard(number: '\$2,450', label: 'Monthly Revenue'),
                    StatCard(number: '3', label: 'Pending Payments'),
                  ],
                ),

                const SizedBox(height: InvoiceGeneratorTheme.spacingXxxl),

                // Dashboard Grid
                GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 2,
                  crossAxisSpacing: InvoiceGeneratorTheme.spacingXl,
                  mainAxisSpacing: InvoiceGeneratorTheme.spacingXl,
                  childAspectRatio: 1.2,
                  children: [
                    DashboardCard(
                      icon: '👥',
                      title: 'Clients',
                      subtitle: 'Manage your clients',
                      gradient: InvoiceGeneratorTheme.primaryGradient,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const ClientListScreen()),
                      ),
                    ),
                    DashboardCard(
                      icon: '🚛',
                      title: 'Transport',
                      subtitle: 'Shipping details',
                      gradient: InvoiceGeneratorTheme.secondaryGradient,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const TransportListScreen()),
                      ),
                    ),
                    DashboardCard(
                      icon: '📋',
                      title: 'Invoices',
                      subtitle: 'View all invoices',
                      gradient: InvoiceGeneratorTheme.successGradient,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const InvoiceListScreen()),
                      ),
                    ),
                    DashboardCard(
                      icon: '📦',
                      title: 'Items',
                      subtitle: 'Product catalog',
                      gradient: InvoiceGeneratorTheme.warningGradient,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const ItemListScreen()),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class ClientListScreen extends StatelessWidget {
  const ClientListScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(InvoiceGeneratorTheme.spacingXl),
          child: Column(
            children: [
              AppHeader(
                title: 'Clients',
                leading: BackButton(
                  onPressed: () => Navigator.pop(context),
                ),
              ),
              const SizedBox(height: InvoiceGeneratorTheme.spacingXxxl),

              Expanded(
                child: Column(
                  children: [
                    ListItem(
                      title: 'ABC Corporation',
                      subtitle: 'contact@abc.com • +1 234-567-8900',
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const ClientDetailScreen()),
                      ),
                    ),
                    ListItem(
                      title: 'XYZ Industries',
                      subtitle: 'info@xyz.com • +1 987-654-3210',
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const ClientDetailScreen()),
                      ),
                    ),
                    ListItem(
                      title: 'Tech Solutions Ltd',
                      subtitle: 'hello@techsol.com • +1 555-123-4567',
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const ClientDetailScreen()),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const AddClientScreen()),
        ),
      ),
    );
  }
}

class TransportListScreen extends StatelessWidget {
  const TransportListScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(InvoiceGeneratorTheme.spacingXl),
          child: Column(
            children: [
              AppHeader(
                title: 'Transport',
                leading: BackButton(
                  onPressed: () => Navigator.pop(context),
                ),
              ),
              const SizedBox(height: InvoiceGeneratorTheme.spacingXxxl),

              Expanded(
                child: Column(
                  children: [
                    ListItem(
                      title: 'Fast Express',
                      subtitle: 'Next day delivery • \$15.99',
                      status: 'Active',
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const TransportDetailScreen()),
                      ),
                    ),
                    ListItem(
                      title: 'Standard Shipping',
                      subtitle: '3-5 business days • \$8.99',
                      status: 'Available',
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const TransportDetailScreen()),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const AddTransportScreen()),
        ),
      ),
    );
  }
}

class InvoiceListScreen extends StatelessWidget {
  const InvoiceListScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(InvoiceGeneratorTheme.spacingXl),
          child: Column(
            children: [
              AppHeader(
                title: 'Invoices',
                leading: BackButton(
                  onPressed: () => Navigator.pop(context),
                ),
              ),
              const SizedBox(height: InvoiceGeneratorTheme.spacingXxxl),

              Expanded(
                child: Column(
                  children: [
                    ListItem(
                      title: 'INV-2024-001',
                      subtitle: 'ABC Corporation • \$1,250.00 • Jan 15, 2024',
                      status: 'Paid',
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const InvoiceDetailScreen()),
                      ),
                    ),
                    ListItem(
                      title: 'INV-2024-002',
                      subtitle: 'XYZ Industries • \$850.00 • Jan 20, 2024',
                      status: 'Pending',
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const InvoiceDetailScreen()),
                      ),
                    ),
                    ListItem(
                      title: 'INV-2024-003',
                      subtitle: 'Tech Solutions Ltd • \$2,100.00 • Jan 10, 2024',
                      status: 'Overdue',
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const InvoiceDetailScreen()),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const CreateInvoiceScreen()),
        ),
      ),
    );
  }
}

class ItemListScreen extends StatelessWidget {
  const ItemListScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(InvoiceGeneratorTheme.spacingXl),
          child: Column(
            children: [
              AppHeader(
                title: 'Items',
                leading: BackButton(
                  onPressed: () => Navigator.pop(context),
                ),
              ),
              const SizedBox(height: InvoiceGeneratorTheme.spacingXxxl),

              Expanded(
                child: Column(
                  children: [
                    ListItem(
                      title: 'Web Development',
                      subtitle: '\$75.00 per hour • Service',
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const ItemDetailScreen()),
                      ),
                    ),
                    ListItem(
                      title: 'Logo Design',
                      subtitle: '\$300.00 • Fixed Price',
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const ItemDetailScreen()),
                      ),
                    ),
                    ListItem(
                      title: 'Consultation',
                      subtitle: '\$150.00 per session • Service',
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const ItemDetailScreen()),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const AddItemScreen()),
        ),
      ),
    );
  }
}

// Detail Screens
class ClientDetailScreen extends StatelessWidget {
  const ClientDetailScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(InvoiceGeneratorTheme.spacingXl),
          child: Column(
            children: [
              AppHeader(
                title: 'Client Details',
                leading: BackButton(
                  onPressed: () => Navigator.pop(context),
                ),
              ),
              const SizedBox(height: InvoiceGeneratorTheme.spacingXxxl),

              DetailCard(
                title: '',
                rows: [
                  DetailRow(label: 'Company', value: 'ABC Corporation'),
                  DetailRow(label: 'Contact Person', value: 'John Smith'),
                  DetailRow(label: 'Email', value: 'contact@abc.com'),
                  DetailRow(label: 'Phone', value: '+1 234-567-8900'),
                  DetailRow(label: 'Address', value: '123 Business St, City, State 12345'),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class TransportDetailScreen extends StatelessWidget {
  const TransportDetailScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(InvoiceGeneratorTheme.spacingXl),
          child: Column(
            children: [
              AppHeader(
                title: 'Transport Details',
                leading: BackButton(
                  onPressed: () => Navigator.pop(context),
                ),
              ),
              const SizedBox(height: InvoiceGeneratorTheme.spacingXxxl),

              DetailCard(
                title: '',
                rows: [
                  DetailRow(label: 'Name', value: 'Fast Express'),
                  DetailRow(label: 'Delivery Time', value: 'Next day delivery'),
                  DetailRow(label: 'Cost', value: '\$15.99'),
                  DetailRow(label: 'Status', value: 'Active'),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ItemDetailScreen extends StatelessWidget {
  const ItemDetailScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(InvoiceGeneratorTheme.spacingXl),
          child: Column(
            children: [
              AppHeader(
                title: 'Item Details',
                leading: BackButton(
                  onPressed: () => Navigator.pop(context),
                ),
              ),
              const SizedBox(height: InvoiceGeneratorTheme.spacingXxxl),

              DetailCard(
                title: '',
                rows: [
                  DetailRow(label: 'Name', value: 'Web Development'),
                  DetailRow(label: 'Price', value: '\$75.00'),
                  DetailRow(label: 'Unit', value: 'per hour'),
                  DetailRow(label: 'Type', value: 'Service'),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class InvoiceDetailScreen extends StatelessWidget {
  const InvoiceDetailScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(InvoiceGeneratorTheme.spacingXl),
          child: Column(
            children: [
              AppHeader(
                title: 'Invoice Details',
                leading: BackButton(
                  onPressed: () => Navigator.pop(context),
                ),
              ),
              const SizedBox(height: InvoiceGeneratorTheme.spacingXxxl),

              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      DetailCard(
                        title: '',
                        rows: [
                          DetailRow(label: 'Invoice Number', value: 'INV-2024-001'),
                          DetailRow(label: 'Client', value: 'ABC Corporation'),
                          DetailRow(label: 'Date', value: 'January 15, 2024'),
                          DetailRow(label: 'Due Date', value: 'February 15, 2024'),
                          DetailRow(label: 'Status', value: 'Paid'),
                        ],
                      ),

                      const SizedBox(height: InvoiceGeneratorTheme.spacingXl),

                      DetailCard(
                        title: 'Items',
                        rows: [
                          DetailRow(label: 'Web Development', value: '\$750.00'),
                          DetailRow(label: 'Logo Design', value: '\$300.00'),
                          DetailRow(label: 'Consultation', value: '\$300.00'),
                          DetailRow(label: 'Subtotal', value: '\$1,350.00'),
                          DetailRow(label: 'Tax (10%)', value: '\$135.00'),
                          DetailRow(label: 'Total', value: '\$1,485.00', isTotal: true),
                        ],
                      ),

                      const SizedBox(height: InvoiceGeneratorTheme.spacingXl),

                      SuccessButton(
                        text: '🖨️ Print Invoice',
                        onPressed: () {
                          // Print functionality would go here
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Printing invoice...')),
                          );
                        },
                      ),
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
}

// Add/Edit Screens
class AddClientScreen extends StatelessWidget {
  const AddClientScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(InvoiceGeneratorTheme.spacingXl),
          child: Column(
            children: [
              AppHeader(
                title: 'Add Client',
                leading: BackButton(
                  onPressed: () => Navigator.pop(context),
                ),
              ),
              const SizedBox(height: InvoiceGeneratorTheme.spacingXxxl),

              Expanded(
                child: FormContainer(
                  children: [
                    FormGroup(
                      label: 'Company Name',
                      child: TextField(
                        decoration: const InputDecoration(
                          hintText: 'Enter company name',
                        ),
                      ),
                    ),
                    FormGroup(
                      label: 'Contact Person',
                      child: TextField(
                        decoration: const InputDecoration(
                          hintText: 'Enter contact person',
                        ),
                      ),
                    ),
                    FormGroup(
                      label: 'Email',
                      child: TextField(
                        decoration: const InputDecoration(
                          hintText: 'Enter email address',
                        ),
                      ),
                    ),
                    FormGroup(
                      label: 'Phone',
                      child: TextField(
                        decoration: const InputDecoration(
                          hintText: 'Enter phone number',
                        ),
                      ),
                    ),
                    FormGroup(
                      label: 'Address',
                      child: TextField(
                        maxLines: 3,
                        decoration: const InputDecoration(
                          hintText: 'Enter address',
                        ),
                      ),
                    ),
                    PrimaryButton(
                      text: 'Save Client',
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class AddTransportScreen extends StatelessWidget {
  const AddTransportScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(InvoiceGeneratorTheme.spacingXl),
          child: Column(
            children: [
              AppHeader(
                title: 'Add Transport',
                leading: BackButton(
                  onPressed: () => Navigator.pop(context),
                ),
              ),
              const SizedBox(height: InvoiceGeneratorTheme.spacingXxxl),

              Expanded(
                child: FormContainer(
                  children: [
                    FormGroup(
                      label: 'Transport Name',
                      child: TextField(
                        decoration: const InputDecoration(
                          hintText: 'Enter transport name',
                        ),
                      ),
                    ),
                    FormGroup(
                      label: 'Delivery Time',
                      child: TextField(
                        decoration: const InputDecoration(
                          hintText: 'e.g., 3-5 business days',
                        ),
                      ),
                    ),
                    FormGroup(
                      label: 'Cost',
                      child: TextField(
                        decoration: const InputDecoration(
                          hintText: 'Enter cost',
                        ),
                      ),
                    ),
                    FormGroup(
                      label: 'Description',
                      child: TextField(
                        maxLines: 3,
                        decoration: const InputDecoration(
                          hintText: 'Enter description',
                        ),
                      ),
                    ),
                    PrimaryButton(
                      text: 'Save Transport',
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class AddItemScreen extends StatelessWidget {
  const AddItemScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(InvoiceGeneratorTheme.spacingXl),
          child: Column(
            children: [
              AppHeader(
                title: 'Add Item',
                leading: BackButton(
                  onPressed: () => Navigator.pop(context),
                ),
              ),
              const SizedBox(height: InvoiceGeneratorTheme.spacingXxxl),

              Expanded(
                child: FormContainer(
                  children: [
                    FormGroup(
                      label: 'Item Name',
                      child: TextField(
                        decoration: const InputDecoration(
                          hintText: 'Enter item name',
                        ),
                      ),
                    ),
                    FormGroup(
                      label: 'Price',
                      child: TextField(
                        decoration: const InputDecoration(
                          hintText: 'Enter price',
                        ),
                      ),
                    ),
                    FormGroup(
                      label: 'Unit',
                      child: DropdownButtonFormField<String>(
                        decoration: const InputDecoration(),
                        items: const [
                          DropdownMenuItem(value: 'Hour', child: Text('Hour')),
                          DropdownMenuItem(value: 'Piece', child: Text('Piece')),
                          DropdownMenuItem(value: 'Service', child: Text('Service')),
                          DropdownMenuItem(value: 'Day', child: Text('Day')),
                        ],
                        onChanged: (value) {},
                      ),
                    ),
                    FormGroup(
                      label: 'Description',
                      child: TextField(
                        maxLines: 3,
                        decoration: const InputDecoration(
                          hintText: 'Enter description',
                        ),
                      ),
                    ),
                    PrimaryButton(
                      text: 'Save Item',
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class CreateInvoiceScreen extends StatelessWidget {
  const CreateInvoiceScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(InvoiceGeneratorTheme.spacingXl),
          child: Column(
            children: [
              AppHeader(
                title: 'Create Invoice',
                leading: BackButton(
                  onPressed: () => Navigator.pop(context),
                ),
              ),
              const SizedBox(height: InvoiceGeneratorTheme.spacingXxxl),

              Expanded(
                child: FormContainer(
                  children: [
                    FormGroup(
                      label: 'Client',
                      child: DropdownButtonFormField<String>(
                        decoration: const InputDecoration(),
                        items: const [
                          DropdownMenuItem(value: 'Select Client', child: Text('Select Client')),
                          DropdownMenuItem(value: 'ABC Corporation', child: Text('ABC Corporation')),
                          DropdownMenuItem(value: 'XYZ Industries', child: Text('XYZ Industries')),
                          DropdownMenuItem(value: 'Tech Solutions Ltd', child: Text('Tech Solutions Ltd')),
                        ],
                        onChanged: (value) {},
                      ),
                    ),
                    FormGroup(
                      label: 'Invoice Date',
                      child: TextField(
                        decoration: const InputDecoration(
                          suffixIcon: Icon(Icons.calendar_today),
                        ),
                      ),
                    ),
                    FormGroup(
                      label: 'Due Date',
                      child: TextField(
                        decoration: const InputDecoration(
                          suffixIcon: Icon(Icons.calendar_today),
                        ),
                      ),
                    ),
                    FormGroup(
                      label: 'Items',
                      child: DropdownButtonFormField<String>(
                        decoration: const InputDecoration(),
                        items: const [
                          DropdownMenuItem(value: 'Select Item', child: Text('Select Item')),
                          DropdownMenuItem(value: 'Web Development', child: Text('Web Development')),
                          DropdownMenuItem(value: 'Logo Design', child: Text('Logo Design')),
                          DropdownMenuItem(value: 'Consultation', child: Text('Consultation')),
                        ],
                        onChanged: (value) {},
                      ),
                    ),
                    PrimaryButton(
                      text: 'Create Invoice',
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}