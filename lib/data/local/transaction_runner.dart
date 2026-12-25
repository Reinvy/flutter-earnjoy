/// Abstraksi transaksi agar domain service dapat diuji dengan unit test
/// tanpa bergantung pada ObjectBox native store.
abstract class TransactionRunner {
  T runInTransaction<T>(T Function() action);
}

/// Implementasi passthrough untuk unit test in-memory.
class PassthroughTransactionRunner implements TransactionRunner {
  const PassthroughTransactionRunner();

  @override
  T runInTransaction<T>(T Function() action) => action();
}
