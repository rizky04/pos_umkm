class DatabaseConstants {
  static const String databaseName = 'pos_umkm.db';
  static const int databaseVersion = 1;

  // Nama Tabel
  static const String tableCategories = 'categories';
  static const String tableProducts = 'products';
  static const String tableTransactions = 'transactions';
  static const String tableTransactionItems = 'transaction_items';
  static const String tableDebts = 'debts';
  static const String tableSettings = 'settings';

  // Kolom Default
  static const String colId = 'id';
  static const String colCreatedAt = 'created_at';
  static const String colUpdatedAt = 'updated_at';

  // Kolom Categories
  static const String colCategoryName = 'name';

  // Kolom Products
  static const String colProductName = 'name';
  static const String colProductCategoryId = 'category_id';
  static const String colProductPurchasePrice = 'purchase_price';
  static const String colProductSellingPrice = 'selling_price';
  static const String colProductStock = 'stock';
  static const String colProductBarcode = 'barcode';

  // Kolom Transactions
  static const String colTransactionTotalAmount = 'total_amount';
  static const String colTransactionDiscount = 'discount';
  static const String colTransactionTax = 'tax';
  static const String colTransactionPaymentMethod = 'payment_method';
  static const String colTransactionStatus = 'status'; // e.g., 'completed', 'void'

  // Kolom Transaction Items
  static const String colTransItemTransId = 'transaction_id';
  static const String colTransItemProductId = 'product_id';
  static const String colTransItemQuantity = 'quantity';
  static const String colTransItemPrice = 'price';
  static const String colTransItemSubtotal = 'subtotal';

  // Kolom Debts (Kasbon/Piutang)
  static const String colDebtCustomerName = 'customer_name';
  static const String colDebtAmount = 'amount';
  static const String colDebtRemainingAmount = 'remaining_amount';
  static const String colDebtStatus = 'status'; // e.g., 'pending', 'paid'
  static const String colDebtDueDate = 'due_date';
  static const String colDebtTransId = 'transaction_id';

  // Kolom Settings
  static const String colSettingKey = 'setting_key';
  static const String colSettingValue = 'setting_value';
}
