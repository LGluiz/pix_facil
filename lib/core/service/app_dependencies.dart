import 'package:pix_facil/data/datasource/app_database.dart';
import 'package:pix_facil/data/repository/pix_profile_repository.dart';
import 'package:pix_facil/data/repository/product_repository.dart';
import 'package:pix_facil/data/repository/transaction_repository.dart';
import 'package:pix_facil/ui/screen/settings/theme_view_model.dart';

/// Contêiner simples e testável de dependências locais (100% offline).
class AppDependencies {
  AppDependencies._({
    required this.database,
    required this.pixProfileRepository,
    required this.productRepository,
    required this.transactionRepository,
    required this.themeViewModel,
  });

  static AppDependencies? _instance;

  static AppDependencies get instance {
    _instance ??= create();
    return _instance!;
  }

  static AppDependencies create({AppDatabase? database}) {
    final AppDatabase db = database ?? AppDatabase();
    return AppDependencies._(
      database: db,
      pixProfileRepository: PixProfileRepository(db),
      productRepository: ProductRepository(db),
      transactionRepository: TransactionRepository(db),
      themeViewModel: ThemeViewModel(),
    );
  }

  static void overrideForTest(AppDependencies deps) {
    _instance = deps;
  }

  final AppDatabase database;
  final PixProfileRepository pixProfileRepository;
  final ProductRepository productRepository;
  final TransactionRepository transactionRepository;
  final ThemeViewModel themeViewModel;
}
