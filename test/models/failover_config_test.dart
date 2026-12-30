import 'dart:convert';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/core/api/mapping.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, Object?> _encoded(Map<String, Object?> raw) =>
    jsonDecode(jsonEncode(raw)) as Map<String, Object?>;

void main() {
  group('Auto failover config', () {
    test('AppSettingProps failover defaults survive JSON round-trip', () {
      const props = AppSettingProps();
      final restored = AppSettingProps.fromJson(_encoded(props.toJson()));
      expect(restored.autoFailover, true);
      expect(restored.failoverInterval, defaultFailoverInterval);
      expect(restored.failoverMaxFailed, defaultFailoverMaxFailed);
      expect(restored.failoverTimeout, defaultFailoverTimeout);
      expect(restored.failoverStrategy, FailoverStrategy.fastest);
      expect(restored.failoverCloseConnections, true);
    });

    test('AppSettingProps custom failover values survive JSON round-trip', () {
      const props = AppSettingProps(
        autoFailover: false,
        failoverInterval: 30,
        failoverMaxFailed: 3,
        failoverTimeout: 5000,
        failoverStrategy: FailoverStrategy.sequential,
        failoverCloseConnections: false,
      );
      final restored = AppSettingProps.fromJson(_encoded(props.toJson()));
      expect(restored.autoFailover, false);
      expect(restored.failoverInterval, 30);
      expect(restored.failoverMaxFailed, 3);
      expect(restored.failoverTimeout, 5000);
      expect(restored.failoverStrategy, FailoverStrategy.sequential);
      expect(restored.failoverCloseConnections, false);
    });

    test('configPatchOf serializes failover CoreOptions under options', () {
      final json = configPatchOf(
        const PatchClashConfig(),
        authentication: const [],
        hostCredential: '',
        options: const CoreOptions(
          testUrl: 'http://t',
          skipCertVerify: true,
          delayTestTimeout: 5000,
          mitmCapture: true,
          autoFailover: true,
          failoverInterval: 10,
          failoverMaxFailed: 3,
          failoverTimeout: 3000,
          failoverStrategy: FailoverStrategy.sequential,
          failoverCloseConnections: false,
        ),
      ).toJson();
      expect(json['options'], {
        'testUrl': 'http://t',
        'skipCertVerify': true,
        'delayTestTimeout': 5000,
        'mitmCapture': true,
        'autoFailover': true,
        'failoverInterval': 10,
        'failoverMaxFailed': 3,
        'failoverTimeout': 3000,
        'failoverStrategy': 'sequential',
        'failoverCloseConnections': false,
      });
    });
  });
}
