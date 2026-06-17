// lib/screens/buyer/product_listing_screen.dart
import 'package:flutter/material.dart';
import '../../providers/app_state.dart';
import '../../utils/app_theme.dart';
import '../../widgets/widgets.dart';
import '../../models/models.dart';
import 'product_detail_screen.dart';

class ProductListingScreen extends StatefulWidget {
  final String? initialCategory;
  const ProductListingScreen({super.key, this.initialCategory});
  @override
  State<ProductListingScreen> createState() => _ProductListingScreenState();
}

class _ProductListingScreenState extends State<ProductListingScreen> {
  final _searchCtrl = TextEditingController();
  final _state = AppState();
  String _query = '', _selectedCat = 'All', _selectedCond = 'All';
  double _maxPrice = 10000;
  bool _filtersVisible = false;

  // Snacks removed from categories
  static const _categories = [
    'All', 'Books', 'Electronics', 'Clothing',
    'Stationery', 'Services', 'Accessories', 'Notes'
  ];
  static const _conditions = ['All', 'New', 'Like New', 'Excellent', 'Good', 'Fair'];

  @override
  void initState() {
    super.initState();
    if (widget.initialCategory != null) _selectedCat = widget.initialCategory!;
  }

  @override
  void dispose() { _searchCtrl.dispose(); super.dispose(); }

  List<ProductModel> _filter(List<ProductModel> all) {
    return all.where((p) {
      final matchQ     = _query.isEmpty || p.title.toLowerCase().contains(_query.toLowerCase());
      final matchCat   = _selectedCat == 'All' || p.category == _selectedCat;
      final matchCond  = _selectedCond == 'All' || p.condition == _selectedCond;
      final matchPrice = p.price <= _maxPrice;
      return matchQ && matchCat && matchCond && matchPrice;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final isNested = widget.initialCategory != null;
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: isNested
          ? AppBar(
              flexibleSpace: Container(
                decoration: const BoxDecoration(gradient: AppColors.gradHeader)),
              title: Text(_selectedCat),
            )
          : null,
      body: StreamBuilder<List<ProductModel>>(
        stream: _state.approvedProductsStream,
        builder: (context, snap) {
          final all      = snap.data ?? [];
          final filtered = _filter(all);
          return Column(children: [
            // ── Search Bar ──────────────────────────────────────
            Container(
              color: Colors.white,
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              child: Row(children: [
                Expanded(
                  child: TextField(
                    controller: _searchCtrl,
                    onChanged: (v) => setState(() => _query = v),
                    decoration: InputDecoration(
                      hintText: 'Search products...',
                      prefixIcon: const Icon(Icons.search, color: AppColors.primary),
                      suffixIcon: _query.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear, color: AppColors.textSub),
                              onPressed: () {
                                _searchCtrl.clear();
                                setState(() => _query = '');
                              })
                          : null,
                      contentPadding: const EdgeInsets.symmetric(vertical: 12),
                      filled: true, fillColor: AppColors.bgSecondary,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                GestureDetector(
                  onTap: () => setState(() => _filtersVisible = !_filtersVisible),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: _filtersVisible ? AppColors.primary : AppColors.bgSecondary,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(Icons.tune,
                      color: _filtersVisible ? Colors.white : AppColors.primary, size: 22),
                  ),
                ),
              ]),
            ),

            // ── Filters Panel ───────────────────────────────────
            AnimatedCrossFade(
              duration: const Duration(milliseconds: 250),
              crossFadeState: _filtersVisible
                  ? CrossFadeState.showFirst
                  : CrossFadeState.showSecond,
              firstChild: Container(
                color: Colors.white,
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Divider(),
                  Text('Category', style: AppText.semi(13)),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 36,
                    child: ListView(scrollDirection: Axis.horizontal, children:
                      _categories.map((c) => GestureDetector(
                        onTap: () => setState(() => _selectedCat = c),
                        child: Container(
                          margin: const EdgeInsets.only(right: 8),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                          decoration: BoxDecoration(
                            color: _selectedCat == c ? AppColors.primary : AppColors.bgSecondary,
                            borderRadius: BorderRadius.circular(20)),
                          child: Text(c, style: AppText.semi(12,
                            color: _selectedCat == c ? Colors.white : AppColors.primary)),
                        ),
                      )).toList(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text('Condition', style: AppText.semi(13)),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 36,
                    child: ListView(scrollDirection: Axis.horizontal, children:
                      _conditions.map((c) => GestureDetector(
                        onTap: () => setState(() => _selectedCond = c),
                        child: Container(
                          margin: const EdgeInsets.only(right: 8),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                          decoration: BoxDecoration(
                            color: _selectedCond == c ? AppColors.primaryMid : AppColors.bgSecondary,
                            borderRadius: BorderRadius.circular(20)),
                          child: Text(c, style: AppText.semi(12,
                            color: _selectedCond == c ? Colors.white : AppColors.primary)),
                        ),
                      )).toList(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(children: [
                    Text('Max Price: ', style: AppText.semi(13)),
                    Text('₹${_maxPrice.toStringAsFixed(0)}',
                      style: AppText.semi(13, color: AppColors.primary)),
                  ]),
                  Slider(
                    value: _maxPrice,
                    min: 50, max: 50000, divisions: 100,
                    activeColor: AppColors.primary,
                    onChanged: (v) => setState(() => _maxPrice = v),
                  ),
                ]),
              ),
              secondChild: const SizedBox.shrink(),
            ),

            // ── Results count ───────────────────────────────────
            Container(
              color: AppColors.bg,
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
              child: Row(children: [
                Text('${filtered.length} product${filtered.length != 1 ? 's' : ''} found',
                  style: AppText.body(13)),
              ]),
            ),

            // ── Grid ────────────────────────────────────────────
            Expanded(
              child: snap.connectionState == ConnectionState.waiting && all.isEmpty
                  ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
                  : filtered.isEmpty
                      ? const EmptyState(
                          emoji: '🔍',
                          title: 'No Products Found',
                          subtitle: 'Try adjusting your search or filters')
                      : GridView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2, mainAxisSpacing: 14,
                            crossAxisSpacing: 14, childAspectRatio: 0.72),
                          itemCount: filtered.length,
                          itemBuilder: (_, i) => ProductCard(
                            product: filtered[i],
                            onTap: () => Navigator.push(context,
                              MaterialPageRoute(builder: (_) =>
                                ProductDetailScreen(product: filtered[i]))),
                            onAddToCart: () {
                              _state.addToCart(filtered[i]);
                              ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                                content: Text('${filtered[i].title} added to cart'),
                                behavior: SnackBarBehavior.floating,
                                backgroundColor: AppColors.success,
                              ));
                            },
                          ),
                        ),
            ),
          ]);
        },
      ),
    );
  }
}
