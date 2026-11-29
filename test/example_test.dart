import 'dart:async';

import 'package:test/test.dart';

import '../example/dart_helper_utils_example.dart' as example;

void main() {
  test('the package example parses its English and HTTP dates', () async {
    final output = <String>[];
    await runZoned(
      example.main,
      zoneSpecification: ZoneSpecification(
        print: (self, parent, zone, line) => output.add(line),
      ),
    );

    expect(
      output,
      containsAllInOrder([
        '2024-06-09 15:30:00.000',
        '2024-06-11 14:15:00.000',
        'Parsed DateTime: 2024-08-30T12:00:00.000Z',
        'Date string: "Wed, 31 Feb 2024 12:00:00 GMT" (Invalid date)',
        'Parsing failed (DateTime is null)',
        'Parsed DateTime: 2024-02-29T12:00:00.000Z',
      ]),
    );
  });
}
