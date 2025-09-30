// lib/features/transactions/transactions_screen.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../core/database/database_helper.dart';
import '../../core/models/transaction_model.dart' as model;
import '../../core/models/user_model.dart';
import '../../core/providers/user_provider.dart';
import 'transaction_details_screen.dart';

class TransactionsScreen extends StatefulWidget {
  // هذا هو السطر الذي يجب تغييره
  const TransactionsScreen({super.key});

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  late Future<List<model.Transaction>> _transactionsFuture;
  late User currentUser;

  @override
  void initState() {
    super.initState();
    currentUser =
        Provider.of<UserProvider>(context, listen: false).currentUser!;
    _loadTransactions();
  }

  void _loadTransactions() {
    setState(() {
      _transactionsFuture = _fetchTransactionsFromDb();
    });
  }

  Future<List<model.Transaction>> _fetchTransactionsFromDb() async {
    final dbHelper = DatabaseHelper.instance;
    final maps = await dbHelper.getTransactionsForUser(currentUser.id!);
    return List.generate(
        maps.length, (i) => model.Transaction.fromMap(maps[i]));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('سجل العمليات',
            style: GoogleFonts.cairo(fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: RefreshIndicator(
        onRefresh: () async => _loadTransactions(),
        child: FutureBuilder<List<model.Transaction>>(
          future: _transactionsFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return Center(child: Text('حدث خطأ: ${snapshot.error}'));
            }
            if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.receipt_long, size: 80, color: Colors.grey[400]),
                    const SizedBox(height: 16),
                    Text('لا يوجد عمليات لعرضها',
                        style: GoogleFonts.cairo(
                            fontSize: 18, color: Colors.grey[600])),
                  ],
                ),
              );
            }

            final transactions = snapshot.data!;
            return ListView.builder(
              padding: const EdgeInsets.all(8),
              itemCount: transactions.length,
              itemBuilder: (context, index) {
                final transaction = transactions[index];
                final isIncome = transaction.type == 'إيداع' ||
                    transaction.type == 'تحويل وارد';
                final icon =
                    isIncome ? Icons.arrow_downward : Icons.arrow_upward;
                final color = isIncome ? Colors.green : Colors.red;

                return Card(
                  margin:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                  child: ListTile(
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => TransactionDetailsScreen(
                            transaction: transaction,
                            currentUser: currentUser,
                          ),
                        ),
                      );
                    },
                    leading: CircleAvatar(
                      backgroundColor: color.withOpacity(0.1),
                      child: Icon(icon, color: color),
                    ),
                    title: Text(transaction.description,
                        style: GoogleFonts.cairo(fontWeight: FontWeight.w600)),
                    subtitle: Text(
                        '${transaction.date.day}/${transaction.date.month}/${transaction.date.year}',
                        style: GoogleFonts.cairo()),
                    trailing: Text(
                      '${isIncome ? '+' : '-'}${transaction.amount.toStringAsFixed(2)}',
                      style: GoogleFonts.cairo(
                          color: color,
                          fontWeight: FontWeight.bold,
                          fontSize: 16),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
