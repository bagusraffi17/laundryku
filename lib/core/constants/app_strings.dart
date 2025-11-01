/// App string constants
///
/// NOTE: Strings akan ditambahkan progressively seiring tutorial:
/// - P4-5: App identity & basic actions
/// - P5-7: Task feature strings
/// - P6: Form validation messages
/// - P9: Authentication strings
/// - P13: Dashboard strings
/// - P14: Profile & settings strings
class AppStrings {
  AppStrings._(); // Prevent instantiation

  // ==================== App Identity ====================
  static const String appName = 'LaundryKu';
  static const String appTagline = 'Manajemen Laundry Kiloan';

  // ==================== Common Actions ====================
  // Used across the app for buttons, dialogs, etc.
  static const String loading = 'Loading...';
  static const String retry = 'Retry';
  static const String cancel = 'Cancel';
  static const String save = 'Save';
  static const String delete = 'Delete';
  static const String ok = 'OK';

  // ==================== Navigation ====================
  static const String home = 'Beranda';
  static const String orders = 'Pesanan';
  static const String payments = 'Pembayaran';
  static const String analytics = 'Analitik';

  // ==================== Order Management ====================
  static const String newOrder = 'Pesanan Baru';
  static const String orderList = 'Daftar Pesanan';
  static const String orderDetail = 'Detail Pesanan';
  static const String customerRegistration = 'Registrasi Pelanggan';
  static const String addCustomer = 'Tambah Pelanggan';
  static const String editCustomer = 'Edit Pelanggan';

  // Order Status
  static const String statusReceived = 'Diterima';
  static const String statusWashing = 'Dicuci';
  static const String statusIroning = 'Disetrika';
  static const String statusCompleted = 'Selesai';
  static const String statusPickedUp = 'Diambil';

  // Service Types
  static const String serviceKiloan = 'Kiloan';
  static const String serviceSatuan = 'Satuan';
  static const String serviceExpress = 'Express';

  // ==================== Payment & Pickup ====================
  static const String paymentRecord = 'Catat Pembayaran';
  static const String transactionHistory = 'Riwayat Transaksi';
  static const String outstandingPayments = 'Pembayaran Tertunda';
  static const String readyForPickup = 'Siap Diambil';

  // Payment Methods
  static const String paymentCash = 'Tunai';
  static const String paymentTransfer = 'Transfer';
  static const String paymentOther = 'Lainnya';

  // ==================== Analytics ====================
  static const String dailyRevenue = 'Pendapatan Harian';
  static const String serviceBreakdown = 'Rincian Layanan';
  static const String customerFrequency = 'Frekuensi Pelanggan';
  static const String monthlySummary = 'Ringkasan Bulanan';

  // ==================== Form Fields ====================
  static const String customerName = 'Nama';
  static const String customerPhone = 'Nomor Telepon';
  static const String customerAddress = 'Alamat';
  static const String orderWeight = 'Berat (kg)';
  static const String serviceType = 'Jenis Layanan';
  static const String price = 'Harga';
  static const String orderDate = 'Tanggal Pesanan';
  static const String paymentAmount = 'Jumlah Pembayaran';
  static const String paymentMethod = 'Metode Pembayaran';
  static const String paymentDate = 'Tanggal Pembayaran';
  static const String photoDocumentation = 'Dokumentasi Foto';

  // ==================== Actions ====================
  static const String add = 'Tambah';
  static const String edit = 'Edit';
  static const String update = 'Update';
  static const String search = 'Cari';
  static const String filter = 'Filter';
  static const String export = 'Ekspor';
  static const String takePhoto = 'Ambil Foto';
  static const String selectPhoto = 'Pilih Foto';
  static const String markAsReady = 'Tandai Siap Diambil';

  // ==================== Messages ====================
  static const String fieldRequired = 'Field ini wajib diisi';
  static const String invalidPhone = 'Nomor telepon tidak valid';
  static const String invalidWeight = 'Berat harus lebih dari 0';
  static const String invalidPrice = 'Harga harus lebih dari 0';
  static const String orderCreated = 'Pesanan berhasil dibuat';
  static const String orderUpdated = 'Pesanan berhasil diupdate';
  static const String paymentRecorded = 'Pembayaran berhasil dicatat';
  static const String customerAdded = 'Pelanggan berhasil ditambahkan';
  static const String errorGeneric = 'Terjadi kesalahan';
  static const String noData = 'Tidak ada data';
  static const String noOrders = 'Belum ada pesanan';
  static const String noCustomers = 'Belum ada pelanggan';
}
