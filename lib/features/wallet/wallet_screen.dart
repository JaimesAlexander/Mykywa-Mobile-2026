import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mykywa_mobile/models/transaction_model.dart';
import 'package:mykywa_mobile/repositories/transaction_repository.dart';
import 'package:mykywa_mobile/repositories/user_repository.dart';
import 'package:mykywa_mobile/services/auth_service.dart';
import 'package:intl/intl.dart';

class WalletScreen extends StatelessWidget {
  const WalletScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = AuthService().currentUser;
    if (user == null) {
      return const Scaffold(body: Center(child: Text('Please log in')));
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('My Wallet', style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
      ),
      body: Column(
        children: [
          // Balance Card
          Container(
            width: double.infinity,
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF4CAF50), Color(0xFF81C784)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.green.withValues(alpha: 0.3),
                  blurRadius: 15,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: FutureBuilder<double>(
              future: UserRepository().getWalletBalance(user.uid),
              builder: (context, snapshot) {
                final balance = snapshot.data ?? 0.0;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Available Balance', style: GoogleFonts.inter(color: Colors.white70)),
                    const SizedBox(height: 8),
                    Text(
                      '\$${NumberFormat('#,###').format(balance)} COP',
                      style: GoogleFonts.poppins(
                        fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        _WalletButton(icon: Icons.add, label: 'Add Funds', onTap: () {}),
                        const SizedBox(width: 16),
                        _WalletButton(icon: Icons.send, label: 'Transfer', onTap: () {}),
                      ],
                    ),
                  ],
                );
              },
            ),
          ),

          // Transactions
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Recent Transactions', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
                TextButton(onPressed: () {}, child: const Text('See All')),
              ],
            ),
          ),

          Expanded(
            child: StreamBuilder<List<TransactionModel>>(
              stream: TransactionRepository().getUserTransactions(user.uid),
              builder: (context, snapshot) {
                final transactions = snapshot.data ?? [];
                if (transactions.isEmpty) {
                  return const Center(child: Text('No transactions yet'));
                }
                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: transactions.length,
                  itemBuilder: (context, index) {
                    return _TransactionTile(transaction: transactions[index]);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _WalletButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _WalletButton({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            Icon(icon, color: Colors.white, size: 18),
            const SizedBox(width: 8),
            Text(label, style: GoogleFonts.inter(color: Colors.white)),
          ],
        ),
      ),
    );
  }
}

class _TransactionTile extends StatelessWidget {
  final TransactionModel transaction;

  const _TransactionTile({required this.transaction});

  @override
  Widget build(BuildContext context) {
    final isCredit = transaction.type == TransactionType.credit;
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: isCredit ? Colors.green.withValues(alpha: 0.1) : Colors.red.withValues(alpha: 0.1),
        child: Icon(
          isCredit ? Icons.arrow_downward : Icons.arrow_upward,
          color: isCredit ? Colors.green : Colors.red,
        ),
      ),
      title: Text(transaction.description, style: GoogleFonts.inter()),
      subtitle: Text(DateFormat('MMM d, h:mm a').format(transaction.createdAt)),
      trailing: Text(
        '${isCredit ? '+' : '-'}\$${transaction.amount.toStringAsFixed(0)}',
        style: GoogleFonts.poppins(
          fontWeight: FontWeight.w600,
          color: isCredit ? Colors.green : Colors.red,
        ),
      ),
    );
  }
}
