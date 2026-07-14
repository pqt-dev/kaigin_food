import 'package:kaiginfood/domain/core/app_theme_mode.dart';
import 'package:kaiginfood/domain/core/result.dart';

abstract class ThemeRepository {
  Future<Result<void>> save(AppThemeMode theme);

  Future<Result<AppThemeMode>> fetch();
}
