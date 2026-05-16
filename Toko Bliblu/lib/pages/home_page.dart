import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/product.dart';
import '../services/product_service.dart';
import '../services/auth_service.dart';
import '../theme.dart';
import 'detail_page.dart';
import 'cart_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<Product> _products = [];
  bool _isLoading = true;
  String? _username;
  final _searchCtrl = TextEditingController();
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    _loadUser();
    _loadProducts();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadUser() async {
    final u = await AuthService.getCurrentUsername();
    if (mounted) setState(() => _username = u);
  }

  Future<void> _loadProducts() async {
    setState(() => _isLoading = true);
    try {
      final products = await ProductService.getProducts(limit: 50);
      if (mounted) setState(() { _products = products; _isLoading = false; });
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _search(String q) async {
    if (q.trim().isEmpty) { _isSearching = false; _loadProducts(); return; }
    setState(() { _isLoading = true; _isSearching = true; });
    try {
      final products = await ProductService.searchProducts(q.trim());
      if (mounted) setState(() { _products = products; _isLoading = false; });
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: CustomScrollView(
        slivers: [
          // AppBar
          SliverToBoxAdapter(
            child: Container(
              color: AppTheme.surface,
              padding: EdgeInsets.only(
                top: MediaQuery.of(context).padding.top + 12,
                left: 20, right: 20, bottom: 16,
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Halo,', style: GoogleFonts.poppins(fontSize: 12, color: AppTheme.textLight)),
                            Text(
                              _username ?? 'User',
                              style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w800, color: AppTheme.textDark),
                            ),
                          ],
                        ),
                      ),
                      // Cart button
                      GestureDetector(
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => CartPage(username: _username ?? ''))),
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppTheme.primary,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.shopping_cart_outlined, color: Colors.white, size: 22),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  // Search
                  TextField(
                    controller: _searchCtrl,
                    style: GoogleFonts.poppins(fontSize: 13),
                    onSubmitted: _search,
                    onChanged: (v) => setState(() {}),
                    decoration: InputDecoration(
                      hintText: 'Cari produk...',
                      prefixIcon: const Icon(Icons.search_rounded, color: AppTheme.textLight),
                      suffixIcon: _searchCtrl.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.close_rounded, color: AppTheme.textLight, size: 20),
                              onPressed: () { _searchCtrl.clear(); _isSearching = false; _loadProducts(); setState(() {}); },
                            )
                          : null,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Section label
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _isSearching ? 'Hasil "${_searchCtrl.text}" (${_products.length})' : 'Semua Produk',
                    style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w800, color: AppTheme.textDark),
                  ),
                  if (!_isSearching)
                    Text('${_products.length} item', style: GoogleFonts.poppins(fontSize: 12, color: AppTheme.textLight)),
                ],
              ),
            ),
          ),

          // Product list / loading / empty
          if (_isLoading)
            const SliverFillRemaining(child: Center(child: CircularProgressIndicator(color: AppTheme.primary)))
          else if (_products.isEmpty)
            SliverFillRemaining(
              child: Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                const Icon(Icons.search_off_rounded, size: 56, color: AppTheme.textLight),
                const SizedBox(height: 12),
                Text('Produk tidak ditemukan', style: GoogleFonts.poppins(color: AppTheme.textLight, fontSize: 14)),
              ])),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (ctx, i) => _ProductTile(product: _products[i]),
                  childCount: _products.length,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ProductTile extends StatelessWidget {
  final Product product;
  const _ProductTile({required this.product});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => DetailPage(productId: product.id))),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 2))],
        ),
        child: Row(
          children: [
            // Thumbnail
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: CachedNetworkImage(
                imageUrl: product.thumbnail,
                width: 72, height: 72,
                fit: BoxFit.cover,
                placeholder: (ctx, url) => Container(width: 72, height: 72, color: AppTheme.surfaceGray),
                errorWidget: (ctx, url, _) => Container(width: 72, height: 72, color: AppTheme.surfaceGray, child: const Icon(Icons.image_outlined, color: AppTheme.textLight)),
              ),
            ),
            const SizedBox(width: 14),
            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Category badge
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppTheme.primary.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(50),
                    ),
                    child: Text(product.category, style: GoogleFonts.poppins(fontSize: 10, color: AppTheme.primary, fontWeight: FontWeight.w600)),
                  ),
                  const SizedBox(height: 5),
                  Text(product.title, style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w700, color: AppTheme.textDark), maxLines: 2, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Text('\$${product.price.toStringAsFixed(2)}', style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w800, color: AppTheme.primary)),
                      const SizedBox(width: 8),
                      const Icon(Icons.star_rounded, color: AppTheme.accent, size: 14),
                      const SizedBox(width: 2),
                      Text(product.rating.toStringAsFixed(1), style: GoogleFonts.poppins(fontSize: 11, color: AppTheme.textMedium)),
                    ],
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: AppTheme.textLight),
          ],
        ),
      ),
    );
  }
}
