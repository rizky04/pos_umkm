import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/services/printer_service.dart';
import '../../../../core/di/injection.dart' as di;
import '../../../transaction/data/models/transaction_model.dart';
import '../../../transaction/data/models/transaction_item_model.dart';
import '../blocs/history/transaction_history_bloc.dart';
import '../blocs/history/transaction_history_event.dart';
import '../blocs/history/transaction_history_state.dart';

class TransactionHistoryPage extends StatefulWidget {
  const TransactionHistoryPage({super.key});

  @override
  State<TransactionHistoryPage> createState() => _TransactionHistoryPageState();
}

class _TransactionHistoryPageState extends State<TransactionHistoryPage> {
  DateTime? _selectedDate;

  @override
  void initState() {
    super.initState();
    context.read<TransactionHistoryBloc>().add(const LoadTransactions());
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primary,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() => _selectedDate = picked);
      // ignore: use_build_context_synchronously
      context.read<TransactionHistoryBloc>().add(LoadTransactions(filterDate: _selectedDate));
    }
  }

  Future<void> _showTransactionDetails(TransactionModel transaction) async {
    // Gunakan FutureBuilder murni di dalam modal
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.75,
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(topLeft: Radius.circular(32), topRight: Radius.circular(32)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header Modal
              Padding(
                padding: const EdgeInsets.all(24.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Detail Inv: #${transaction.id.toString().padLeft(4, '0')}',
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),
              const Divider(height: 0),
              
              // Future Builder fetch items
              Expanded(
                child: FutureBuilder<List<TransactionItemModel>>(
                  future: context.read<TransactionHistoryBloc>().repository.getTransactionItems(transaction.id!),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    } else if (snapshot.hasError) {
                      return const Center(child: Text('Gagal mengambil data produk.'));
                    } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                      return const Center(child: Text('Terdapat kesalahan: tidak ada item.'));
                    }

                    final items = snapshot.data!;
                    return ListView(
                      padding: const EdgeInsets.all(24),
                      children: [
                        const Text('Daftar Item Dibeli', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        const SizedBox(height: 12),
                        ...items.map((item) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(item.productName.isEmpty ? 'Hapus Data Tersilang' : item.productName, style: const TextStyle(fontWeight: FontWeight.w600)),
                                      Text('Rp ${item.price.toStringAsFixed(0)} x ${item.quantity}', style: const TextStyle(fontSize: 12, color: AppColors.textHint)),
                                    ],
                                  ),
                                ),
                                Text('Rp ${item.subtotal.toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.bold)),
                              ],
                            ),
                          );
                        }),
                        const Divider(height: 32),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Diskon', style: TextStyle(color: AppColors.textHint)),
                            Text('- Rp ${transaction.discount.toStringAsFixed(0)}', style: const TextStyle(color: Colors.red)),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Total Akhir', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                            Text('Rp ${transaction.totalAmount.toStringAsFixed(0)}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.primary)),
                          ],
                        ),
                        const SizedBox(height: 32),
                        ElevatedButton.icon(
                          onPressed: () async {
                            Navigator.pop(context);
                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Menghubungkan ke Printer Bluetooth...')));
                            
                            // Ambil instance printer dari Dependency Injection
                            final printer = di.locator<PrinterService>();
                            
                            if (printer.connectedDeviceAddress == null) {
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                                  content: Text('Printer belum terhubung! Atur di menu Pengaturan.'),
                                  backgroundColor: Colors.orange,
                                ));
                              }
                            } else {
                              await printer.printReceipt(
                                invoiceId: transaction.id ?? 0,
                                totalAmount: transaction.totalAmount,
                                items: items,
                              );

                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                                  content: Text('Struk berhasil dicetak! (Simulasi Bluetooth)'), 
                                  backgroundColor: Colors.green,
                                ));
                              }
                            }
                          },
                          icon: const Icon(Icons.print),
                          label: const Text('Cetak Ulang Struk'),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header "Transactions"
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Riwayat Transaksi',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                if (_selectedDate != null)
                  TextButton.icon(
                    onPressed: () {
                      setState(() => _selectedDate = null);
                      context.read<TransactionHistoryBloc>().add(const LoadTransactions());
                    },
                    icon: const Icon(Icons.clear, size: 16, color: Colors.red),
                    label: const Text('Hapus Filter', style: TextStyle(fontSize: 12, color: Colors.red)),
                  ),
              ],
            ),
          ),
          
          // Pencarian & Filter Date
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(30),
                      boxShadow: [
                        BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10)
                      ],
                    ),
                    child: const TextField(
                      decoration: InputDecoration(
                        hintText: 'Cari no Invoice...',
                        hintStyle: TextStyle(color: AppColors.textHint, fontSize: 14),
                        prefixIcon: Icon(Icons.search, color: AppColors.textHint),
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(vertical: 16),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                GestureDetector(
                  onTap: _pickDate,
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: _selectedDate == null ? Colors.white : AppColors.primary,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10)
                      ],
                    ),
                    child: Icon(
                      Icons.calendar_month_rounded, 
                      color: _selectedDate == null ? AppColors.textSecondary : Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 16),

          // Daftar Transaksi
          Expanded(
            child: BlocBuilder<TransactionHistoryBloc, TransactionHistoryState>(
              builder: (context, state) {
                if (state is TransactionHistoryLoading) {
                  return const Center(child: CircularProgressIndicator());
                } else if (state is TransactionHistoryError) {
                  return Center(child: Text(state.message, style: const TextStyle(color: Colors.red)));
                } else if (state is TransactionHistoryLoaded) {
                  final transactions = state.transactions;
                  
                  if (transactions.isEmpty) {
                    return const Center(
                      child: Text('Belum ada riwayat transaksi.', style: TextStyle(color: AppColors.textHint)),
                    );
                  }

                  // Untuk MVP, kita pisahkan daftar per tanggal
                  // menggunakan format "Hari ini, 03 May 2021"
                  return ListView.builder(
                    padding: const EdgeInsets.fromLTRB(24, 0, 24, 100), // padding bawah BottomNav
                    itemCount: transactions.length,
                    itemBuilder: (context, index) {
                      final trans = transactions[index];
                      bool showDateHeader = true;
                      
                      // Cek apakah tanggalnya beda dengan tanggal sebelumnya
                      if (index > 0) {
                        final prevTrans = transactions[index - 1];
                        if (DateFormat('yyyy-MM-dd').format(trans.createdAt) == DateFormat('yyyy-MM-dd').format(prevTrans.createdAt)) {
                          showDateHeader = false;
                        }
                      }

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (showDateHeader)
                            Padding(
                              padding: const EdgeInsets.only(top: 16, bottom: 12),
                              child: Text(
                                DateFormat('dd MMM yyyy').format(trans.createdAt),
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ),
                          GestureDetector(
                            onTap: () => _showTransactionDetails(trans),
                            child: _buildTransactionCard(trans),
                          ),
                        ],
                      );
                    },
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTransactionCard(TransactionModel transaction) {
    // Estimasi jumlah item jika kita simpan relasinya
    // Saat ini di MVP item list fetch belum di-load terpisah.
    // Tetapi secara nominal invoice dan waktu sudah akurat.
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Baris Atas
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Inv: #${transaction.id.toString().padLeft(4, '0')}',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  transaction.status,
                  style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 12),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Baris Bawah / Detail
          Row(
            children: [
              const Icon(Icons.access_time, size: 16, color: AppColors.textHint),
              const SizedBox(width: 4),
              Text(
                DateFormat('hh:mm a').format(transaction.createdAt),
                style: const TextStyle(color: AppColors.textHint, fontSize: 13),
              ),
              const Spacer(),
              const Text(
                'Total Cost',
                style: TextStyle(color: AppColors.textHint, fontSize: 13),
              ),
              const SizedBox(width: 8),
              Text(
                'Rp ${transaction.totalAmount.toStringAsFixed(0)}',
                style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.primaryDark, fontSize: 16),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
