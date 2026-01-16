class StickerData {
  final String productName;
  final double weight;
  final String barcode;

  StickerData({
    required this.productName,
    required this.weight,
    required this.barcode,
  });

  StickerData copyWith({
    String? productName,
    double? weight,
    String? barcode,
  }) {
    return StickerData(
      productName: productName ?? this.productName,
      weight: weight ?? this.weight,
      barcode: barcode ?? this.barcode,
    );
  }
}
