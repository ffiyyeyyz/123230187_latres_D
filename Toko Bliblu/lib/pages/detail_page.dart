import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/product.dart';
import '../services/product_service.dart';
import '../services/auth_service.dart';
import '../services/cart_service.dart';
import '../theme.dart';

class DetailPage extends StatefulWidget {
  final int productId;
  const DetailPage({super.key, required this.productId});

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  Product? _product;
  bool _isLoading = true;
  String? _error;
  int _qty = 1;
  int _selectedImg = 0;
  String? _username;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    _username = await AuthService.getCurrentUsername();
    try {
      final p = await ProductService.getProductById(widget.productId);
      if (mounted) setState(() { _product = p; _isLoading = false; });
    } catch (e) {
      if (mounted) setState(() { _error = 'Gagal memuat produk'; _isLoading = false; });
    }
  }

  Future<void> _addToCart() async {
    if (_product == null || _username == null) return;
    await CartService.addToCart(
      username: _username!,
      product: _product!,
      quantity: _qty,
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text('${_product!.title} ditambahkan ke cart! ✅', style: GoogleFonts.poppins(color: Colors.white, fontSize: 13)),
      backgroundColor: AppTheme.success,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      margin: const EdgeInsets.all(16),
      duration: const Duration(seconds: 2),
    ));
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return const Scaffold(backgroundColor: AppTheme.background, body: Center(child: CircularProgressIndicator(color: AppTheme.primary)));
    if (_error != null || _product == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          const Icon(Icons.error_outline_rounded, size: 48, color: AppTheme.error),
          const SizedBox(height: 12),
          Text(_error ?? 'Error', style: GoogleFonts.poppins(color: AppTheme.textMedium)),
          const SizedBox(height: 16),
          ElevatedButton(onPressed: _load, child: const Text('Coba Lagi')),
        ])),
      );
    }

    final p = _product!;
    final allImgs = p.images.isNotEmpty ? p.images : [p.thumbnail];

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: Stack(
        children: [
          CustomScrollView(
            slivers: [
              // Hero AppBar
              SliverAppBar(
                expandedHeight: 300,
                pinned: true,
                backgroundColor: AppTheme.surface,
                leading: GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    margin: const EdgeInsets.all(8),
                    decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle, boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 8)]),
                    child: const Icon(Icons.arrow_back_ios_new_rounded, size: 16, color: AppTheme.textDark),
                  ),
                ),
                title: Text('Detail Produk', style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w700)),
                flexibleSpace: FlexibleSpaceBar(
                  background: CachedNetworkImage(
                    imageUrl: allImgs[_selectedImg],
                    fit: BoxFit.cover,
                    placeholder: (ctx, url) => Container(color: AppTheme.surfaceGray),
                    errorWidget: (ctx, url, _) => Container(color: AppTheme.surfaceGray, child: const Icon(Icons.image_outlined, size: 48, color: AppTheme.textLight)),
                  ),
                ),
              ),

              // Image thumbnails
              if (allImgs.length > 1)
                SliverToBoxAdapter(
                  child: Container(
                    color: AppTheme.surface,
                    height: 70,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      itemCount: allImgs.length,
                      itemBuilder: (ctx, i) => GestureDetector(
                        onTap: () => setState(() => _selectedImg = i),
                        child: Container(
                          width: 50, height: 50,
                          margin: const EdgeInsets.only(right: 8),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: _selectedImg == i ? AppTheme.primary : Colors.transparent, width: 2),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: CachedNetworkImage(imageUrl: allImgs[i], fit: BoxFit.cover),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

              // Product info
              SliverToBoxAdapter(
                child: Container(
                  color: AppTheme.surface,
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Category + rating row
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(color: AppTheme.primary.withOpacity(0.08), borderRadius: BorderRadius.circular(50)),
                            child: Text(p.category, style: GoogleFonts.poppins(fontSize: 11, color: AppTheme.primary, fontWeight: FontWeight.w600)),
                          ),
                          const Spacer(),
                          const Icon(Icons.star_rounded, color: AppTheme.accent, size: 16),
                          const SizedBox(width: 3),
                          Text(p.rating.toStringAsFixed(1), style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600, color: AppTheme.textMedium)),
                          Text(' | Stok: ${p.stock}', style: GoogleFonts.poppins(fontSize: 12, color: AppTheme.textLight)),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(p.title, style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.w800, color: AppTheme.textDark, height: 1.2)),
                      const SizedBox(height: 4),
                      Text('Brand: ${p.brand}', style: GoogleFonts.poppins(fontSize: 12, color: AppTheme.textLight)),
                      const SizedBox(height: 12),
                      // Price
                      Row(
                        children: [
                          Text('\$${p.price.toStringAsFixed(2)}', style: GoogleFonts.poppins(fontSize: 24, fontWeight: FontWeight.w900, color: AppTheme.primary)),
                          const SizedBox(width: 10),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(color: const Color(0xFFEADDCC), borderRadius: BorderRadius.circular(50)),
                            child: Text('-${p.discountPercentage.toStringAsFixed(0)}%', style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w700, color: AppTheme.textMedium)),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              const SliverToBoxAdapter(child: SizedBox(height: 8)),

              // Deskripsi
              SliverToBoxAdapter(
                child: Container(
                  color: AppTheme.surface,
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Deskripsi', style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w800, color: AppTheme.textDark)),
                      const SizedBox(height: 8),
                      Text(p.description, style: GoogleFonts.poppins(fontSize: 13, color: AppTheme.textMedium, height: 1.6)),
                    ],
                  ),
                ),
              ),

              // Qty selector
              SliverToBoxAdapter(
                child: Container(
                  color: AppTheme.surface,
                  margin: const EdgeInsets.only(top: 8),
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
                  child: Row(
                    children: [
                      Text('Jumlah:', style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w700, color: AppTheme.textDark)),
                      const Spacer(),
                      // Minus
                      _qtyBtn(Icons.remove_rounded, () { if (_qty > 1) setState(() => _qty--); }),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Text('$_qty', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w800, color: AppTheme.textDark)),
                      ),
                      // Plus
                      _qtyBtn(Icons.add_rounded, () { if (_qty < p.stock) setState(() => _qty++); }),
                    ],
                  ),
                ),
              ),
            ],
          ),

          // Bottom Add to Cart
          Positioned(
            bottom: 0, left: 0, right: 0,
            child: Container(
              padding: EdgeInsets.fromLTRB(20, 14, 20, MediaQuery.of(context).padding.bottom + 14),
              decoration: BoxDecoration(
                color: AppTheme.surface,
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 16, offset: const Offset(0, -4))],
              ),
              child: Row(
                children: [
                  // Total price preview
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('Total', style: GoogleFonts.poppins(fontSize: 11, color: AppTheme.textLight)),
                        Text(
                          '\$${(p.price * _qty).toStringAsFixed(2)}',
                          style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w900, color: AppTheme.textDark),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton.icon(
                      onPressed: _addToCart,
                      icon: const Icon(Icons.add_shopping_cart_rounded, size: 18),
                      label: Text('Add to Cart', style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w700)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _qtyBtn(IconData icon, VoidCallback onTap) => GestureDetector(
    onTap: onTap,
    child: Container(
      width: 36, height: 36,
      decoration: BoxDecoration(color: AppTheme.surfaceGray, borderRadius: BorderRadius.circular(10)),
      child: Icon(icon, size: 18, color: AppTheme.textDark),
    ),
  );
}
