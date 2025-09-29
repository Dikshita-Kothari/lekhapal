import '../database/database_helper.dart';
import '../models/user.dart';
import 'base_repository.dart';
import 'dart:convert';
import 'package:crypto/crypto.dart';

class UserRepository extends BaseRepository<User> {
  static const String tableName = 'users';

  @override
  String get table => tableName;

  @override
  User fromMap(Map<String, dynamic> map) => User.fromMap(map);

  // Hash password using SHA-256
  String _hashPassword(String password) {
    var bytes = utf8.encode(password);
    var digest = sha256.convert(bytes);
    return digest.toString();
  }

  // Register new user
  Future<User?> register(String name, String email, String password, {String? company}) async {
    print('UserRepository.register called with: name=$name, email=$email, company=$company');
    
    final db = await DatabaseHelper.instance.database;
    print('Database instance obtained');
    
    // Check if user already exists
    print('Checking if user exists...');
    final existingUser = await getUserByEmail(email);
    if (existingUser != null) {
      print('User already exists with email: $email');
      throw Exception('User with this email already exists');
    }
    print('User does not exist, proceeding with registration');

    final hashedPassword = _hashPassword(password);
    final now = DateTime.now().toIso8601String();
    
    final userData = {
      'name': name,
      'email': email,
      'password': hashedPassword,
      'company': company,
      'is_active': 1,
      'created_at': now,
      'updated_at': now,
    };

    print('User data prepared: $userData');

    try {
      print('Inserting user into database...');
      final id = await db.insert(tableName, userData);
      print('User inserted with ID: $id');
      
      final user = User(
        id: id,
        name: name,
        email: email,
        company: company,
        isActive: true,
        createdAt: now,
        updatedAt: now,
      );
      
      print('User object created successfully: ${user.id}');
      return user;
    } catch (e) {
      print('Database insert error: $e');
      print('Error type: ${e.runtimeType}');
      throw Exception('Failed to register user: $e');
    }
  }

  // Login user
  Future<User?> login(String email, String password) async {
    final db = await DatabaseHelper.instance.database;
    final hashedPassword = _hashPassword(password);

    try {
      final result = await db.query(
        tableName,
        where: 'email = ? AND password = ? AND is_active = 1',
        whereArgs: [email, hashedPassword],
        limit: 1,
      );

      if (result.isNotEmpty) {
        return User.fromMap(result.first);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to login: $e');
    }
  }

  // Get user by email
  Future<User?> getUserByEmail(String email) async {
    final db = await DatabaseHelper.instance.database;

    try {
      print('UserRepository.getUserByEmail called with: $email');
      
      // Check if users table exists and has the correct schema
      final tableInfo = await db.rawQuery("PRAGMA table_info(users)");
      print('Users table schema: $tableInfo');
      
      final result = await db.query(
        tableName,
        where: 'email = ?',
        whereArgs: [email],
        limit: 1,
      );

      print('Query result count: ${result.length}');
      if (result.isNotEmpty) {
        print('Found user: ${result.first}');
        return User.fromMap(result.first);
      } else {
        print('No user found with email: $email');
        
        // Debug: Check all users in database
        final allUsers = await db.query(tableName);
        print('All users in database (${allUsers.length} total):');
        for (var user in allUsers) {
          print('  - ${user['email']} (ID: ${user['id']})');
        }
      }
      return null;
    } catch (e) {
      print('getUserByEmail error: $e');
      throw Exception('Failed to get user by email: $e');
    }
  }

  // Update user profile
  Future<bool> updateProfile(User user) async {
    final db = await DatabaseHelper.instance.database;

    try {
      final result = await db.update(
        tableName,
        user.toUpdateMap(),
        where: 'id = ?',
        whereArgs: [user.id],
      );
      return result > 0;
    } catch (e) {
      throw Exception('Failed to update profile: $e');
    }
  }

  // Change password
  Future<bool> changePassword(int userId, String oldPassword, String newPassword) async {
    final db = await DatabaseHelper.instance.database;
    final oldHashedPassword = _hashPassword(oldPassword);
    final newHashedPassword = _hashPassword(newPassword);

    try {
      // Verify old password
      final result = await db.query(
        tableName,
        where: 'id = ? AND password = ?',
        whereArgs: [userId, oldHashedPassword],
        limit: 1,
      );

      if (result.isEmpty) {
        throw Exception('Current password is incorrect');
      }

      // Update password
      final updateResult = await db.update(
        tableName,
        {
          'password': newHashedPassword,
          'updated_at': DateTime.now().toIso8601String(),
        },
        where: 'id = ?',
        whereArgs: [userId],
      );

      return updateResult > 0;
    } catch (e) {
      throw Exception('Failed to change password: $e');
    }
  }

  // Reset password (for demo - in production would send email)
  Future<bool> resetPassword(String email, String newPassword) async {
    final db = await DatabaseHelper.instance.database;
    final hashedPassword = _hashPassword(newPassword);

    try {
      final result = await db.update(
        tableName,
        {
          'password': hashedPassword,
          'updated_at': DateTime.now().toIso8601String(),
        },
        where: 'email = ?',
        whereArgs: [email],
      );
      return result > 0;
    } catch (e) {
      throw Exception('Failed to reset password: $e');
    }
  }

  // Deactivate user account
  Future<bool> deactivateUser(int userId) async {
    final db = await DatabaseHelper.instance.database;

    try {
      final result = await db.update(
        tableName,
        {
          'is_active': 0,
          'updated_at': DateTime.now().toIso8601String(),
        },
        where: 'id = ?',
        whereArgs: [userId],
      );
      return result > 0;
    } catch (e) {
      throw Exception('Failed to deactivate user: $e');
    }
  }

  @override
  Future<int> create(User entity) async {
    final db = await DatabaseHelper.instance.database;
    return await db.insert(tableName, entity.toMap());
  }

  @override
  Future<User?> getById(int id) async {
    final db = await DatabaseHelper.instance.database;
    final List<Map<String, dynamic>> maps = await db.query(
      tableName,
      where: 'id = ?',
      whereArgs: [id],
    );
    
    if (maps.isNotEmpty) {
      return User.fromMap(maps.first);
    }
    return null;
  }

  @override
  Future<List<User>> getAll() async {
    final db = await DatabaseHelper.instance.database;
    final List<Map<String, dynamic>> maps = await db.query(tableName);
    return List.generate(maps.length, (i) => User.fromMap(maps[i]));
  }

  @override
  Future<bool> update(User entity) async {
    final db = await DatabaseHelper.instance.database;
    final result = await db.update(
      tableName,
      entity.toMap(),
      where: 'id = ?',
      whereArgs: [entity.id],
    );
    return result > 0;
  }

  @override
  Future<bool> delete(int id) async {
    final db = await DatabaseHelper.instance.database;
    final result = await db.delete(
      tableName,
      where: 'id = ?',
      whereArgs: [id],
    );
    return result > 0;
  }

  @override
  Future<List<User>> search(String query) async {
    final db = await DatabaseHelper.instance.database;
    final List<Map<String, dynamic>> maps = await db.query(
      tableName,
      where: 'name LIKE ? OR email LIKE ? OR company LIKE ?',
      whereArgs: ['%$query%', '%$query%', '%$query%'],
    );
    return List.generate(maps.length, (i) => User.fromMap(maps[i]));
  }
}
