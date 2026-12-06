/// Callback configuration for [FComposer.compose].
///
/// The Go backend always answers with a `StandardResponse` envelope, so the
/// envelope rules (HTTP 200 + code == 0) live in the composer, not in this
/// object. Callers only supply how to parse a successful payload and what to
/// do with the result.
class FRequestCallback<T> {
  /// Converts the `data` field of a successful envelope into [T].
  final T Function(dynamic data) parse;

  /// Called after a successful parse.
  final void Function(T data)? onSuccess;

  /// Called with the outcome (true = parsed successfully).
  final void Function(bool isSuccessful)? onComplete;

  /// Whether the composer shows a toast on failures.
  final bool showNetworkErrorToast;

  FRequestCallback({
    required this.parse,
    this.onSuccess,
    this.onComplete,
    this.showNetworkErrorToast = true,
  });
}
