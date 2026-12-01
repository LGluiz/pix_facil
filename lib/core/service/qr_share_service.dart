import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:pix_facil/core/util/util.dart';
import 'package:pix_facil/data/model/transaction_model.dart';
import 'package:share_plus/share_plus.dart';

/// Serviço responsável por capturar o QR Code em PNG e compartilhar
/// junto com o código Pix Copia e Cola (RF13 / RF16).
class QrShareService {
  QrShareService._();

  static Future<void> shareQrCode({
    required GlobalKey repaintBoundaryKey,
    required TransactionModel transaction,
  }) async {
    final String valor = Util.formatarCentavos(transaction.totalCents);
    final String text = (StringBuffer()
          ..writeln('Cobrança Pix Fácil')
          ..writeln('Recebedor: ${transaction.receiverMerchantName}')
          ..writeln('Valor: $valor')
          ..writeln()
          ..writeln('Pix Copia e Cola:')
          ..write(transaction.payload))
        .toString();

    final RenderObject? renderObject =
        repaintBoundaryKey.currentContext?.findRenderObject();

    if (renderObject is RenderRepaintBoundary) {
      final ui.Image image = await renderObject.toImage(pixelRatio: 3.0);
      final ByteData? byteData =
          await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();

      if (byteData != null) {
        final Directory tempDir = await getTemporaryDirectory();
        final String filePath = p.join(
          tempDir.path,
          'pix_facil_${transaction.id}.png',
        );
        final File file = File(filePath);
        await file.writeAsBytes(byteData.buffer.asUint8List(), flush: true);

        await SharePlus.instance.share(
          ShareParams(
            files: <XFile>[XFile(file.path, mimeType: 'image/png')],
            text: text,
            subject: 'Cobrança Pix — $valor',
          ),
        );
        return;
      }
    }

    // Fallback seguro caso o RenderRepaintBoundary ainda não esteja disponível.
    await SharePlus.instance.share(
      ShareParams(
        text: text,
        subject: 'Cobrança Pix — $valor',
      ),
    );
  }
}
