// ============================================================================
//  Banking System - OOP Project (pure Dart, single file, console application)
//  Classes: Client, BankAccount, SavingsBankAccount, Bank (+ console menu)
//  Run with:  dart run banking_system.dart
// ============================================================================

import 'dart:io';

// ============================================================================
//  Client : basic client information + reference to his bank account
// ============================================================================
class Client {
  String name;
  String address;
  String phone;
  BankAccount? account; // a client points to his bank account

  Client({required this.name, required this.address, required this.phone});
}

// ============================================================================
//  BankAccount : the basic account
// ============================================================================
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

  /// Prints the account details.
  void display() {
    print('-----------------------------------');
    print('Account ID : $id');
    print('Type       : $type');
    print('Balance    : ${balance.toStringAsFixed(2)} L.E.');
    final c = owner;
    if (c != null) {
      print('Owner      : ${c.name}');
      print('Address    : ${c.address}');
      print('Phone      : ${c.phone}');
    }
  }
}

// ============================================================================
//  SavingsBankAccount : minimum balance + deposits of at least 100
// ============================================================================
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

  @override
  void display() {
    super.display();
    print('Min Balance: ${_minimumBalance.toStringAsFixed(2)} L.E.');
  }
}

// ============================================================================
//  Bank : holds all accounts (used by the bank employee)
// ============================================================================
class Bank {
  final List<BankAccount> _accounts = [];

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

  BankAccount? findAccount(int id) {
    for (final acc in _accounts) {
      if (acc.id == id) return acc;
    }
    return null;
  }

  void listAccounts() {
    if (_accounts.isEmpty) {
      print('No accounts available.');
      return;
    }
    for (final acc in _accounts) {
      acc.display();
    }
    print('-----------------------------------');
  }
}

// ============================================================================
//  Console helpers
// ============================================================================
String readLine(String prompt) {
  while (true) {
    stdout.write(prompt);
    final line = stdin.readLineSync();
    if (line == null) exit(0); // input closed (Ctrl+D)
    if (line.trim().isNotEmpty) return line.trim();
  }
}

double readNumber(String prompt) {
  while (true) {
    final value = double.tryParse(readLine(prompt));
    if (value != null) return value;
    print('Invalid input, please enter a number.');
  }
}

int readInt(String prompt) {
  while (true) {
    final value = int.tryParse(readLine(prompt));
    if (value != null) return value;
    print('Invalid input, please enter a whole number.');
  }
}

void printMenu() {
  print('\n========== Banking System ==========');
  print('1. Create a new account');
  print('2. List all accounts');
  print('3. Display account details');
  print('4. Withdraw money');
  print('5. Deposit money');
  print('0. Exit');
  print('====================================');
}

// ============================================================================
//  Menu actions
// ============================================================================
void createAccountAction(Bank bank) {
  final name = readLine('Client name    : ');
  final address = readLine('Client address : ');
  final phone = readLine('Client phone   : ');

  var type = 0;
  while (type != 1 && type != 2) {
    type = readInt('Account type (1 = Basic, 2 = Savings): ');
  }
  final savings = type == 2;

  final balance = readNumber('Initial balance : ');
  final minBalance = savings
      ? readNumber('Minimum balance (default 1000): ')
      : SavingsBankAccount.defaultMinimumBalance;

  try {
    final acc = bank.createAccount(
      name: name,
      address: address,
      phone: phone,
      savings: savings,
      initialBalance: balance,
      minimumBalance: minBalance,
    );
    print('Account created successfully. ID = ${acc.id}');
  } on ArgumentError catch (e) {
    print('Error: ${e.message}');
  }
}

BankAccount? askForAccount(Bank bank) {
  final acc = bank.findAccount(readInt('Account ID: '));
  if (acc == null) print('Account not found.');
  return acc;
}

void displayAccountAction(Bank bank) {
  final acc = askForAccount(bank);
  if (acc == null) return;
  acc.display();
  print('-----------------------------------');
}

void withdrawAction(Bank bank) {
  final acc = askForAccount(bank);
  if (acc == null) return;
  final amount = readNumber('Amount to withdraw: ');
  if (acc.withdraw(amount)) {
    print('Withdrawal successful. New balance: '
        '${acc.balance.toStringAsFixed(2)} L.E.');
  } else {
    print('Withdrawal failed (insufficient balance '
        'or below the minimum balance).');
  }
}

void depositAction(Bank bank) {
  final acc = askForAccount(bank);
  if (acc == null) return;
  final amount = readNumber('Amount to deposit: ');
  if (acc.deposit(amount)) {
    print('Deposit successful. New balance: '
        '${acc.balance.toStringAsFixed(2)} L.E.');
  } else {
    print('Deposit failed (invalid amount; '
        'savings accounts require at least 100).');
  }
}

// ============================================================================
//  main
// ============================================================================
void main() {
  final bank = Bank();
  var choice = -1;

  do {
    printMenu();
    choice = readInt('Your choice: ');

    switch (choice) {
      case 1:
        createAccountAction(bank);
      case 2:
        bank.listAccounts();
      case 3:
        displayAccountAction(bank);
      case 4:
        withdrawAction(bank);
      case 5:
        depositAction(bank);
      case 0:
        print('Goodbye!');
      default:
        print('Invalid choice.');
    }
  } while (choice != 0);
}
