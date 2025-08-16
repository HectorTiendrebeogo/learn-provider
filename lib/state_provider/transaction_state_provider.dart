import 'package:flutter/material.dart';

import '../models/transaction_model.dart';

enum TransactionStatus { idle, loading, success, error }

final List<TransactionItemStateProvider> _dbTransactions = [
  Transaction.name("TKI24M", "Carburant", 12500, DateTime.now().subtract(Duration(days: 1))),
  Transaction.name("TKI24N", "Courses", 56000, DateTime.now().subtract(Duration(days: 2))),
  Transaction.name("TKI24O", "Internet", 25000, DateTime.now().subtract(Duration(days: 3))),
  Transaction.name("TKI24P", "Électricité", 48000, DateTime.now().subtract(Duration(days: 4))),
  Transaction.name("TKI24Q", "Eau", 15000, DateTime.now().subtract(Duration(days: 5))),
  Transaction.name("TKI24R", "Cinéma", 8000, DateTime.now().subtract(Duration(days: 6))),
  Transaction.name("TKI24S", "Restaurant", 32000, DateTime.now().subtract(Duration(days: 7))),
  Transaction.name("TKI24T", "Abonnement Spotify", 6000, DateTime.now().subtract(Duration(days: 8))),
  Transaction.name("TKI24U", "Taxi", 9000, DateTime.now().subtract(Duration(days: 9))),
  Transaction.name("TKI24V", "Salle de sport", 20000, DateTime.now().subtract(Duration(days: 10))),
  Transaction.name("TKI24W", "Livres", 12000, DateTime.now().subtract(Duration(days: 11))),
  Transaction.name("TKI24X", "Café", 3000, DateTime.now().subtract(Duration(days: 12))),
  Transaction.name("TKI24Y", "Vêtements", 75000, DateTime.now().subtract(Duration(days: 13))),
  Transaction.name("TKI24Z", "Don", 10000, DateTime.now().subtract(Duration(days: 14))),
  Transaction.name("TKI250", "Stationnement", 2000, DateTime.now().subtract(Duration(days: 15))),
].map((item) {
  TransactionItemStateProvider provider = TransactionItemStateProvider();
  provider.transaction = item;
  return provider;
}).toList();

class TransactionStateProvider with ChangeNotifier{
  List<TransactionItemStateProvider> _transactions = [];
  TransactionStatus _status = TransactionStatus.idle;
  String? _errorMessage;

  List<TransactionItemStateProvider> get transactions => _transactions;
  TransactionStatus get status => _status;
  String? get errorMessage => _errorMessage;

  Future<void> fetchTransactions() async {
    _status = TransactionStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      await Future.delayed(
          const Duration(seconds: 4), () {
            _transactions = _dbTransactions;
            _status = TransactionStatus.success;
          }
      );
    } catch (e) {
      _status = TransactionStatus.error;
      _errorMessage = e.toString();
    }
    notifyListeners();
  }


  /// Lorsque cette méthode est utilisé pour faire la modification
  /// niveau liste, toute la liste est reconstruite
  void updateTransaction(String id, String newTitle, double newAmount) {
    final index = _transactions.indexWhere((t) => t.transaction.id == id);
    if (index != -1) {
      _transactions[index].transaction.title = newTitle;
      _transactions[index].transaction.amount = newAmount;
      _transactions[index];
      notifyListeners(); // rafraîchir la liste entière
    }
  }

  /// La suppression nécessite la reconstruction de toute la liste
  /// Récupère l'id de la transaction concernée
  /// et retourne la liste sans cette transaction
  void removeTransaction(String id) {
    final index = _transactions.indexWhere((t) => t.transaction.id == id);
    if (index != -1) {
      _transactions.removeAt(index);
      notifyListeners();
    }
  }
}

class TransactionItemStateProvider with ChangeNotifier {
  Transaction? _transaction;

  Transaction get transaction => _transaction!;

  set transaction(Transaction value) {
    _transaction = value;
  }

  /// En utilisant cette méthode pour modifier un élément de la liste
  /// seul l'élément concerné dans la liste est reconstruite
  void updateTransaction(String id, String newTitle, double newAmount) {
    _transaction!.title = newTitle;
    _transaction!.amount = newAmount;
    notifyListeners();
  }
}