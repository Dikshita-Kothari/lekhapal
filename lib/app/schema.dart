// import 'package:drift/drift.dart';
// import 'package:drift/native.dart';
// import 'dart:io';
// import 'package:path/path.dart' as p;
// import 'package:path_provider/path_provider.dart';
//
// part 'schema.g.dart';
//
// @DriftDatabase(
//   tables: [
//     Users,
//     Clients,
//     Transport,
//     Products,
//     Invoices,
//     InvoiceItems,
//     Payments,
//     Templates,
//     Settings,
//     ActivityLog,
//     BackupMeta,
//   ],
// )
// class AppDatabase extends _$AppDatabase {
//   AppDatabase() : super(_openConnection());
//
//   @override
//   int get schemaVersion => 1;
// }
//
// // ------------------ TABLES ------------------
//
// // ✅ Required + Extended
// class Users extends Table {
//   IntColumn get userId => integer().autoIncrement()();
//   TextColumn get name => text()();
//   TextColumn get email => text().unique()();
//   TextColumn get mobileNo => text()();
//   TextColumn get password => text()();
//
//   // Company fields (your requirement)
//   TextColumn get companyName => text().nullable()();
//   TextColumn get companyNo => text().nullable()();
//   TextColumn get companyAddress => text().nullable()();
//   TextColumn get companyGstNo => text().nullable()();
//   TextColumn get companyState => text().nullable()();
//   TextColumn get companyDeclaration => text().nullable()();
//
//   // Extended
//   TextColumn get createdAt => text().nullable()();
//   TextColumn get updatedAt => text().nullable()();
// }
//
// class Clients extends Table {
//   IntColumn get clientId => integer().autoIncrement()();
//   TextColumn get name => text()();
//   TextColumn get mobileNo => text().nullable()();
//   TextColumn get email => text().nullable()();
//   TextColumn get address => text().nullable()();
//   TextColumn get gstNo => text().nullable()();
//   TextColumn get state => text().nullable()();
// }
//
// class Transport extends Table {
//   IntColumn get transportId => integer().autoIncrement()();
//   TextColumn get name => text()();
//   TextColumn get no => text().nullable()(); // vehicle no
// }
//
// class Products extends Table {
//   IntColumn get productId => integer().autoIncrement()();
//   TextColumn get name => text()();
//   RealColumn get rate => real()();
//   // Extended
//   TextColumn get description => text().nullable()();
//   TextColumn get hsnCode => text().nullable()();
//   TextColumn get unit => text().nullable()(); // pcs, kg, etc.
//   RealColumn get taxPercent => real().withDefault(const Constant(0))();
// }
//
// class Invoices extends Table {
//   IntColumn get invoiceId => integer().autoIncrement()();
//   TextColumn get invoiceNo => text().unique()();
//   IntColumn get clientId =>
//       integer().customConstraint('REFERENCES clients(client_id)')();
//   IntColumn get transportId =>
//       integer().nullable().customConstraint('REFERENCES transport(transport_id)')();
//
//   TextColumn get date => text()();
//   RealColumn get total => real()();
//   RealColumn get gst => real()();
//
//   // Extended
//   RealColumn get subtotal => real().withDefault(const Constant(0))();
//   RealColumn get discount => real().withDefault(const Constant(0))();
//   TextColumn get dueDate => text().nullable()();
//   TextColumn get notes => text().nullable()();
//   IntColumn get userId =>
//       integer().nullable().customConstraint('REFERENCES users(user_id)')();
// }
//
// class InvoiceItems extends Table {
//   IntColumn get id => integer().autoIncrement()();
//   IntColumn get invoiceId =>
//       integer().customConstraint('REFERENCES invoices(invoice_id)')();
//   IntColumn get productId =>
//       integer().customConstraint('REFERENCES products(product_id)')();
//   RealColumn get quantity => real()();
//   RealColumn get rate => real()();
//   RealColumn get amount => real()();
//
//   // Extended
//   RealColumn get discount => real().withDefault(const Constant(0))();
//   RealColumn get tax => real().withDefault(const Constant(0))();
// }
//
// class Payments extends Table {
//   IntColumn get paymentId => integer().autoIncrement()();
//   IntColumn get invoiceId =>
//       integer().customConstraint('REFERENCES invoices(invoice_id)')();
//   RealColumn get amount => real()();
//   TextColumn get mode => text().nullable()(); // cash, UPI, bank, card
//   TextColumn get paymentDate => text().nullable()();
//   TextColumn get notes => text().nullable()();
// }
//
// class Templates extends Table {
//   IntColumn get templateId => integer().autoIncrement()();
//   TextColumn get name => text()();
//   TextColumn get logoPath => text().nullable()();
//   TextColumn get colorScheme => text().nullable()();
//   TextColumn get fontStyle => text().nullable()();
//   TextColumn get footerNotes => text().nullable()();
// }
//
// class Settings extends Table {
//   IntColumn get id => integer().autoIncrement()();
//   IntColumn get userId =>
//       integer().nullable().customConstraint('REFERENCES users(user_id)')();
//   TextColumn get currency => text().withDefault(const Constant('INR'))();
//   IntColumn get gstEnabled => integer().withDefault(const Constant(1))();
//   TextColumn get invoicePrefix => text().nullable()();
//   TextColumn get language => text().withDefault(const Constant('en'))();
//   TextColumn get themeMode => text().withDefault(const Constant('light'))();
// }
//
// class ActivityLog extends Table {
//   IntColumn get logId => integer().autoIncrement()();
//   IntColumn get userId =>
//       integer().nullable().customConstraint('REFERENCES users(user_id)')();
//   TextColumn get action => text()();
//   TextColumn get entity => text().nullable()();
//   IntColumn get entityId => integer().nullable()();
//   TextColumn get timestamp => text()();
// }
//
// class BackupMeta extends Table {
//   IntColumn get backupId => integer().autoIncrement()();
//   IntColumn get userId =>
//       integer().nullable().customConstraint('REFERENCES users(user_id)')();
//   TextColumn get backupDate => text()();
//   TextColumn get filePath => text().nullable()();
//   TextColumn get driveFileId => text().nullable()();
// }
//
// // ------------------ OPEN CONNECTION ------------------
//
// LazyDatabase _openConnection() {
//   return LazyDatabase(() async {
//     final dbFolder = await getApplicationDocumentsDirectory();
//     final file = File(p.join(dbFolder.path, 'app_database.sqlite'));
//     return NativeDatabase(file);
//   });
// }
