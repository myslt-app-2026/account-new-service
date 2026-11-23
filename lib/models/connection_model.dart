enum ConnectionType { fiber, adsl, lte, peotv }

class ConnectionModel {
  final int id;
  final String accountNumber;
  final String planName;
  final ConnectionType type;
  final bool isActive;
  final String? address;

  const ConnectionModel({
    required this.id,
    required this.accountNumber,
    required this.planName,
    required this.type,
    this.isActive = true,
    this.address,
  });
}
