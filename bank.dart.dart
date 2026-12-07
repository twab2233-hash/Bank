import 'bank_account.dart';
import 'client.dart';
import 'savings_bank_account.dart';

/// Holds all accounts; used by the bank employee.
class Bank {
  final List<BankAccount> _accounts = [];

  List<BankAccount> get accounts => List.unmodifiable(_accounts);

  /// Creates an account for a new client. Throws [ArgumentError] on bad data.
  BankAccount createAccount({
    required String name,
    required String address,
    required String phone,
    required bool savings,
    required double initialBalance,
    double minimumBalance = SavingsBankAccount.defaultMinimumBalance,
  }) {
    final account = savings
        ? SavingsBankAccount(initialBalance, minimumBalance: minimumBalance)
        : BankAccount.withBalance(initialBalance);

    final client = Client(name: name, address: address, phone: phone)
      ..account = account; // client -> account
    account.owner = client; // account -> client

    _accounts.add(account);
    return account;
  }
}
