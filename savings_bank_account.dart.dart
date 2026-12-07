import 'bank_account.dart';

/// A savings account: keeps a minimum balance and accepts deposits >= 100.
class SavingsBankAccount extends BankAccount {
  static const double defaultMinimumBalance = 1000; // L.E.
  static const double minimumDeposit = 100; // L.E.

  double _minimumBalance;

  /// Initial balance must be >= minimum balance.
  SavingsBankAccount(double initialBalance,
      {double minimumBalance = defaultMinimumBalance})
      : _minimumBalance = minimumBalance,
        super() {
    if (minimumBalance < 0) {
      throw ArgumentError('Minimum balance cannot be negative.');
    }
    if (initialBalance < minimumBalance) {
      throw ArgumentError(
          'Initial balance must be at least the minimum balance.');
    }
    balance = initialBalance;
  }

  // ---- Getter & setter ----
  double get minimumBalance => _minimumBalance;
  set minimumBalance(double value) {
    if (value < 0 || value > balance) {
      throw ArgumentError('Invalid minimum balance.');
    }
    _minimumBalance = value;
  }

  @override
  String get type => 'Savings Account';

  /// Withdraws money, but never below the minimum balance.
  @override
  bool withdraw(double amount) {
    if (amount <= 0 || balance - amount < _minimumBalance) return false;
    return super.withdraw(amount);
  }

  /// Deposits money only if the amount is 100 or more.
  @override
  bool deposit(double amount) {
    if (amount < minimumDeposit) return false;
    return super.deposit(amount);
  }
}
