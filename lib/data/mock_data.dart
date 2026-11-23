import '../models/connection_model.dart';
import '../models/package_model.dart';

class MockData {
  static const List<ConnectionModel> connections = [
    ConnectionModel(
      id: 1,
      accountNumber: '0112345678',
      planName: 'Fiber 100 - Web Booster',
      type: ConnectionType.fiber,
      isActive: true,
      address: 'No. 45, Galle Road, Colombo 03',
    ),
    ConnectionModel(
      id: 2,
      accountNumber: '0119876543',
      planName: 'PeoTV - Titanium Package',
      type: ConnectionType.peotv,
      isActive: true,
      address: 'No. 45, Galle Road, Colombo 03',
    ),
    ConnectionModel(
      id: 3,
      accountNumber: '0712345678',
      planName: 'SLT 4G LTE Home Broadband',
      type: ConnectionType.lte,
      isActive: false,
      address: 'No. 12, Kandy Road, Kiribathgoda',
    ),
  ];

  static const List<PostpaidPackageModel> postpaidPackages = [
    PostpaidPackageModel(
      id: 'p1',
      name: 'Fiber Basic 50',
      dataLabel: '50 GB / Month',
      priceLabel: 'Rs. 1,490',
      speed: '50 Mbps',
    ),
    PostpaidPackageModel(
      id: 'p2',
      name: 'Fiber Max 100',
      dataLabel: '120 GB / Month',
      priceLabel: 'Rs. 2,690',
      speed: '100 Mbps',
    ),
    PostpaidPackageModel(
      id: 'p3',
      name: 'Fiber Pro 200',
      dataLabel: '250 GB / Month',
      priceLabel: 'Rs. 4,490',
      speed: '200 Mbps',
    ),
    PostpaidPackageModel(
      id: 'p4',
      name: 'Fiber Ultra 300',
      dataLabel: 'Unlimited / Month',
      priceLabel: 'Rs. 6,990',
      speed: '300 Mbps',
    ),
  ];
}
