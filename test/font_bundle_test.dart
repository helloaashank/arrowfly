import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// The app's font ships inside it, so a first launch without internet
/// still looks right. Quicksand is bundled as assets (see pubspec.yaml
/// and assets/fonts/OFL.txt) — nothing is fetched at runtime.
void main() {
  testWidgets('every bundled Quicksand weight loads without internet',
      (t) async {
    await t.runAsync(() async {
      final loader = FontLoader('Quicksand');
      for (final asset in [
        'assets/fonts/Quicksand-Regular.ttf',
        'assets/fonts/Quicksand-Medium.ttf',
        'assets/fonts/Quicksand-SemiBold.ttf',
        'assets/fonts/Quicksand-Bold.ttf',
      ]) {
        loader.addFont(rootBundle.load(asset));
      }
      await loader.load();
    });
    expect(t.takeException(), isNull);
  });
}
