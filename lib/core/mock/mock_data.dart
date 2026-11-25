import '../../features/auth/domain/entities/user_entity.dart';
import '../../features/home/data/models/account_summary_model.dart';
import '../../features/bill/data/models/bill_model.dart';
import '../../features/packages/data/models/package_model.dart';
import '../../features/connections/data/models/connection_model.dart';
abstract final class MockData {
static const UserEntity currentUser = UserEntity(
    id: 'usr_001',
    name: 'Kasun Perera',
    nic: '199012345678',
    mobile: '0771234567',
    email: 'kasun.perera@gmail.com',
    accountNumber: 'ACC-0094-7821',
  );

  
static AccountSummaryModel get accountSummary => AccountSummaryModel(
        accountNumber: 'ACC-0094-7821',
        planName: 'SLT Fiber Max 100',
        totalDataMB: 102400, // 100 GB
        usedDataMB: 63488,   // 62 GB
        bonusDataMB: 5120,   // 5 GB
        nightDataMB: 20480,  // 20 GB
        nightDataUsedMB: 8192,
        freeMinutes: 120,
        usedMinutes: 45,
        expiryDate: DateTime.now().add(const Duration(days: 18)),
        accountType: 'Postpaid Fiber',
        isActive: true,
      );
static BillModel get currentBill => BillModel(
        billId: 'BILL-2026-07',
        amount: 4850.00,
        dueDate: DateTime.now().add(const Duration(days: 8)),
        issueDate: DateTime.now().subtract(const Duration(days: 7)),
        period: 'July 2026',
        status: BillStatus.unpaid,
        accountNumber: 'ACC-0094-7821',
      );
static List<PackageModel> get postpaidPackages => [
        PackageModel(
          id: 'pkg_po_1',
          name: 'Fiber 25',
          description: '25 Mbps unlimited fiber with 100GB FUP',
          price: 2999.00,
          dataMB: 102400,
          type: PackageType.postpaidFiber,
          isActive: false,
          speed: '25 Mbps',
        ),
        PackageModel(
          id: 'pkg_po_2',
          name: 'Fiber Max 100',
          description: '100 Mbps fiber with 200GB FUP + 5GB bonus',
          price: 4850.00,
          dataMB: 204800,
          bonusDataMB: 5120,
          type: PackageType.postpaidFiber,
          isActive: true,
          tag: 'Your Plan',
          tagColor: 0xFF003087,
          speed: '100 Mbps',
        ),
        PackageModel(
          id: 'pkg_po_3',
          name: 'Fiber Pro 200',
          description: '200 Mbps fiber with unlimited data',
          price: 7999.00,
          dataMB: -1, // unlimited
          type: PackageType.postpaidFiber,
          isActive: false,
          tag: 'Unlimited',
          tagColor: 0xFF7C3AED,
          speed: '200 Mbps',
        ),
      ];
static final List<ConnectionModel> _connectionsList = [
    ConnectionModel(
      id: 'conn_001',
      accountNumber: 'ACC-0094-7821',
      name: 'Home Fiber',
      type: ConnectionType.fiber,
      isActive: true,
      planName: 'Fiber Max 100',
    ),
    ConnectionModel(
      id: 'conn_002',
      accountNumber: 'MOB-077-1234567',
      name: 'Personal Mobile',
      type: ConnectionType.mobile,
      isActive: false,
      planName: 'Mobitel Postpaid 10GB',
    ),
    ConnectionModel(
      id: 'conn_003',
      accountNumber: 'ACC-0094-3312',
      name: 'Office Fiber',
      type: ConnectionType.fiber,
      isActive: false,
      planName: 'Fiber Pro 200',
    ),
  ];

  static List<ConnectionModel> get connections => _connectionsList;
}
