import 'dart:io';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  static const String _databaseName = 'lekhapal.db';
  static const int _databaseVersion = 11; // v11: add backup_meta.drive_file_id and updated_at

  // Singleton pattern
  // DatabaseHelper._privateConstructor();
  // static final DatabaseHelper instance = DatabaseHelper._privateConstructor();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    Directory documentsDirectory = await getApplicationDocumentsDirectory();
    String path = join(documentsDirectory.path, _databaseName);
    
    return await openDatabase(
      path,
      version: _databaseVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    print('Creating database tables - version $version');
    
    // Users table
    print('Creating users table...');
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        password TEXT NOT NULL,
        phone TEXT,
        company TEXT,
        address TEXT,
        city TEXT,
        state TEXT,
        country TEXT,
        zip_code TEXT,
        gst_no TEXT,
        pan_no TEXT,
        website TEXT,
        logo TEXT,
        is_active INTEGER NOT NULL DEFAULT 1,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');
    print('Users table created successfully');

    // Verify table creation
    var tableInfo = await db.rawQuery("PRAGMA table_info(users)");
    print('Users table schema after creation: $tableInfo');

    // Clients table
    print('Creating clients table...');
    await db.execute('''
      CREATE TABLE clients (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        email TEXT NOT NULL,
        phone TEXT,
        mobile_no TEXT,
        address TEXT,
        city TEXT,
        state TEXT,
        country TEXT,
        zip_code TEXT,
        gst_no TEXT,
        pan_no TEXT,
        website TEXT,
        logo TEXT,
        is_active INTEGER NOT NULL DEFAULT 1,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');
    print('Clients table created successfully');

    // Verify table creation
    var clientsTableInfo = await db.rawQuery("PRAGMA table_info(clients)");
    print('Clients table schema after creation: $clientsTableInfo');

    // Transport table
    print('Creating transport table...');
    await db.execute('''
      CREATE TABLE transport (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        no TEXT,
        contact_person TEXT,
        phone TEXT,
        address TEXT,
        is_active INTEGER NOT NULL DEFAULT 1,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');
    print('Transport table created successfully');

    // Verify table creation
    var transportTableInfo = await db.rawQuery("PRAGMA table_info(transport)");
    print('Transport table schema after creation: $transportTableInfo');

    // Products table
    print('Creating products table...');
    await db.execute('''
      CREATE TABLE products (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        rate REAL NOT NULL,
        description TEXT,
        hsn_code TEXT,
        unit TEXT,
        tax_percent REAL,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');
    print('Products table created successfully');

    // Verify table creation
    var productsTableInfo = await db.rawQuery("PRAGMA table_info(products)");
    print('Products table schema after creation: $productsTableInfo');

    // Invoices table
    print('Creating invoices table...');
    await db.execute('''
      CREATE TABLE invoices (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        invoice_no TEXT NOT NULL UNIQUE,
        client_id INTEGER NOT NULL,
        transport_id INTEGER,
        date TEXT NOT NULL,
        due_date TEXT,
        gst REAL NOT NULL DEFAULT 0,
        total REAL NOT NULL DEFAULT 0,
        status TEXT NOT NULL DEFAULT 'draft',
        notes TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        FOREIGN KEY (client_id) REFERENCES clients (id),
        FOREIGN KEY (transport_id) REFERENCES transport (id)
      )
    ''');
    print('Invoices table created successfully');

    // Verify table creation
    var invoicesTableInfo = await db.rawQuery("PRAGMA table_info(invoices)");
    print('Invoices table schema after creation: $invoicesTableInfo');

    // Invoice Items table
    print('Creating invoice items table...');
    await db.execute('''
      CREATE TABLE invoice_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        invoice_id INTEGER NOT NULL,
        product_id INTEGER,
        item_name TEXT NOT NULL,
        quantity REAL NOT NULL,
        rate REAL NOT NULL,
        amount REAL NOT NULL,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        FOREIGN KEY (invoice_id) REFERENCES invoices (id) ON DELETE CASCADE,
        FOREIGN KEY (product_id) REFERENCES products (id)
      )
    ''');
    print('Invoice items table created successfully');

    // Verify table creation
    var invoiceItemsTableInfo = await db.rawQuery("PRAGMA table_info(invoice_items)");
    print('Invoice items table schema after creation: $invoiceItemsTableInfo');

    // Payments table
    print('Creating payments table...');
    await db.execute('''
      CREATE TABLE payments (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        invoice_id INTEGER NOT NULL,
        amount REAL NOT NULL,
        payment_date TEXT NOT NULL,
        payment_method TEXT,
        notes TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        FOREIGN KEY (invoice_id) REFERENCES invoices (id)
      )
    ''');
    print('Payments table created successfully');

    // Verify table creation
    var paymentsTableInfo = await db.rawQuery("PRAGMA table_info(payments)");
    print('Payments table schema after creation: $paymentsTableInfo');

    // Backup Meta table (for backups history)
    print('Creating backup_meta table...');
    await db.execute('''
      CREATE TABLE backup_meta (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        backup_date TEXT NOT NULL,
        file_path TEXT NOT NULL,
        file_size INTEGER NOT NULL,
        checksum TEXT,
        status TEXT NOT NULL,
        drive_file_id TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');
    print('Backup_meta table created successfully');

    // Verify table creation
    var backupMetaTableInfo = await db.rawQuery("PRAGMA table_info(backup_meta)");
    print('backup_meta table schema after creation: $backupMetaTableInfo');

    // Templates table
    print('Creating templates table...');
    await db.execute('''
      CREATE TABLE templates (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        type TEXT NOT NULL,
        content TEXT NOT NULL,
        is_default INTEGER NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');
    print('Templates table created successfully');

    // Verify table creation
    var templatesTableInfo = await db.rawQuery("PRAGMA table_info(templates)");
    print('Templates table schema after creation: $templatesTableInfo');

    // Invoice Templates table
    print('Creating invoice templates table...');
    await db.execute('''
      CREATE TABLE invoice_templates (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        description TEXT NOT NULL,
        template_type TEXT NOT NULL,
        config TEXT NOT NULL,
        is_default INTEGER NOT NULL DEFAULT 0,
        is_active INTEGER NOT NULL DEFAULT 1,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');
    print('Invoice templates table created successfully');

    // Verify table creation
    var invoiceTemplatesTableInfo = await db.rawQuery("PRAGMA table_info(invoice_templates)");
    print('Invoice templates table schema after creation: $invoiceTemplatesTableInfo');

    // Settings table
    print('Creating settings table...');
    await db.execute('''
      CREATE TABLE settings (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        key TEXT NOT NULL UNIQUE,
        value TEXT NOT NULL,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');
    print('Settings table created successfully');

    // Verify table creation
    var settingsTableInfo = await db.rawQuery("PRAGMA table_info(settings)");
    print('Settings table schema after creation: $settingsTableInfo');

    // Tax Rates table
    print('Creating tax rates table...');
    await db.execute('''
      CREATE TABLE tax_rates (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        description TEXT,
        rate REAL NOT NULL,
        type TEXT NOT NULL DEFAULT 'percentage',
        status TEXT NOT NULL DEFAULT 'active',
        notes TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');
    print('Tax rates table created successfully');

    // Verify table creation
    var taxRatesTableInfo = await db.rawQuery("PRAGMA table_info(tax_rates)");
    print('Tax rates table schema after creation: $taxRatesTableInfo');

    // Activity Log table
    print('Creating activity log table...');
    await db.execute('''
      CREATE TABLE activity_log (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        action TEXT NOT NULL,
        table_name TEXT NOT NULL,
        record_id INTEGER,
        old_values TEXT,
        new_values TEXT,
        created_at TEXT NOT NULL
      )
    ''');
    print('Activity log table created successfully');

    // Verify table creation
    var activityLogTableInfo = await db.rawQuery("PRAGMA table_info(activity_log)");
    print('Activity log table schema after creation: $activityLogTableInfo');

    // Create indexes for better performance
    await db.execute('CREATE INDEX idx_clients_name ON clients (name)');
    await db.execute('CREATE INDEX idx_clients_gst_no ON clients (gst_no)');
    await db.execute('CREATE INDEX idx_transport_name ON transport (name)');
    await db.execute('CREATE INDEX idx_products_name ON products (name)');
    await db.execute('CREATE INDEX idx_products_hsn_code ON products (hsn_code)');
    await db.execute('CREATE INDEX idx_invoices_invoice_no ON invoices (invoice_no)');
    await db.execute('CREATE INDEX idx_invoices_client_id ON invoices (client_id)');
    await db.execute('CREATE INDEX idx_invoices_date ON invoices (date)');
    await db.execute('CREATE INDEX idx_invoice_items_invoice_id ON invoice_items (invoice_id)');
    await db.execute('CREATE INDEX idx_payments_invoice_id ON payments (invoice_id)');
    await db.execute('CREATE INDEX idx_settings_key ON settings (key)');
    await db.execute('CREATE INDEX idx_tax_rates_name ON tax_rates (name)');
    
    // Check if templates exist and insert them if not
    final count = await db.rawQuery('SELECT COUNT(*) as count FROM invoice_templates');
    if (count.first['count'] == 0) {
      await _insertDefaultTemplates(db);
    }
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    print('Upgrading database from version $oldVersion to $newVersion');
    
    if (oldVersion < 2) {
      // Add tax_rates table in version 2
      await db.execute('''
        CREATE TABLE tax_rates (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          name TEXT NOT NULL,
          description TEXT,
          rate REAL NOT NULL,
          type TEXT NOT NULL DEFAULT 'percentage',
          status TEXT NOT NULL DEFAULT 'active',
          notes TEXT,
          created_at TEXT NOT NULL,
          updated_at TEXT NOT NULL
        )
      ''');
      
      // Add indexes for tax_rates table
      await db.execute('CREATE INDEX idx_tax_rates_name ON tax_rates (name)');
      await db.execute('CREATE INDEX idx_tax_rates_status ON tax_rates (status)');
    }
    
    if (oldVersion < 3) {
      // Add missing fields to invoices table if they don't exist
      await _safeAddColumn(db, 'invoices', 'due_date', 'TEXT');
      await _safeAddColumn(db, 'invoices', 'notes', 'TEXT');
      await _safeAddColumn(db, 'invoices', 'status', 'TEXT DEFAULT "draft"');
    }
    
    if (oldVersion < 4) {
      // Add invoice_templates table in version 4
      await db.execute('''
        CREATE TABLE invoice_templates (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          name TEXT NOT NULL,
          description TEXT NOT NULL,
          template_type TEXT NOT NULL,
          config TEXT NOT NULL,
          is_default INTEGER NOT NULL DEFAULT 0,
          is_active INTEGER NOT NULL DEFAULT 1,
          created_at TEXT NOT NULL,
          updated_at TEXT NOT NULL
        )
      ''');
      
      // Add indexes for invoice_templates table
      await db.execute('CREATE INDEX idx_templates_type ON invoice_templates (template_type)');
      await db.execute('CREATE INDEX idx_templates_default ON invoice_templates (is_default)');
      await db.execute('CREATE INDEX idx_templates_active ON invoice_templates (is_active)');
      
      // Insert default templates
      await _insertDefaultTemplates(db);
    }
    
    if (oldVersion < 5) {
      // Add password column to users table with data preservation
      await _migrateUsersTableForPassword(db);
    }
    
    if (oldVersion < 6) {
      // Add activity_log table in version 6
      await db.execute('''
        CREATE TABLE activity_log (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          action TEXT NOT NULL,
          table_name TEXT NOT NULL,
          record_id INTEGER,
          old_values TEXT,
          new_values TEXT,
          created_at TEXT NOT NULL
        )
      ''');
    }
    
    if (oldVersion < 7) {
      // Add backup_meta table in version 7 (check if exists first)
      try {
        await db.execute('''
          CREATE TABLE IF NOT EXISTS backup_meta (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            backup_date TEXT NOT NULL,
            file_path TEXT NOT NULL,
            file_size INTEGER NOT NULL,
            checksum TEXT,
            status TEXT NOT NULL,
            created_at TEXT NOT NULL
          )
        ''');
      } catch (e) {
        print('backup_meta table might already exist: $e');
      }
    }
    
    if (oldVersion < 8) {
      // Version 8: Ensure backup_meta table exists with proper error handling
      try {
        // Check if table exists first
        final result = await db.rawQuery(
          "SELECT name FROM sqlite_master WHERE type='table' AND name='backup_meta'"
        );
        
        if (result.isEmpty) {
          await db.execute('''
            CREATE TABLE backup_meta (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              backup_date TEXT NOT NULL,
              file_path TEXT NOT NULL,
              file_size INTEGER NOT NULL,
              checksum TEXT,
              status TEXT NOT NULL,
              created_at TEXT NOT NULL
            )
          ''');
          print('Created backup_meta table in version 8');
        } else {
          print('backup_meta table already exists, skipping creation');
        }
      } catch (e) {
        print('Error handling backup_meta table in version 8: $e');
      }

      // Also ensure default invoice templates exist
      try {
        final cnt = await db.rawQuery('SELECT COUNT(*) as c FROM invoice_templates');
        final int count = (cnt.first['c'] as int?) ?? 0;
        if (count == 0) {
          print('No invoice templates found during v8 upgrade. Inserting defaults...');
          await _insertDefaultTemplates(db);
        } else {
          print('Invoice templates already present: $count');
        }
      } catch (e) {
        print('Error checking/inserting default templates during v8 upgrade: $e');
      }
    }
    
    if (oldVersion < 9) {
      // Version 9: Add clients.mobile_no column and backfill from phone
      try {
        await _safeAddColumn(db, 'clients', 'mobile_no', 'TEXT');
        // Backfill mobile_no with phone where mobile_no is null or empty
        await db.execute('''
          UPDATE clients
          SET mobile_no = COALESCE(mobile_no, CASE WHEN phone IS NULL THEN '' ELSE phone END)
          WHERE mobile_no IS NULL OR mobile_no = ''
        ''');
        print('v9 migration: clients.mobile_no added and backfilled');
      } catch (e) {
        print('Error during v9 migration for clients.mobile_no: $e');
      }
    }
    
    if (oldVersion < 10) {
      // Version 10: Add transport.no column if missing
      try {
        await _safeAddColumn(db, 'transport', 'no', 'TEXT');
        print('v10 migration: transport.no added');
      } catch (e) {
        print('Error during v10 migration for transport.no: $e');
      }
    }
    
    if (oldVersion < 11) {
      // Version 11: Ensure backup_meta has drive_file_id and updated_at columns
      try {
        await _safeAddColumn(db, 'backup_meta', 'drive_file_id', 'TEXT');
      } catch (e) {
        print('v11: drive_file_id may already exist or failed to add: $e');
      }
      try {
        await _safeAddColumn(db, 'backup_meta', 'updated_at', 'TEXT');
        // Backfill updated_at with created_at if needed
        await db.execute('''
          UPDATE backup_meta
          SET updated_at = COALESCE(updated_at, created_at)
          WHERE updated_at IS NULL OR updated_at = ''
        ''');
      } catch (e) {
        print('v11: updated_at may already exist or failed to add: $e');
      }
      print('v11 migration: backup_meta columns ensured');
    }
    
    print('Database upgrade completed successfully');
  }

  /// Safely add a column to a table if it doesn't already exist
  Future<void> _safeAddColumn(Database db, String tableName, String columnName, String columnDefinition) async {
    try {
      await db.execute('ALTER TABLE $tableName ADD COLUMN $columnName $columnDefinition');
      print('Added column $columnName to $tableName');
    } catch (e) {
      print('Column $columnName already exists in $tableName or error occurred: $e');
    }
  }

  /// Migrate users table to add password column while preserving existing data
  Future<void> _migrateUsersTableForPassword(Database db) async {
    print('Starting users table migration for password column...');
    
    try {
      // First, check if password column already exists
      final tableInfo = await db.rawQuery('PRAGMA table_info(users)');
      final hasPasswordColumn = tableInfo.any((column) => column['name'] == 'password');
      
      if (hasPasswordColumn) {
        print('Password column already exists in users table');
        return;
      }
      
      // Backup existing users data
      final existingUsers = await db.query('users');
      print('Backing up ${existingUsers.length} existing users');
      
      if (existingUsers.isNotEmpty) {
        // Create temporary table with new schema
        await db.execute('''
          CREATE TABLE users_temp (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            email TEXT NOT NULL UNIQUE,
            password TEXT NOT NULL DEFAULT '',
            phone TEXT,
            company TEXT,
            address TEXT,
            city TEXT,
            state TEXT,
            country TEXT,
            zip_code TEXT,
            gst_no TEXT,
            pan_no TEXT,
            website TEXT,
            created_at TEXT NOT NULL,
            updated_at TEXT NOT NULL
          )
        ''');
        
        // Migrate data to temporary table with default password
        for (final user in existingUsers) {
          await db.insert('users_temp', {
            ...user,
            'password': '', // Default empty password - user will need to reset
          });
        }
        
        // Drop old table and rename temp table
        await db.execute('DROP TABLE users');
        await db.execute('ALTER TABLE users_temp RENAME TO users');
        
        // Recreate indexes
        await db.execute('CREATE UNIQUE INDEX idx_users_email ON users (email)');
        
        print('Successfully migrated ${existingUsers.length} users with password column');
        print('Note: Existing users will need to reset their passwords');
      } else {
        // No existing data, just add the column
        await db.execute('ALTER TABLE users ADD COLUMN password TEXT NOT NULL DEFAULT ""');
        print('Added password column to empty users table');
      }
      
    } catch (e) {
      print('Error during users table migration: $e');
      // If migration fails, try simple ALTER TABLE approach
      try {
        await db.execute('ALTER TABLE users ADD COLUMN password TEXT NOT NULL DEFAULT ""');
        print('Fallback: Added password column using ALTER TABLE');
      } catch (alterError) {
        print('Both migration approaches failed: $alterError');
        rethrow;
      }
    }
  }

  Future<void> _insertDefaultTemplates(Database db) async {
    final now = DateTime.now().toIso8601String();
    
    print('Inserting default templates...');
    
    // Classic Template
    await db.insert('invoice_templates', {
      'name': 'Classic',
      'description': 'Traditional invoice layout with clean typography',
      'template_type': 'classic',
      'config': '{"headerColor": "#667eea", "fontFamily": "Roboto", "showLogo": true, "showBorder": true, "layout": "standard"}',
      'is_default': 1,
      'is_active': 1,
      'created_at': now,
      'updated_at': now,
    });
    print('Inserted Classic template');

    // Modern Template
    await db.insert('invoice_templates', {
      'name': 'Modern',
      'description': 'Contemporary design with gradient accents',
      'template_type': 'modern',
      'config': '{"headerColor": "#764ba2", "fontFamily": "Roboto", "showLogo": true, "showBorder": false, "layout": "modern"}',
      'is_default': 0,
      'is_active': 1,
      'created_at': now,
      'updated_at': now,
    });
    print('Inserted Modern template');

    // Minimal Template
    await db.insert('invoice_templates', {
      'name': 'Minimal',
      'description': 'Clean and simple layout with minimal styling',
      'template_type': 'minimal',
      'config': '{"headerColor": "#4a5568", "fontFamily": "Roboto", "showLogo": false, "showBorder": false, "layout": "minimal"}',
      'is_default': 0,
      'is_active': 1,
      'created_at': now,
      'updated_at': now,
    });
    print('Inserted Minimal template');

    // Corporate Template
    await db.insert('invoice_templates', {
      'name': 'Corporate',
      'description': 'Professional business template with formal styling',
      'template_type': 'corporate',
      'config': '{"headerColor": "#2d3748", "fontFamily": "Roboto", "showLogo": true, "showBorder": true, "layout": "corporate"}',
      'is_default': 0,
      'is_active': 1,
      'created_at': now,
      'updated_at': now,
    });
    print('Inserted Corporate template');
    
    // Verify templates were inserted
    final count = await db.rawQuery('SELECT COUNT(*) as count FROM invoice_templates');
    print('Total templates in database: ${count.first['count']}');
  }

  // Public method to reinitialize database (for backup restore)
  Future<void> reinitializeDatabase() async {
    if (_database != null) {
      await _database!.close();
      _database = null;
    }
    _database = await _initDatabase();
  }

  // Get database file path (useful for backup/restore)
  Future<String> getDatabasePath() async {
    Directory documentsDirectory = await getApplicationDocumentsDirectory();
    return join(documentsDirectory.path, _databaseName);
  }

  // Close database
  Future<void> close() async {
    final db = _database;
    if (db != null) {
      await db.close();
      _database = null;
    }
  }

  // Delete database (useful for testing or reset)
  Future<void> deleteDatabase() async {
    String path = await getDatabasePath();
    await databaseFactory.deleteDatabase(path);
    _database = null;
  }
}
