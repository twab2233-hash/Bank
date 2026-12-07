import 'bank_account.dart';

/// Holds the basic information of a client and points to his bank account.
class Client {
  String name;
  String address;
  String phone;
  BankAccount? account; // a client points to his bank account

  Client({required this.name, required this.address, required this.phone});
}
