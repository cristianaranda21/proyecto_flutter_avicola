import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';
import 'package:printing/src/interface.dart';
import 'package:printing/src/method_channel.dart';

import 'package:app_avicola/main.dart';
import 'package:app_avicola/routes.dart';

void main() {
  testWidgets('production report shows category metrics and detailed columns', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
    tester
        .state<NavigatorState>(find.byType(Navigator).first)
        .pushReplacementNamed(AppRoutes.reportes);
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(ElevatedButton, 'Generar reporte'));
    await tester.pumpAndSettle();

    final previousPrintingPlatform = PrintingPlatform.instance;
    final printingPlatform = _CapturingPrintingPlatform();
    PrintingPlatform.instance = printingPlatform;
    addTearDown(() => PrintingPlatform.instance = previousPrintingPlatform);

    await tester.tap(find.text('Descargar PDF'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(printingPlatform.bytes, isNotNull);
    expect(String.fromCharCodes(printingPlatform.bytes!.take(4)), '%PDF');

    expect(find.text('Huevos buenos'), findsOneWidget);
    expect(find.text('Tasa de merma'), findsOneWidget);
    expect(find.text('Descargar PDF'), findsOneWidget);
    expect(find.byType(DataTable), findsOneWidget);
    expect(find.text('Responsable'), findsOneWidget);
    expect(tester.takeException(), isNull);

    tester.view.physicalSize = const Size(390, 844);
    await tester.pumpAndSettle();
    expect(find.text('Descargar PDF'), findsOneWidget);
    expect(find.textContaining('Buenos:'), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}

class _CapturingPrintingPlatform extends MethodChannelPrinting {
  Uint8List? bytes;

  @override
  Future<bool> layoutPdf(
    Printer? printer,
    LayoutCallback onLayout,
    String name,
    PdfPageFormat format,
    bool dynamicLayout,
    bool usePrinterSettings,
    OutputType outputType,
    bool forceCustomPrintPaper,
    bool windowsModernDialog,
  ) async {
    bytes = await onLayout(PdfPageFormat.a4.landscape);
    return true;
  }
}
