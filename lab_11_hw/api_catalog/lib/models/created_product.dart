// The simulated POST response does not contain full catalog product details.
class CreatedProduct {
  const CreatedProduct({
    required this.id,
    required this.title,
    required this.price,
    required this.description,
  });

  final int id;
  final String title;
  final double price;
  final String description;

  factory CreatedProduct.fromJson(Map<String, dynamic> json) => CreatedProduct(
    id: json['id'] as int,
    title: json['title'] as String,
    price: (json['price'] as num).toDouble(),
    description: json['description'] as String,
  );
}
