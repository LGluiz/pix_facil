import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

/// Banco de dados local SQLite do Pix Fácil (100% offline, RNF02).
class AppDatabase {
  AppDatabase({Database? customDatabase}) : _db = customDatabase;

  static const String databaseName = 'pix_facil.db';
  static const int databaseVersion = 1;

  static const String tablePixProfiles = 'pix_profiles';
  static const String tableProducts = 'products';
  static const String tableTransactions = 'transactions';
  static const String tableTransactionItems = 'transaction_items';

  Database? _db;

  Future<Database> get database async {
    if (_db != null && _db!.isOpen) {
      return _db!;
    }
    _db = await _open();
    return _db!;
  }

  Future<Database> _open() async {
    final String dbDir = await getDatabasesPath();
    final String path = p.join(dbDir, databaseName);

    return openDatabase(
      path,
      version: databaseVersion,
      onConfigure: (Database db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: createSchema,
      onUpgrade: _onUpgrade,
    );
  }

  /// Cria todas as tabelas iniciais. Público para reuso em bancos em memória nos testes.
  static Future<void> createSchema(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $tablePixProfiles (
        id TEXT PRIMARY KEY,
        label TEXT NOT NULL,
        key_type TEXT NOT NULL,
        pix_key TEXT NOT NULL,
        merchant_name TEXT NOT NULL,
        merchant_city TEXT NOT NULL,
        is_default INTEGER NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE $tableProducts (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        price_cents INTEGER NOT NULL,
        category TEXT NOT NULL DEFAULT 'Geral',
        is_active INTEGER NOT NULL DEFAULT 1,
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE $tableTransactions (
        id TEXT PRIMARY KEY,
        pix_profile_id TEXT,
        receiver_label TEXT NOT NULL,
        receiver_key_type TEXT NOT NULL,
        receiver_pix_key TEXT NOT NULL,
        receiver_merchant_name TEXT NOT NULL,
        receiver_merchant_city TEXT NOT NULL,
        total_cents INTEGER NOT NULL,
        payload TEXT NOT NULL,
        status TEXT NOT NULL,
        description TEXT,
        created_at TEXT NOT NULL,
        paid_at TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE $tableTransactionItems (
        id TEXT PRIMARY KEY,
        transaction_id TEXT NOT NULL,
        product_id TEXT,
        product_name TEXT NOT NULL,
        unit_price_cents INTEGER NOT NULL,
        quantity INTEGER NOT NULL,
        subtotal_cents INTEGER NOT NULL,
        FOREIGN KEY (transaction_id) REFERENCES $tableTransactions(id) ON DELETE CASCADE
      )
    ''');

    await db.execute(
      'CREATE INDEX idx_transactions_created_at ON $tableTransactions(created_at DESC)',
    );
    await db.execute(
      'CREATE INDEX idx_transactions_status ON $tableTransactions(status)',
    );
    await db.execute(
      'CREATE INDEX idx_transaction_items_tx ON $tableTransactionItems(transaction_id)',
    );
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    // Espaço reservado para migrations futuras preservando dados do usuário.
  }

  Future<void> close() async {
    if (_db != null && _db!.isOpen) {
      await _db!.close();
      _db = null;
    }
  }
}
