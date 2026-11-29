import 'dart:convert';

import 'package:dart_helper_utils/dart_helper_utils.dart';
import 'package:test/test.dart';

void main() {
  group('Bidi string extensions', () {
    test('LTR detection helpers', () {
      const text = 'Hello world';
      expect(text.startsWithLtr(), isTrue);
      expect(text.endsWithLtr(), isTrue);
      expect(text.hasAnyLtr(), isTrue);
      expect(text.hasAnyRtl(), isFalse);
    });

    test('isRtlLanguage uses language codes', () {
      expect('ar'.isRtlLanguage(), isTrue);
      expect('en'.isRtlLanguage(), isFalse);
    });

    test('HTML and Unicode output preserve the specified direction', () {
      const html = '<b>שלום</b>';
      expect(html.wrapWithSpan(), const HtmlEscape().convert(html));
      expect(html.wrapWithSpan(isHtml: true), html);
      expect(html.wrapWithUnicode(), html);
      expect(
        'שלום'.wrapWithSpan(textDirection: textDirectionLTR, resetDir: false),
        'שלום',
      );
      expect(
        textDirectionLTR.toBidiFormatter().wrapWithSpan(
          'שלום',
          resetDir: false,
        ),
        '<span dir=rtl>שלום</span>',
      );
    });
  });

  group('7.0.0 renamed bidi helper', () {
    test('enforceRtl pairs with enforceLtr', () {
      expect('abc'.enforceRtl(), Bidi.enforceRtlInText('abc'));
      expect('abc'.enforceLtr(), Bidi.enforceLtrInText('abc'));
    });
  });
}
