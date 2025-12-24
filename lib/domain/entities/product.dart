class Product {
  const Product({
    required this.id,
    required this.title,
    required this.description,
    required this.imageUrl,
    required this.category,
    required this.price,
  });

  final int id;
  final String title;
  final String description;
  final String imageUrl;
  final String category;
  final double price;
}
