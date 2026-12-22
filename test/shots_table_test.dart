// A wide answer from Vi as it shows on a phone: SHOTS=1 SHOT_DIR=/some/dir flutter test test/shots_table_test.dart
import 'dart:io';
import 'package:askvi_app/design/text_size.dart';
import 'package:askvi_app/design/theme.dart';
import 'package:askvi_app/features/vi/vi_table.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'shots_test.dart';

void main() {
  testWidgets('shots table', (t) async {
    Directory(dir).createSync(recursive: true);
    await loadFonts();
    t.view.physicalSize = const Size(780, 1688);
    t.view.devicePixelRatio = 2;
    addTearDown(t.view.reset);
    await t.pumpWidget(RepaintBoundary(
      key: shotKey,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        builder: (context, child) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: const SoraSize(TextScaler.noScaling)), child: child!),
        home: const Scaffold(
          body: Padding(
            padding: EdgeInsets.all(16),
            child: ViTableView(data: ViTableData(['Invoice', 'Customer', 'Due date', 'Amount', 'Status'], [
              ['INV-0008', 'Atlas Handel GmbH', '17 Jan 2027', 'AED 8,425.83', 'Unpaid'],
              ['INV-0007', 'Bramwell Interiors', '9 Jan 2027', 'AED 5,250.00', 'Unpaid'],
              ['INV-0005', 'Harrington Consulting', '2 Dec 2026', 'AED 1,890.00', 'Overdue'],
            ])),
          ),
        ),
      ),
    ));
    await t.pumpAndSettle();
    await shot(t, 'table');
  }, skip: !on);
}
