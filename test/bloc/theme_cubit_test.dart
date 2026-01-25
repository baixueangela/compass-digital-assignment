import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:compass_digital_assignment/bloc/theme_cubit.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('ThemeCubit', () {
    late ThemeCubit themeCubit;

    setUp(() async {
      // Clear shared preferences before each test
      SharedPreferences.setMockInitialValues({});
      themeCubit = ThemeCubit();
      // Wait for _loadTheme to complete
      await Future.delayed(const Duration(milliseconds: 100));
    });

    tearDown(() {
      themeCubit.close();
    });

    test('initial state is false (light mode)', () async {
      expect(themeCubit.state, false);
    });

    blocTest<ThemeCubit, bool>(
      'emits true when toggleTheme is called from light mode',
      build: () => themeCubit,
      act: (cubit) => cubit.toggleTheme(),
      wait: const Duration(milliseconds: 100),
      expect: () => [true],
    );

    blocTest<ThemeCubit, bool>(
      'emits false when toggleTheme is called twice',
      build: () => themeCubit,
      act: (cubit) async {
        await cubit.toggleTheme();
        await cubit.toggleTheme();
      },
      wait: const Duration(milliseconds: 100),
      expect: () => [true, false],
    );

    blocTest<ThemeCubit, bool>(
      'setTheme sets dark mode to true',
      build: () => themeCubit,
      act: (cubit) => cubit.setTheme(true),
      wait: const Duration(milliseconds: 100),
      expect: () => [true],
    );
  });
}
