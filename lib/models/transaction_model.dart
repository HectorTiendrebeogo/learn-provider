import 'package:learn_provider/helpers/format_money_helper.dart';

class Transaction {
  String id;
  String title;
  double amount;
  DateTime date;

  Transaction.name(this.id, this.title, this.amount, this.date);

  String get getAmount {
    return FormatMoneyHelper.formatPrice(amount);
  }
}