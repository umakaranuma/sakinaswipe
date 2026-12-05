/// Runs an asynchronous load once and hands out the same result afterwards.
/// A failed load is forgotten, so asking again retries it.
class Memoized<T> {
  Memoized(this._create);

  final Future<T> Function() _create;
  Future<T>? _value;

  Future<T> call() => _value ??= _run();

  Future<T> _run() async {
    try {
      return await _create();
    } on Object {
      _value = null;
      rethrow;
    }
  }
}
