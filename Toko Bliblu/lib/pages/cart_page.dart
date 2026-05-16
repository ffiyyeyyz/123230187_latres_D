import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/cart_item.dart';
import '../services/cart_service.dart';
import '../theme.dart';

class CartPage extends StatefulWidget {
  final String username;
  const CartPage({super.key, required this.username});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  List<CartItem> _items = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() => setState(() => _items = CartService.getCartByUser(widget.username));

  Future<void> _remove(int productId) async {
    await CartService.removeFromCart(widget.username, productId);
    _load();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text('Item dihapus dari cart', style: GoogleFonts.poppins(color: Colors.white, fontSize: 13)),
      backgroundColor: AppTheme.textMedium,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      margin: const EdgeInsets.all(16),
      duration: const Duration(seconds: 2),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final total = CartService.getTotalByUser(widget.username);

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: Text('Keranjang Belanja', style: GoogleFonts.poppins(fontSize: 17, fontWeight: FontWeight.w800)),
        backgroundColor: AppTheme.surface,
        leading: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Container(
            margin: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: AppTheme.surfaceGray, borderRadius: BorderRadius.circular(10)),
            child: const Icon(Icons.arrow_back_ios_new_rounded, size: 16),
          ),
        ),
      ),
      body: _items.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 90, height: 90,
                    decoration: BoxDecoration(color: AppTheme.surfaceGray, shape: BoxShape.circle),
                    child: const Icon(Icons.shopping_cart_outlined, size: 44, color: AppTheme.textLight),
                  ),
                  const SizedBox(height: 20),
                  Text('Cart masih kosong', style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w700, color: AppTheme.textDark)),
                  const SizedBox(height: 8),
                  Text('Tambahkan produk dari halaman utama', style: GoogleFonts.poppins(fontSize: 13, color: AppTheme.textLight)),
                ],
              ),
            )
          : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                    itemCount: _items.length,
                    itemBuilder: (ctx, i) {
                      final item = _items[i];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppTheme.surface,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
                        ),
                        child: Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: CachedNetworkImage(
                                imageUrl: item.productThumbnail,
                                width: 64, height: 64,
                                fit: BoxFit.cover,
                                placeholder: (ctx, url) => Container(width: 64, height: 64, color: AppTheme.surfaceGray),
                                errorWidget: (ctx, url, _) => Container(width: 64, height: 64, color: AppTheme.surfaceGray, child: const Icon(Icons.image_outlined, color: AppTheme.textLight)),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(item.productTitle, style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w700, color: AppTheme.textDark), maxLines: 2, overflow: TextOverflow.ellipsis),
                                  const SizedBox(height: 4),
                                  Row(
                                    children: [
                                      Text('\$${item.productPrice.toStringAsFixed(2)}', style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w700, color: AppTheme.primary)),
                                      Text(' × ${item.quantity}', style: GoogleFonts.poppins(fontSize: 12, color: AppTheme.textLight)),
                                    ],
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Subtotal: \$${(item.productPrice * item.quantity).toStringAsFixed(2)}',
                                    style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600, color: AppTheme.textMedium),
                                  ),
                                ],
                              ),
                            ),
                            // Delete button
                            GestureDetector(
                              onTap: () => _remove(item.productId),
                              child: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: AppTheme.error.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Icon(Icons.delete_outline_rounded, color: AppTheme.error, size: 20),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),

                // Total bar
                Container(
                  padding: EdgeInsets.fromLTRB(20, 16, 20, MediaQuery.of(context).padding.bottom + 16),
                  decoration: BoxDecoration(
                    color: AppTheme.surface,
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.07), blurRadius: 16, offset: const Offset(0, -4))],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('Total Belanja', style: GoogleFonts.poppins(fontSize: 12, color: AppTheme.textLight)),
                          Text('\$${total.toStringAsFixed(2)}', style: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.w900, color: AppTheme.primary)),
                        ],
                      ),
                      Text('${_items.length} item', style: GoogleFonts.poppins(fontSize: 13, color: AppTheme.textMedium, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}
