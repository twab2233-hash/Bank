import 'client.dart';

/// The basic bank account.
class BankAccount {
  static int _nextId = 1; // auto-incrementing account IDs

  int _id;
  double _balance;
  Client? owner; // an account points to its owner

  /// Constructor 1: sets the balance to a given value.
  BankAccount.withBalance(double initialBalance)
      : _id = _nextId++,
        _balance = 0 {
    balance = initialBalance;
  }

  /// Constructor 2: no arguments, balance = 0.
  BankAccount() : this.withBalance(0);

  // ---- Getters & setters ----
  int get id => _id;
  set id(int value) => _id = value;

  double get balance => _balance;
  set balance(double value) {
    if (value < 0) throw ArgumentError('Balance cannot be negative.');
    _balance = value;
  }

  String get type => 'Basic Account';

  // ---- Operations ----

  /// Withdraws [amount] if the balance is sufficient. Returns true on success.
  bool withdraw(double amount) {
    if (amount <= 0 || amount > _balance) return false;
    _balance -= amount;
    return true;
  }

  /// Deposits [amount] into the account. Returns true on success.
  bool deposit(double amount) {
    if (amount <= 0) return false;
    _balance += amount;
    return true;
  }
}
