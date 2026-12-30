import 'package:flutter/foundation.dart';

/// Generic filter state manager following ChangeNotifier pattern
/// Provides type-safe filter management with change notifications
class FilterState<T> extends ChangeNotifier {
  FilterState({T? initialValue}) : _value = initialValue;

  T? _value;

  /// Current filter value
  T? get value => _value;

  /// Whether a filter is currently active
  bool get isFiltered => _value != null;

  /// Update filter value and notify listeners
  void update(T? newValue) {
    if (_value == newValue) return;
    _value = newValue;
    notifyListeners();
  }

  /// Clear filter
  void clear() => update(null);

  /// Create a query map for API calls
  Map<String, dynamic> toQuery(String key) {
    return _value == null ? {} : {key: _value};
  }

  @override
  void dispose() {
    super.dispose();
    if (kDebugMode) {
      debugPrint('[FilterState] Disposed');
    }
  }
}
