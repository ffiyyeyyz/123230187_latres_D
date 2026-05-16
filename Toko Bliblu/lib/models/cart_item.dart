import 'package:hive/hive.dart';

part 'cart_item.g.dart';

@HiveType(typeId: 1)
class CartItem extends HiveObject {
  @HiveField(0)
  final String username;

  @HiveField(1)
  final int productId;

  @HiveField(2)
  final String productTitle;

  @HiveField(3)
  final double productPrice;

  @HiveField(4)
  final String productThumbnail;

  @HiveField(5)
  int quantity;

  @HiveField(6)
  final int maxStock;

  CartItem({
    required this.username,
    required this.productId,
    required this.productTitle,
    required this.productPrice,
    required this.productThumbnail,
    required this.quantity,
    required this.maxStock,
  });
}
