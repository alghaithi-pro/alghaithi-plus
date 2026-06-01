import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:path/path.dart' as p;
import '../models/app_models.dart';

class DatabaseHelper {
  static DatabaseHelper? _instance;
  static Database? _db;

  DatabaseHelper._();
  static DatabaseHelper get instance => _instance ??= DatabaseHelper._();

  Future<Database> get database async => _db ??= await _init();

  Future<Database> _init() async {
    if (!kIsWeb && (Platform.isWindows || Platform.isLinux || Platform.isMacOS)) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }
    final dir = await getDatabasesPath();
    final path = p.join(dir, 'alghaithi_plus.db');
    return openDatabase(path, version: 1, onCreate: _onCreate);
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE transactions (
        id TEXT PRIMARY KEY,
        amount REAL NOT NULL,
        type TEXT NOT NULL,
        category TEXT NOT NULL,
        account_id TEXT NOT NULL,
        currency_code TEXT NOT NULL,
        date TEXT NOT NULL,
        note TEXT,
        is_recurring INTEGER DEFAULT 0
      )
    ''');
    await db.execute('''
      CREATE TABLE accounts (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        type TEXT NOT NULL,
        balance REAL NOT NULL,
        currency_code TEXT NOT NULL,
        color_index INTEGER DEFAULT 0
      )
    ''');
    await db.execute('''
      CREATE TABLE budgets (
        id TEXT PRIMARY KEY,
        category TEXT NOT NULL,
        amount REAL NOT NULL,
        month INTEGER NOT NULL,
        year INTEGER NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE debts (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        creditor TEXT NOT NULL,
        total_amount REAL NOT NULL,
        paid_amount REAL NOT NULL,
        installment_amount REAL NOT NULL,
        due_date TEXT NOT NULL,
        currency_code TEXT NOT NULL,
        type TEXT NOT NULL
      )
    ''');
    // Seed a default account
    await db.insert('accounts', {
      'id': 'default',
      'name': 'المحفظة الرئيسية',
      'type': 'cash',
      'balance': 0.0,
      'currency_code': 'SAR',
      'color_index': 0,
    });
  }

  // ── Transactions ──────────────────────────────────────────────────────
  Future<List<AppTransaction>> getTransactions({int? limit}) async {
    final db = await database;
    final rows = await db.query('transactions',
        orderBy: 'date DESC', limit: limit);
    return rows.map(AppTransaction.fromMap).toList();
  }

  Future<void> insertTransaction(AppTransaction t) async {
    final db = await database;
    await db.insert('transactions', t.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
    await _adjustBalance(t.accountId, t.amount, t.type, add: true);
  }

  Future<void> deleteTransaction(AppTransaction t) async {
    final db = await database;
    await db.delete('transactions', where: 'id = ?', whereArgs: [t.id]);
    await _adjustBalance(t.accountId, t.amount, t.type, add: false);
  }

  Future<void> _adjustBalance(
      String accountId, double amount, String type, {required bool add}) async {
    final db = await database;
    final rows = await db.query('accounts', where: 'id = ?', whereArgs: [accountId]);
    if (rows.isEmpty) return;
    final current = (rows.first['balance'] as num).toDouble();
    double delta = (type == 'income') ? amount : -amount;
    if (!add) delta = -delta;
    await db.update('accounts', {'balance': current + delta},
        where: 'id = ?', whereArgs: [accountId]);
  }

  // ── Accounts ──────────────────────────────────────────────────────────
  Future<List<AppAccount>> getAccounts() async {
    final db = await database;
    final rows = await db.query('accounts');
    return rows.map(AppAccount.fromMap).toList();
  }

  Future<void> insertAccount(AppAccount a) async {
    final db = await database;
    await db.insert('accounts', a.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> updateAccount(AppAccount a) async {
    final db = await database;
    await db.update('accounts', a.toMap(), where: 'id = ?', whereArgs: [a.id]);
  }

  Future<void> deleteAccount(String id) async {
    final db = await database;
    await db.delete('accounts', where: 'id = ?', whereArgs: [id]);
  }

  // ── Budgets ───────────────────────────────────────────────────────────
  Future<List<Budget>> getBudgets(int month, int year) async {
    final db = await database;
    final rows = await db.query('budgets',
        where: 'month = ? AND year = ?', whereArgs: [month, year]);
    return rows.map(Budget.fromMap).toList();
  }

  Future<void> saveBudget(Budget b) async {
    final db = await database;
    await db.insert('budgets', b.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> deleteBudget(String id) async {
    final db = await database;
    await db.delete('budgets', where: 'id = ?', whereArgs: [id]);
  }

  // ── Debts ─────────────────────────────────────────────────────────────
  Future<List<Debt>> getDebts() async {
    final db = await database;
    final rows = await db.query('debts', orderBy: 'due_date ASC');
    return rows.map(Debt.fromMap).toList();
  }

  Future<void> insertDebt(Debt d) async {
    final db = await database;
    await db.insert('debts', d.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> updateDebt(Debt d) async {
    final db = await database;
    await db.update('debts', d.toMap(), where: 'id = ?', whereArgs: [d.id]);
  }

  Future<void> deleteDebt(String id) async {
    final db = await database;
    await db.delete('debts', where: 'id = ?', whereArgs: [id]);
  }
}
