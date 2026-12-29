/// An explicit asynchronous state: loading, data, or error.
///
/// Screens render one of the three states, so a slow or failed request never
/// silently shows an empty list.
class AsyncValue<T> {
  const AsyncValue.loading()
      : value = null,
        error = null,
        isLoading = true;

  const AsyncValue.data(T this.value)
      : error = null,
        isLoading = false;

  const AsyncValue.error(Object this.error)
      : value = null,
        isLoading = false;

  final T? value;
  final Object? error;
  final bool isLoading;

  bool get hasValue => value != null;
  bool get hasError => error != null;

  /// Maps the three states to a widget.
  R when<R>({
    required R Function() onLoading,
    required R Function(T value) onData,
    required R Function(Object error) onError,
  }) {
    final T? current = value;
    if (isLoading) {
      return onLoading();
    }
    if (current != null) {
      return onData(current);
    }
    return onError(error ?? 'Something went wrong.');
  }
}
