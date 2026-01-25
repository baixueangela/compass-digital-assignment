import 'package:flutter_bloc/flutter_bloc.dart';

/// Simple cubit to track whether the Settings UI is performing a short operation
/// (e.g. fetching current location) so the UI can show a loading indicator.
class SettingsCubit extends Cubit<bool> {
  SettingsCubit() : super(false);

  void setLoading(bool value) => emit(value);

  Future<T> withLoading<T>(Future<T> Function() action) async {
    setLoading(true);
    try {
      return await action();
    } finally {
      setLoading(false);
    }
  }
}
