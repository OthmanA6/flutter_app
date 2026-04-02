class ProductModel {
  final int id;
  final String title;
  final String category;
  final double price;
  final String thumbnail;

  ProductModel({
    required this.id,
    required this.title,
    required this.category,
    required this.price,
    required this.thumbnail,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['id'],
      title: json['title'],
      category: json['category'],
      price: (json['price']).toDouble(),
      thumbnail: json['thumbnail'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'category': category,
      'price': price,
      'thumbnail': thumbnail,
    };
  }
}