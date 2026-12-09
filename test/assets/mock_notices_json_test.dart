import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:ten_minutes_school/features/notices/domain/entities/notice_category.dart';

/// Checks that the mock data matches what the brief and the app expect.
void main() {
  final json = jsonDecode(
    File('assets/mock/notices.json').readAsStringSync(),
  ) as Map<String, dynamic>;
  final notices = (json['notices'] as List).cast<Map<String, dynamic>>();

  test('has a parseable server_time', () {
    expect(DateTime.tryParse(json['server_time'] as String), isNotNull);
  });

  test('has 12 notices with unique ids', () {
    expect(notices, hasLength(12));
    expect(notices.map((n) => n['id']).toSet(), hasLength(12));
  });

  test('every notice has English and Bangla text and valid fields', () {
    final categories = NoticeCategory.values.map((c) => c.name).toSet();
    for (final n in notices) {
      final id = n['id'];
      for (final key in ['title_en', 'title_bn', 'body_en', 'body_bn']) {
        expect(
          n[key],
          isA<String>().having((s) => s.trim(), key, isNotEmpty),
          reason: '$id.$key',
        );
      }
      expect(categories, contains(n['category']), reason: '$id.category');
      expect(n['is_read'], isA<bool>(), reason: '$id.is_read');
      expect(
        DateTime.tryParse(n['published_at'] as String),
        isNotNull,
        reason: '$id.published_at',
      );
    }
  });

  test('mixes read and unread, covers every category, has attachments', () {
    expect(notices.where((n) => n['is_read'] == false), isNotEmpty);
    expect(notices.where((n) => n['is_read'] == true), isNotEmpty);
    expect(
      notices.map((n) => n['category']).toSet(),
      NoticeCategory.values.map((c) => c.name).toSet(),
    );
    expect(notices.where((n) => n['link'] != null), isNotEmpty);
  });

  test('no notice is published after server_time', () {
    final serverTime = DateTime.parse(json['server_time'] as String);
    for (final n in notices) {
      final at = DateTime.parse(n['published_at'] as String);
      expect(at.isAfter(serverTime), isFalse, reason: '${n['id']}');
    }
  });
}
