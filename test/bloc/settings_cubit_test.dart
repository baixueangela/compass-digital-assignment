import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:compass_digital_assignment/bloc/settings_cubit.dart';

void main() {
  group('SettingsCubit', () {
    late SettingsCubit settingsCubit;

    setUp(() {
      settingsCubit = SettingsCubit();
    });

    tearDown(() {
      settingsCubit.close();
    });

    test('initial state is false', () {
      expect(settingsCubit.state, false);
    });

    blocTest<SettingsCubit, bool>(
      'setLoading emits true when called with true',
      build: () => settingsCubit,
      act: (cubit) => cubit.setLoading(true),
      expect: () => [true],
    );

    blocTest<SettingsCubit, bool>(
      'setLoading emits false when called with false',
      build: () => settingsCubit,
      act: (cubit) => cubit.setLoading(false),
      expect: () => [false],
    );
  });
}
