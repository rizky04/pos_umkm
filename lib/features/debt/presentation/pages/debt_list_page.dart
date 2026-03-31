import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../../core/constants/app_colors.dart';
import '../../data/models/debt_model.dart';
import '../blocs/debt_bloc.dart';
import '../blocs/debt_event.dart';
import '../blocs/debt_state.dart';

class DebtListPage extends StatefulWidget {
  const DebtListPage({super.key});

  @override
  State<DebtListPage> createState() => _DebtListPageState();
}

class _DebtListPageState extends State<DebtListPage> {
  @override
  void initState() {
    super.initState();
    context.read<DebtBloc>().add(LoadDebts());
  }

  void _showAddDebtDialog() {
    final nameController = TextEditingController();
    final amountController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text('Catat Kasbon Baru', style: TextStyle(fontWeight: FontWeight.bold)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: InputDecoration(
                  labelText: 'Nama Pelanggan',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: amountController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Nominal Ngutang (Rp)',
                  prefixText: 'Rp ',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal', style: TextStyle(color: Colors.red))),
            ElevatedButton(
              onPressed: () {
                final amt = double.tryParse(amountController.text) ?? 0;
                if (nameController.text.isNotEmpty && amt > 0) {
                  final newDebt = DebtModel(
                    customerName: nameController.text,
                    amount: amt,
                    remainingAmount: amt,
                    status: 'pending',
                    createdAt: DateTime.now(),
                    updatedAt: DateTime.now(),
                    dueDate: DateTime.now().add(const Duration(days: 30)), // Dummy due date 1 bulan
                  );
                  context.read<DebtBloc>().add(AddDebt(newDebt));
                  Navigator.pop(ctx);
                }
              },
              style: ElevatedButton.styleFrom(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text('Simpan Kasbon'),
            ),
          ],
        );
      },
    );
  }

  void _showPayInstallmentModal(DebtModel debt) {
    if (debt.status == 'paid') return; // Sudah lunas
    final payController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.only(topLeft: Radius.circular(32), topRight: Radius.circular(32)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Uang Masuk / Bayar Cicilan', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text('Pelanggan: ${debt.customerName}', style: const TextStyle(color: AppColors.textSecondary)),
                Text('Sisa Hutang: Rp ${debt.remainingAmount.toStringAsFixed(0)}', style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                const SizedBox(height: 24),
                TextField(
                  controller: payController,
                  keyboardType: TextInputType.number,
                  autofocus: true,
                  decoration: InputDecoration(
                    labelText: 'Nominal Pembayaran',
                    prefixText: 'Rp ',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () {
                    final payAmt = double.tryParse(payController.text) ?? 0;
                    if (payAmt > 0) {
                      context.read<DebtBloc>().add(PayDebtInstallment(debt.id!, payAmt));
                      Navigator.pop(ctx);
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Pembayaran berhasil dicatat!'), backgroundColor: Colors.green));
                    }
                  },
                  style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
                  child: const Text('Konfirmasi Pembayaran', style: TextStyle(fontSize: 16)),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Buku Kasbon', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                  GestureDetector(
                    onTap: _showAddDebtDialog,
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(16)),
                      child: const Icon(Icons.add_card_rounded, color: Colors.white, size: 24),
                    ),
                  )
                ],
              ),
            ),
            Expanded(
              child: BlocBuilder<DebtBloc, DebtState>(
                builder: (context, state) {
                  if (state is DebtLoading) {
                    return const Center(child: CircularProgressIndicator());
                  } else if (state is DebtLoaded) {
                    if (state.debts.isEmpty) {
                      return const Center(child: Text('Belum ada catatan kasbon pelanggan.', style: TextStyle(color: AppColors.textHint)));
                    }

                    return ListView.builder(
                      padding: const EdgeInsets.fromLTRB(24, 8, 24, 100),
                      itemCount: state.debts.length,
                      itemBuilder: (context, index) {
                        final debt = state.debts[index];
                        final isPaid = debt.status == 'paid';

                        return GestureDetector(
                          onTap: () => _showPayInstallmentModal(debt),
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 16),
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 15, offset: const Offset(0, 5))],
                            ),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  backgroundColor: isPaid ? Colors.green.withOpacity(0.1) : Colors.red.withOpacity(0.1),
                                  child: Icon(isPaid ? Icons.check_circle : Icons.warning_rounded, color: isPaid ? Colors.green : Colors.red),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(debt.customerName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                      Text('Jatuh tempo: ${DateFormat('dd MMM yyyy').format(debt.dueDate)}', style: const TextStyle(fontSize: 12, color: AppColors.textHint)),
                                    ],
                                  ),
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text('Rp ${debt.remainingAmount.toStringAsFixed(0)}', style: TextStyle(fontWeight: FontWeight.w800, color: isPaid ? Colors.green : Colors.red)),
                                    Text('dari Rp ${debt.amount.toStringAsFixed(0)}', style: const TextStyle(fontSize: 12, color: AppColors.textHint)),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    );
                  } else if (state is DebtError) {
                    return Center(child: Text(state.message, style: const TextStyle(color: Colors.red)));
                  }
                  return const SizedBox();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
