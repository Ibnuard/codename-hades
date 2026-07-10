import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:codename_zeus/main.dart';

void main() {
  testWidgets('capture portrait UI for visual QA', (tester) async {
    final captureKey = GlobalKey();
    await tester.binding.setSurfaceSize(const Size(412, 915));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      RepaintBoundary(
        key: captureKey,
        child: const ProviderScope(child: CodenameZeusApp()),
      ),
    );
    await tester.pump(const Duration(milliseconds: 350));
    await _capture(captureKey, r'C:\tmp\codename-zeus-menu.png');

    await tester.tap(find.text('BEGIN RUN'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    await _capture(captureKey, r'C:\tmp\codename-zeus-run-map.png');
  });
}

Future<void> _capture(GlobalKey key, String path) async {
  final boundary = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final image = await boundary.toImage();
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  await File(path).writeAsBytes(data!.buffer.asUint8List(), flush: true);
}
