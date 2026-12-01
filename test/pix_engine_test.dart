import 'package:flutter_test/flutter_test.dart';
import 'package:pix_facil/core/pix/crc16.dart';
import 'package:pix_facil/core/pix/pix_key_type.dart';
import 'package:pix_facil/core/pix/pix_key_validator.dart';
import 'package:pix_facil/core/pix/pix_payload_builder.dart';
import 'package:pix_facil/core/pix/pix_payload_validator.dart';
import 'package:pix_facil/core/util/pix_key_input_formatter.dart';

void main() {
  group('Crc16', () {
    test('calcula vetor oficial do Manual BR Code do Banco Central (1D3D)', () {
      const String bcbPartial =
          '00020126580014br.gov.bcb.pix0136123e4567-e12b-12d1-a456-426655440000'
          '5204000053039865802BR5913Fulano de Tal6008BRASILIA62070503***6304';

      expect(Crc16.calculate(bcbPartial), equals('1D3D'));
    });

    test('retorna sempre 4 caracteres hexadecimais maiúsculos', () {
      final String crc = Crc16.calculate('123456789');
      expect(crc.length, equals(4));
      expect(crc, equals('29B1')); // Vetor padrão CCITT-FALSE para "123456789"
    });
  });

  group('PixKeyValidator', () {
    test('valida e normaliza CPF', () {
      expect(PixKeyValidator.validate(PixKeyType.cpf, '529.982.247-25'), isNull);
      expect(
        PixKeyValidator.normalize(PixKeyType.cpf, '529.982.247-25'),
        equals('52998224725'),
      );
      expect(
        PixKeyValidator.validate(PixKeyType.cpf, '111.111.111-11'),
        isNotNull,
      );
      expect(
        PixKeyValidator.validate(PixKeyType.cpf, '529.982.247-00'),
        isNotNull,
      );
    });

    test('valida e normaliza CNPJ', () {
      expect(
        PixKeyValidator.validate(PixKeyType.cnpj, '11.222.333/0001-81'),
        isNull,
      );
      expect(
        PixKeyValidator.normalize(PixKeyType.cnpj, '11.222.333/0001-81'),
        equals('11222333000181'),
      );
      expect(
        PixKeyValidator.validate(PixKeyType.cnpj, '11.222.333/0001-00'),
        isNotNull,
      );
    });

    test('valida e normaliza telefone brasileiro para E.164 (+55) com DDD e 9º dígito', () {
      expect(
        PixKeyValidator.validate(PixKeyType.phone, '(11) 98765-4321'),
        isNull,
      );
      expect(
        PixKeyValidator.normalize(PixKeyType.phone, '(11) 98765-4321'),
        equals('+5511987654321'),
      );
      expect(
        PixKeyValidator.validate(PixKeyType.phone, '(11) 3456-7890'),
        isNull,
      );
      // DDD inexistente (00 / 20) ou celular de 11 dígitos sem iniciar com 9
      expect(
        PixKeyValidator.validate(PixKeyType.phone, '(00) 98765-4321'),
        isNotNull,
      );
      expect(
        PixKeyValidator.validate(PixKeyType.phone, '(11) 88765-4321'),
        isNotNull,
      );
      expect(PixKeyValidator.validate(PixKeyType.phone, '12345'), isNotNull);
    });

    test('valida e normaliza e-mail e chave aleatória (32 hex sem hífen ou UUID 36 chars)', () {
      expect(
        PixKeyValidator.validate(PixKeyType.email, 'Vendas@PixFacil.com.br'),
        isNull,
      );
      expect(
        PixKeyValidator.normalize(PixKeyType.email, 'Vendas@PixFacil.com.br'),
        equals('vendas@pixfacil.com.br'),
      );
      expect(
        PixKeyValidator.validate(PixKeyType.email, 'invalido..teste@mail.com'),
        isNotNull,
      );
      expect(
        PixKeyValidator.validate(PixKeyType.email, 'sem-arroba.com'),
        isNotNull,
      );
      expect(
        PixKeyValidator.validate(
          PixKeyType.random,
          '123e4567-e12b-12d1-a456-426655440000',
        ),
        isNull,
      );
      // 32 caracteres hexadecimais sem hífens também são aceitos e normalizados para UUID
      expect(
        PixKeyValidator.validate(
          PixKeyType.random,
          '123e4567e12b12d1a456426655440000',
        ),
        isNull,
      );
      expect(
        PixKeyValidator.normalize(
          PixKeyType.random,
          '123E4567E12B12D1A456426655440000',
        ),
        equals('123e4567-e12b-12d1-a456-426655440000'),
      );
      expect(
        PixKeyValidator.validate(PixKeyType.random, 'chave-invalida'),
        isNotNull,
      );
    });

    test('PixKeyInputFormatter aplica máscaras de CPF, CNPJ, telefone e chave aleatória', () {
      expect(
        PixKeyInputFormatter.format(PixKeyType.cpf, '52998224725'),
        equals('529.982.247-25'),
      );
      expect(
        PixKeyInputFormatter.format(PixKeyType.cnpj, '11222333000181'),
        equals('11.222.333/0001-81'),
      );
      expect(
        PixKeyInputFormatter.format(PixKeyType.phone, '11987654321'),
        equals('(11) 98765-4321'),
      );
      expect(
        PixKeyInputFormatter.format(PixKeyType.phone, '+5511987654321'),
        equals('(11) 98765-4321'),
      );
      expect(
        PixKeyInputFormatter.format(PixKeyType.phone, '1134567890'),
        equals('(11) 3456-7890'),
      );
      expect(
        PixKeyInputFormatter.format(
          PixKeyType.random,
          '123E4567E12B12D1A456426655440000',
        ),
        equals('123e4567-e12b-12d1-a456-426655440000'),
      );
    });

    test('sanitiza acentos e respeita limite de caracteres', () {
      expect(
        PixKeyValidator.sanitizeAscii('Café São João da Praça LTDA Extra', maxLength: 25),
        equals('Cafe Sao Joao da Praca LT'),
      );
      expect(
        PixKeyValidator.sanitizeAscii('São Paulo', maxLength: 15),
        equals('Sao Paulo'),
      );
    });
  });

  group('PixPayloadBuilder & PixPayloadValidator', () {
    test('gera exatamente o payload estático de referência do Banco Central', () {
      final String payload = PixPayloadBuilder.build(
        const PixPayloadRequest(
          pixKey: '123e4567-e12b-12d1-a456-426655440000',
          keyType: PixKeyType.random,
          merchantName: 'Fulano de Tal',
          merchantCity: 'BRASILIA',
          txId: '***',
        ),
      );

      expect(
        payload,
        equals(
          '00020126580014br.gov.bcb.pix0136123e4567-e12b-12d1-a456-426655440000'
          '5204000053039865802BR5913Fulano de Tal6008BRASILIA62070503***63041D3D',
        ),
      );
      expect(PixPayloadValidator.validate(payload).isValid, isTrue);
    });

    test('gera BR Code válido com valor em centavos, descrição e sanitização ASCII', () {
      final String payload = PixPayloadBuilder.build(
        const PixPayloadRequest(
          pixKey: '(11) 99999-8888',
          keyType: PixKeyType.phone,
          merchantName: 'Padaria Pão Quente',
          merchantCity: 'São Paulo',
          amountCents: 2450,
          txId: 'PF20260001',
          description: 'Café + Pão de Queijo',
        ),
      );

      final PixValidationResult validation =
          PixPayloadValidator.validate(payload);
      expect(validation.isValid, isTrue, reason: validation.errors.join(', '));
      expect(validation.fields['54'], equals('24.50'));
      expect(validation.fields['59'], equals('Padaria Pao Quente'));
      expect(validation.fields['60'], equals('Sao Paulo'));

      final Map<String, String>? field26 =
          PixPayloadValidator.parseTlv(validation.fields['26']!);
      expect(field26?['00'], equals('br.gov.bcb.pix'));
      expect(field26?['01'], equals('+5511999998888'));
      expect(field26?['02'], equals('Cafe + Pao de Queijo'));
    });

    test('detecta CRC16 adulterado na validação', () {
      final String valid = PixPayloadBuilder.build(
        const PixPayloadRequest(
          pixKey: 'loja@exemplo.com',
          keyType: PixKeyType.email,
          merchantName: 'Loja Teste',
          merchantCity: 'Curitiba',
          amountCents: 1000,
        ),
      );

      final String tampered = '${valid.substring(0, valid.length - 4)}FFFF';
      final PixValidationResult result = PixPayloadValidator.validate(tampered);
      expect(result.isValid, isFalse);
      expect(
        result.errors.any((String e) => e.contains('CRC16')),
        isTrue,
      );
    });

    test('lança PixPayloadException para chave inválida', () {
      expect(
        () => PixPayloadBuilder.build(
          const PixPayloadRequest(
            pixKey: '000.000.000-00',
            keyType: PixKeyType.cpf,
            merchantName: 'Teste',
            merchantCity: 'Recife',
            amountCents: 500,
          ),
        ),
        throwsA(isA<PixPayloadException>()),
      );
    });
  });
}
