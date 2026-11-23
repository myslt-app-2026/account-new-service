class PostpaidPackageModel {
  final String id;
  final String name;
  final String dataLabel;
  final String priceLabel;
  final String? speed;

  const PostpaidPackageModel({
    required this.id,
    required this.name,
    required this.dataLabel,
    required this.priceLabel,
    this.speed,
  });
}
