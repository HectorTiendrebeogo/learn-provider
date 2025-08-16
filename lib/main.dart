import 'dart:math';

import 'package:flutter/material.dart';
import 'package:learn_provider/state_provider/transaction_state_provider.dart';
import 'package:provider/provider.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => TransactionStateProvider()),
        ChangeNotifierProvider(create: (_) => TransactionItemStateProvider())
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const MyHomePage(),
    );
  }
}

/// Le but ici c'est de tester la reconstruction de widget par flutter
/// en utilisant les provider pour la gestion de l'état local
/// Pour cela, deux procédures de tests ont été réalisé
/// La première procédure consiste à utiliser '<'TransactionStateProvider'>'
/// qui récupère (simulation) d'un api une liste de transactions et la définis
/// dans l'état local pour les différentes opération (lecture, modification, suppression)
/// en utilisant uniquement ce provider (qui gère la liste des transactions) pour modifier
/// l'état d'une seule transaction, flutter reconstruit toute la liste au lieu de la transaction concernée.
/// Ce qui reduit la performance de l'application.
///
/// Pour palier à celà, la seconde méthode est préférable
/// Celle-ci utilise en plus du premier provider (qui gère toute la liste)
/// un second provider '<'TransactionItemStateProvider'>' pour gérer l'état
/// d'un seul item de la liste, donc d'une seule transaction.
/// Le résultat est sens appelle car seul la transaction modifié est reconstruite
/// comme le témoigne les changements de couleurs au niveau de chaque transactions.
///
/// La remarque à faire pour la première méthode est que la couleur de tous les
/// éléments de la liste change lorsqu'un élément est modifié. Contrairement à la
/// seconde méthode qui change juste la couleur de l'élément modifié.
///
/// NB: les couleurs sont aléatoire et se reconstruise à la modification

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});


  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {

  bool _isRebuildAllItem = true;

  void init () {
    Future.microtask(() async {
      if (mounted) {
        await Provider.of<TransactionStateProvider>(context, listen: false).fetchTransactions();
      }
    });
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(message, style: TextStyle(fontSize: 18))
        )
    );
  }

  @override
  void initState() {
    super.initState();
    init();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text("Learn Provider"),
        actions: [
          Text(_isRebuildAllItem ? "Liste" : "Element", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
          const SizedBox(width: 5),
          Switch(
              value: _isRebuildAllItem,
              onChanged: (value) {
                setState(() {
                  _isRebuildAllItem = value;
                });
              }
          )
        ],
      ), // This trailing comma makes auto-formatting nicer for build methods.
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        child: Consumer<TransactionStateProvider>(
            builder: (context, provider, child) {
              if (provider.status == TransactionStatus.loading) {
                return const Center(child: CircularProgressIndicator());
              } else if (provider.status == TransactionStatus.error) {
                return Center(child: Text("Erreur : ${provider.errorMessage}"));
              } else if (provider.transactions.isEmpty) {
                return const Center(child: Text("Aucune transaction trouvée."));
              } else {
                return ListView.builder(
                  itemCount: provider.transactions.length,
                  itemBuilder: (context, index) {
                    print("itemBuilder called for index $index"); // <- ici
                    final transactionItemStateProvider = provider.transactions[index];

                    // tester la modification niveau liste (celle qui reconstruit toute la liste)
                    if (_isRebuildAllItem) {
                      return ChangeNotifierProvider<TransactionItemStateProvider>.value(
                      value: transactionItemStateProvider,
                      child: Container(
                        color: Colors.accents[Random().nextInt(Colors.accents.length)].withValues(alpha: 0.2),
                        child: ListTile(
                          title: Text(transactionItemStateProvider.transaction.title),
                          subtitle: Text(transactionItemStateProvider.transaction.date.toString()),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(transactionItemStateProvider.transaction.getAmount),
                              IconButton(
                                  onPressed: () {
                                    showEditTransactionModal(context, transactionItemStateProvider);
                                  },
                                  icon: Icon(Icons.edit)
                              ),
                              IconButton(
                                  onPressed: () {
                                    provider.removeTransaction(transactionItemStateProvider.transaction.id);
                                  },
                                  icon: Icon(Icons.delete, color: Colors.red)
                              )
                            ],
                          ),
                        ),
                      ),
                    );
                    }


                    // tester la modification niveau item (celle qui reconstruit uniquement l'item modifié)
                    return ChangeNotifierProvider<TransactionItemStateProvider>.value(
                      value: transactionItemStateProvider,
                      child: Consumer<TransactionItemStateProvider>(
                        builder: (context, item, _) {
                          print("consumer called for index $index"); // <- ici
                          return Container(
                            color: Colors.accents[Random().nextInt(Colors.accents.length)].withValues(alpha: 0.2),
                            child: ListTile(
                              title: Text(item.transaction.title),
                              subtitle: Text(item.transaction.date.toString()),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(item.transaction.getAmount),
                                  IconButton(
                                    onPressed: () {
                                      showEditTransactionModal(context, item);
                                    },
                                    icon: Icon(Icons.edit),
                                  ),
                                  IconButton(
                                      onPressed: () {
                                        provider.removeTransaction(transactionItemStateProvider.transaction.id);
                                      },
                                      icon: Icon(Icons.delete, color: Colors.red)
                                  )
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    );
                  });
                }
            }
        ),
      ),
    );
  }

  void showEditTransactionModal(BuildContext context, TransactionItemStateProvider transactionItem) {
    final titleController = TextEditingController(text: transactionItem.transaction.title);
    final amountController = TextEditingController(text: transactionItem.transaction.amount.toString());

    showModalBottomSheet(
      context: context,
      isScrollControlled: true, // pour que le clavier ne cache pas le formulaire
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      showDragHandle: true,
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(ctx).viewInsets.bottom, // gère le clavier
            left: 15,
            right: 15,
            top: 10,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                "Modifier la transaction",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 15),

              // Champ Titre
              TextFormField(
                controller: titleController,
                decoration: const InputDecoration(
                  labelText: "Titre",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 15),

              // Champ Montant
              TextFormField(
                controller: amountController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: "Montant",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 20),

              // Bouton Sauvegarder
              ElevatedButton(
                onPressed: () {
                  final newTitle = titleController.text.trim();
                  final newAmount = double.tryParse(amountController.text) ?? transactionItem.transaction.amount;

                  // On appelle la méthode du provider pour update
                  if (_isRebuildAllItem) {
                    context.read<TransactionStateProvider>().updateTransaction(
                      transactionItem.transaction.id,
                      newTitle,
                      newAmount,
                    );
                  } else {
                    context.read<TransactionItemStateProvider>().updateTransaction(
                      transactionItem.transaction.id,
                      newTitle,
                      newAmount,
                    );
                  }
                  _showMessage(_isRebuildAllItem ? "Liste reconstruite":"Elément réconstruit");

                  Navigator.pop(ctx); // ferme le modal
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepPurple,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  minimumSize: const Size(double.infinity, 50),
                ),
                child: const Text("Sauvegarder"),
              ),
              const SizedBox(height: 15),
            ],
          ),
        );
      },
    );
  }
}
