import 'package:earnjoy/core/utils/date_utils.dart';
import 'package:earnjoy/data/local/objectbox_database.dart';
import 'package:earnjoy/data/models/transaction.dart';
import 'package:earnjoy/objectbox.g.dart';

abstract class TransactionRepository {
  int saveTransaction(Transaction transaction);
  bool deleteTransaction(int id);
  List<Transaction> getAllTransactions();
  List<Transaction> getTransactionsInRange(DateTime start, DateTime end);
  double getTodayEarnedPoints();
  double getMonthlyRedeemedPoints();
  int getMonthlyRedeemCountByLabel(String label);
  double getWeeklyEarnedPoints();
  int getWeeklyRedeemedCount();
  double getTotalEarnedPoints();
  int getTotalRedeemCount();
  double getEarnedSince(DateTime since);
  void renameRedeemTransactions(String oldLabel, String newLabel);
  Transaction? findLatestMatchingTransaction(
    String type,
    String label,
    double amount,
  );
}

class ObjectBoxTransactionRepository implements TransactionRepository {
  final ObjectBoxDatabase _db;

  ObjectBoxTransactionRepository(this._db);

  Box<Transaction> get _box => _db.store.box<Transaction>();

  @override
  int saveTransaction(Transaction transaction) => _box.put(transaction);

  @override
  bool deleteTransaction(int id) => _box.remove(id);

  @override
  List<Transaction> getAllTransactions() {
    final query = _box
        .query()
        .order(Transaction_.date, flags: Order.descending)
        .build();
    try {
      return query.find();
    } finally {
      query.close();
    }
  }

  @override
  List<Transaction> getTransactionsInRange(DateTime start, DateTime end) {
    final query = _box
        .query(
          Transaction_.date.between(
            start.millisecondsSinceEpoch,
            end.millisecondsSinceEpoch,
          ),
        )
        .order(Transaction_.date, flags: Order.descending)
        .build();
    try {
      return query.find();
    } finally {
      query.close();
    }
  }

  @override
  double getTodayEarnedPoints() {
    final now = DateTime.now();
    final txs = getTransactionsInRange(
      AppDateUtils.startOfDay(now),
      AppDateUtils.endOfDay(now),
    );
    return txs
        .where((t) => t.isEarn)
        .fold(0.0, (sum, t) => sum + t.amount);
  }

  @override
  double getMonthlyRedeemedPoints() {
    final now = DateTime.now();
    final query = _box
        .query(
          Transaction_.type.equals(TransactionType.redeem).and(
                Transaction_.date.between(
                  AppDateUtils.startOfMonth(now).millisecondsSinceEpoch,
                  AppDateUtils.endOfMonth(now).millisecondsSinceEpoch,
                ),
              ),
        )
        .build();
    try {
      return query.find().fold(0.0, (sum, t) => sum + t.amount);
    } finally {
      query.close();
    }
  }

  @override
  int getMonthlyRedeemCountByLabel(String label) {
    final now = DateTime.now();
    final query = _box
        .query(
          Transaction_.type
              .equals(TransactionType.redeem)
              .and(Transaction_.label.equals(label))
              .and(
                Transaction_.date.between(
                  AppDateUtils.startOfMonth(now).millisecondsSinceEpoch,
                  AppDateUtils.endOfMonth(now).millisecondsSinceEpoch,
                ),
              ),
        )
        .build();
    try {
      return query.count();
    } finally {
      query.close();
    }
  }

  @override
  double getWeeklyEarnedPoints() {
    final cutoff = DateTime.now().subtract(const Duration(days: 7));
    return getEarnedSince(cutoff);
  }

  @override
  int getWeeklyRedeemedCount() {
    final now = DateTime.now();
    final cutoff = now.subtract(const Duration(days: 7));
    final query = _box
        .query(
          Transaction_.type.equals(TransactionType.redeem).and(
                Transaction_.date.between(
                  cutoff.millisecondsSinceEpoch,
                  now.millisecondsSinceEpoch,
                ),
              ),
        )
        .build();
    try {
      return query.count();
    } finally {
      query.close();
    }
  }

  @override
  double getTotalEarnedPoints() {
    final query =
        _box.query(Transaction_.type.equals(TransactionType.earn)).build();
    try {
      return query.find().fold(0.0, (sum, t) => sum + t.amount);
    } finally {
      query.close();
    }
  }

  @override
  int getTotalRedeemCount() {
    final query =
        _box.query(Transaction_.type.equals(TransactionType.redeem)).build();
    try {
      return query.count();
    } finally {
      query.close();
    }
  }

  @override
  double getEarnedSince(DateTime since) {
    final query = _box
        .query(
          Transaction_.type.equals(TransactionType.earn).and(
                Transaction_.date.greaterOrEqual(since.millisecondsSinceEpoch),
              ),
        )
        .build();
    try {
      return query.find().fold(0.0, (sum, t) => sum + t.amount);
    } finally {
      query.close();
    }
  }

  @override
  void renameRedeemTransactions(String oldLabel, String newLabel) {
    if (oldLabel == newLabel) return;
    final query = _box
        .query(
          Transaction_.type
              .equals(TransactionType.redeem)
              .and(Transaction_.label.equals(oldLabel)),
        )
        .build();
    try {
      final matches = query.find();
      for (final tx in matches) {
        tx.label = newLabel;
      }
      if (matches.isNotEmpty) {
        _box.putMany(matches);
      }
    } finally {
      query.close();
    }
  }

  @override
  Transaction? findLatestMatchingTransaction(
    String type,
    String label,
    double amount,
  ) {
    final query = _box
        .query(
          Transaction_.type
              .equals(type)
              .and(Transaction_.label.equals(label)),
        )
        .order(Transaction_.date, flags: Order.descending)
        .build();
    try {
      final candidates = query.find();
      return candidates
          .where((t) => (t.amount - amount).abs() < 0.01)
          .firstOrNull;
    } finally {
      query.close();
    }
  }
}
