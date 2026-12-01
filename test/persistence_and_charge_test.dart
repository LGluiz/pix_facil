import 'package:flutter_test/flutter_test.dart';
import 'package:pix_facil/core/pix/pix_key_type.dart';
import 'package:pix_facil/core/pix/pix_payload_validator.dart';
import 'package:pix_facil/core/util/util.dart';
import 'package:pix_facil/data/datasource/app_database.dart';
import 'package:pix_facil/data/model/pix_profile_model.dart';
import 'package:pix_facil/data/model/product_model.dart';
import 'package:pix_facil/data/model/transaction_model.dart';
import 'package:pix_facil/data/model/transaction_status.dart';
import 'package:pix_facil/data/repository/pix_profile_repository.dart';
import 'package:pix_facil/data/repository/product_repository.dart';
import 'package:pix_facil/data/repository/transaction_repository.dart';
import 'package:pix_facil/ui/screen/new_charge/new_charge_view_model.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  late AppDatabase appDb;
  late PixProfileRepository profileRepo;
  late ProductRepository productRepo;
  late TransactionRepository txRepo;

  setUp(() async {
    final Database rawDb = await databaseFactoryFfi.openDatabase(
      inMemoryDatabasePath,
      options: OpenDatabaseOptions(
        version: AppDatabase.databaseVersion,
        onConfigure: (Database db) async {
          await db.execute('PRAGMA foreign_keys = ON');
        },
        onCreate: AppDatabase.createSchema,
      ),
    );
    appDb = AppDatabase(customDatabase: rawDb);
    profileRepo = PixProfileRepository(appDb);
    productRepo = ProductRepository(appDb);
    txRepo = TransactionRepository(appDb);
  });

  tearDown(() async {
    await appDb.close();
  });

  group('Cálculos monetários em centavos (RNF05)', () {
    test('formata e faz parse de centavos sem erro de ponto flutuante', () {
      expect(Util.formatarCentavos(0), equals('R\$ 0,00'));
      expect(Util.formatarCentavos(2400), equals('R\$ 24,00'));
      expect(Util.formatarCentavos(125099), equals('R\$ 1.250,99'));
      expect(Util.parseCentavos('R\$ 1.250,99'), equals(125099));
      expect(Util.centavosParaDecimalPix(1999), equals('19.99'));
    });
  });

  group('Persistência SQLite — Múltiplos Perfis Pix', () {
    test('garante exatamente uma chave padrão ao cadastrar, trocar e excluir', () async {
      final PixProfileModel p1 = PixProfileModel(
        id: 'p1',
        label: 'Loja Principal',
        keyType: PixKeyType.email,
        pixKey: 'loja@teste.com',
        merchantName: 'Loja Principal',
        merchantCity: 'Sao Paulo',
        isDefault: true,
        createdAt: DateTime(2026, 1, 1),
      );
      final PixProfileModel p2 = PixProfileModel(
        id: 'p2',
        label: 'Pessoal',
        keyType: PixKeyType.phone,
        pixKey: '+5511999998888',
        merchantName: 'Joao Silva',
        merchantCity: 'Campinas',
        isDefault: false,
        createdAt: DateTime(2026, 1, 2),
      );

      await profileRepo.save(p1);
      await profileRepo.save(p2);

      expect((await profileRepo.getDefault())?.id, equals('p1'));

      await profileRepo.setDefault('p2');
      expect((await profileRepo.getDefault())?.id, equals('p2'));

      // Ao excluir a padrão (p2), p1 deve assumir como padrão automaticamente
      await profileRepo.delete('p2');
      final List<PixProfileModel> remaining = await profileRepo.getAll();
      expect(remaining.length, equals(1));
      expect(remaining.first.id, equals('p1'));
      expect(remaining.first.isDefault, isTrue);
    });
  });

  group('Checkout, Quantidades e Imutabilidade Histórica (Regras #3, #4, #5, #8)', () {
    test('calcula quantidades + manual, gera payload válido e preserva histórico após editar/excluir produto e perfil', () async {
      final PixProfileModel profile = PixProfileModel(
        id: 'prof-1',
        label: 'Balcão',
        keyType: PixKeyType.email,
        pixKey: 'caixa@cafe.com',
        merchantName: 'Cafe Central',
        merchantCity: 'Curitiba',
        isDefault: true,
        createdAt: DateTime(2026, 1, 1),
      );
      await profileRepo.save(profile);

      final ProductModel coffee = ProductModel(
        id: 'prod-1',
        name: 'Café Expresso',
        priceCents: 650,
        category: 'Bebidas',
        isActive: true,
        createdAt: DateTime(2026, 1, 1),
      );
      final ProductModel cake = ProductModel(
        id: 'prod-2',
        name: 'Bolo de Cenoura',
        priceCents: 1100,
        category: 'Alimentos',
        isActive: true,
        createdAt: DateTime(2026, 1, 1),
      );
      await productRepo.save(coffee);
      await productRepo.save(cake);

      final NewChargeViewModel vm = NewChargeViewModel(
        pixProfileRepository: profileRepo,
        productRepository: productRepo,
        transactionRepository: txRepo,
      );
      await vm.load();

      // 2x Café (1300) + 1x Bolo (1100) = 2400 centavos (R$ 24,00)
      vm.incrementProduct(coffee);
      vm.incrementProduct(coffee);
      vm.incrementProduct(cake);
      expect(vm.productsSubtotalCents, equals(2400));
      expect(vm.totalCents, equals(2400));

      // Adiciona valor manual extra de R$ 1,50 (150 centavos) -> total 2550
      vm.appendDigit('1');
      vm.appendDigit('5');
      vm.appendDigit('0');
      expect(vm.manualCents, equals(150));
      expect(vm.totalCents, equals(2550));

      final TransactionModel? created = await vm.generateCharge();
      expect(created, isNotNull);
      expect(created!.status, equals(TransactionStatus.pending));
      expect(created.paidAt, isNull);
      expect(created.totalCents, equals(2550));
      expect(PixPayloadValidator.validate(created.payload).isValid, isTrue);
      expect(created.items.length, equals(3));

      // Agora edita o preço do Café, exclui o Bolo e altera o nome do Perfil
      await productRepo.save(coffee.copyWith(name: 'Café Gourmet', priceCents: 999));
      await productRepo.delete(cake.id);
      await profileRepo.save(profile.copyWith(merchantName: 'Outro Nome'));

      // A cobrança salva no histórico DEVE preservar nome, preço e recebedor originais!
      final TransactionModel? reloaded = await txRepo.getById(created.id);
      expect(reloaded, isNotNull);
      expect(reloaded!.receiverMerchantName, equals('Cafe Central'));
      expect(reloaded.receiverPixKey, equals('caixa@cafe.com'));
      expect(reloaded.totalCents, equals(2550));

      final savedCoffee = reloaded.items.firstWhere((i) => i.productId == 'prod-1');
      expect(savedCoffee.productName, equals('Café Expresso'));
      expect(savedCoffee.unitPriceCents, equals(650));
      expect(savedCoffee.quantity, equals(2));
      expect(savedCoffee.subtotalCents, equals(1300));

      final savedCake = reloaded.items.firstWhere((i) => i.productId == 'prod-2');
      expect(savedCake.productName, equals('Bolo de Cenoura'));
      expect(savedCake.unitPriceCents, equals(1100));

      // Alteração manual de status: Pendente -> Pago -> Cancelado
      final TransactionModel? paid = await txRepo.markAsPaid(created.id);
      expect(paid?.status, equals(TransactionStatus.paid));
      expect(paid?.paidAt, isNotNull);

      final TransactionSummary summary = await txRepo.getSummary();
      expect(summary.paidCount, equals(1));
      expect(summary.paidCents, equals(2550));
      expect(summary.pendingCount, equals(0));

      // Não permite excluir cobrança paga (somente canceladas podem ser excluídas)
      expect(await txRepo.deleteCancelled(created.id), isFalse);
      expect(await txRepo.getById(created.id), isNotNull);

      final TransactionModel? cancelled = await txRepo.cancel(created.id);
      expect(cancelled?.status, equals(TransactionStatus.cancelled));
      expect(cancelled?.paidAt, isNull);

      // Após cancelada, permite excluir definitivamente do histórico
      expect(await txRepo.deleteCancelled(created.id), isTrue);
      expect(await txRepo.getById(created.id), isNull);

      vm.dispose();
    });

    test('permite gerar cobrança manual sem nenhum produto cadastrado (Regra #6)', () async {
      await profileRepo.save(
        PixProfileModel(
          id: 'prof-only',
          label: 'Autônomo',
          keyType: PixKeyType.cpf,
          pixKey: '52998224725',
          merchantName: 'Maria Souza',
          merchantCity: 'Recife',
          isDefault: true,
          createdAt: DateTime(2026, 1, 1),
        ),
      );

      final NewChargeViewModel vm = NewChargeViewModel(
        pixProfileRepository: profileRepo,
        productRepository: productRepo,
        transactionRepository: txRepo,
      );
      await vm.load();
      vm.setManualCents(2400);

      final TransactionModel? created = await vm.generateCharge();
      expect(created, isNotNull);
      expect(created!.totalCents, equals(2400));
      expect(created.items, isEmpty);
      expect(PixPayloadValidator.validate(created.payload).isValid, isTrue);

      vm.dispose();
    });
  });
}
