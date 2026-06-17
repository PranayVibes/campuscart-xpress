// lib/screens/buyer/home_screen.dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../providers/app_state.dart';
import '../../utils/app_theme.dart';
import '../../widgets/widgets.dart';
import '../../models/models.dart';
import '../auth/login_screen.dart';
import '../admin/admin_shell.dart';
import 'product_detail_screen.dart';
import 'product_listing_screen.dart';
import 'sell_item_screen.dart';
import 'orders_screen.dart';
import 'profile_screen.dart';
import 'chat_list_screen.dart';
import 'complaints_screen.dart';
import 'stats_screen.dart';
import 'cart_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tab = 0, _banner = 0;
  final _pageCtrl = PageController();
  final _state    = AppState();
  Timer? _timer;

  static final _banners = [
    {
      'title': 'Sell Your Old Books!',
      'sub': 'Turn textbooks into cash',
      'emoji': '📚',
      'colors': [const Color(0xFF7C3AED), const Color(0xFF5B21B6)],
    },
    {
      'title': 'Find Great Electronics',
      'sub': 'Laptops, cables & accessories',
      'emoji': '💻',
      'colors': [const Color(0xFF6D28D9), const Color(0xFF9D5CF6)],
    },
    {
      'title': 'Student Exclusive Offers',
      'sub': 'Only on CampusCart Xpress',
      'emoji': '🎓',
      'colors': [const Color(0xFF5B21B6), const Color(0xFF7C3AED)],
    },
  ];

  // Snacks category removed
  static final _categories = [
    {'icon': '📚', 'label': 'Books'},
    {'icon': '💻', 'label': 'Electronics'},
    {'icon': '👕', 'label': 'Clothing'},
    {'icon': '✏️', 'label': 'Stationery'},
    {'icon': '🔧', 'label': 'Services'},
    {'icon': '🎒', 'label': 'Accessories'},
  ];

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!mounted) return;
      final next = (_banner + 1) % _banners.length;
      _pageCtrl.animateToPage(next,
          duration: const Duration(milliseconds: 500), curve: Curves.easeInOut);
    });
  }

  @override
  void dispose() { _timer?.cancel(); _pageCtrl.dispose(); super.dispose(); }

  void _goTo(Widget w) => Navigator.push(context, MaterialPageRoute(builder: (_) => w));

  void _logout() async {
    await _state.logout();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(context,
        MaterialPageRoute(builder: (_) => const LoginScreen()), (_) => false);
  }

  Widget _buildHome() {
    final user = _state.currentUser!;
    final firstName = user.name.split(' ').first;
    return StreamBuilder<List<ProductModel>>(
      stream: _state.approvedProductsStream,
      builder: (context, snap) {
        final products = snap.data ?? [];
        final featured = products.take(6).toList();
        return RefreshIndicator(
          color: AppColors.primary,
          onRefresh: () async => setState(() {}),
          child: CustomScrollView(slivers: [

            // ── Greeting ──────────────────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: Row(children: [
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('Hello, $firstName 👋',
                        style: AppText.semi(18, color: AppColors.textPrimary)),
                      Text('What are you looking for today?',
                        style: AppText.body(13)),
                    ]),
                  ),
                ]),
              ),
            ),

            // ── Banners ──────────────────────────────────────
            SliverToBoxAdapter(
              child: Column(children: [
                const SizedBox(height: 14),
                SizedBox(
                  height: 160,
                  child: PageView.builder(
                    controller: _pageCtrl,
                    onPageChanged: (i) => setState(() => _banner = i),
                    itemCount: _banners.length,
                    itemBuilder: (_, i) {
                      final b = _banners[i];
                      return Container(
                        margin: const EdgeInsets.symmetric(horizontal: 16),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: b['colors'] as List<Color>,
                            begin: Alignment.topLeft, end: Alignment.bottomRight),
                          borderRadius: BorderRadius.circular(22),
                        ),
                        padding: const EdgeInsets.all(22),
                        child: Row(children: [
                          Expanded(child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(b['title'] as String, style: GoogleFonts.poppins(
                                fontSize: 18, fontWeight: FontWeight.w800, color: Colors.white)),
                              const SizedBox(height: 5),
                              Text(b['sub'] as String, style: GoogleFonts.poppins(
                                fontSize: 12, color: Colors.white.withOpacity(0.8))),
                              const SizedBox(height: 12),
                              GestureDetector(
                                onTap: () => setState(() => _tab = 1),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.2),
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(color: Colors.white38)),
                                  child: Text('Explore →', style: AppText.semi(12, color: Colors.white)),
                                ),
                              ),
                            ],
                          )),
                          Text(b['emoji'] as String, style: const TextStyle(fontSize: 58)),
                        ]),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 10),
                Row(mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(_banners.length, (i) => AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    width: _banner == i ? 20 : 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: _banner == i ? AppColors.primary : AppColors.divider,
                      borderRadius: BorderRadius.circular(3)),
                  ))),
              ]),
            ),

            // ── Categories ────────────────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Browse Categories', style: AppText.semi(16)),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 90,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: _categories.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 10),
                      itemBuilder: (_, i) {
                        final cat = _categories[i];
                        return GestureDetector(
                          onTap: () => Navigator.push(context,
                            MaterialPageRoute(builder: (_) => ProductListingScreen(
                              initialCategory: cat['label'] as String))),
                          child: Container(
                            width: 78,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: AppColors.divider),
                              boxShadow: [BoxShadow(
                                color: AppColors.primary.withOpacity(0.05),
                                blurRadius: 6, offset: const Offset(0, 2))],
                            ),
                            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                              Text(cat['icon'] as String, style: const TextStyle(fontSize: 28)),
                              const SizedBox(height: 5),
                              Text(cat['label'] as String,
                                style: AppText.label(10), textAlign: TextAlign.center),
                            ]),
                          ),
                        );
                      },
                    ),
                  ),
                ]),
              ),
            ),

            // ── Featured Products ─────────────────────────────
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
              sliver: SliverToBoxAdapter(
                child: SectionHeader(
                  title: 'Featured Products',
                  action: 'See All',
                  onAction: () => setState(() => _tab = 1),
                ),
              ),
            ),

            if (snap.connectionState == ConnectionState.waiting && products.isEmpty)
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.all(40),
                  child: Center(child: CircularProgressIndicator(color: AppColors.primary)),
                ),
              )
            else if (products.isEmpty)
              const SliverToBoxAdapter(
                child: EmptyState(
                  emoji: '🛍️',
                  title: 'No Products Yet',
                  subtitle: 'Be the first to list a product!'),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverGrid(
                  delegate: SliverChildBuilderDelegate(
                    (_, i) => ProductCard(
                      product: featured[i],
                      onTap: () => _goTo(ProductDetailScreen(product: featured[i])),
                      onAddToCart: () {
                        _state.addToCart(featured[i]);
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                          content: Text('${featured[i].title} added to cart'),
                          behavior: SnackBarBehavior.floating,
                          backgroundColor: AppColors.success,
                          duration: const Duration(seconds: 2),
                        ));
                      },
                    ),
                    childCount: featured.length,
                  ),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2, mainAxisSpacing: 14,
                    crossAxisSpacing: 14, childAspectRatio: 0.72),
                ),
              ),

            const SliverToBoxAdapter(child: SizedBox(height: 24)),
          ]),
        );
      },
    );
  }

  Widget _buildTab() => switch (_tab) {
    1 => const ProductListingScreen(),
    2 => const SellItemScreen(),
    3 => const OrdersScreen(),
    _ => _buildHome(),
  };

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _state,
      builder: (context, _) {
        if (_state.currentUser == null) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        final user = _state.currentUser!;
        return Scaffold(
          drawer: AppDrawer(
            name: user.name, email: user.email, dept: user.department,
            isAdmin: user.isAdmin,
            onProfile:    () { Navigator.pop(context); _goTo(const ProfileScreen()); },
            onOrders:     () { Navigator.pop(context); _goTo(const OrdersScreen()); },
            onSell:       () { Navigator.pop(context); _goTo(const SellItemScreen()); },
            onChats:      () { Navigator.pop(context); _goTo(const ChatListScreen()); },
            onComplaints: () { Navigator.pop(context); _goTo(const ComplaintsScreen()); },
            onStats:      () { Navigator.pop(context); _goTo(const StatsScreen()); },
            onLogout: _logout,
            onAdminPanel: user.isAdmin
                ? () {
                    Navigator.pop(context);
                    Navigator.pushAndRemoveUntil(context,
                        MaterialPageRoute(builder: (_) => const AdminShell()), (_) => false);
                  }
                : null,
          ),
          appBar: AppBar(
            flexibleSpace: Container(
              decoration: const BoxDecoration(gradient: AppColors.gradHeader)),
            title: Row(mainAxisSize: MainAxisSize.min, children: [
              const Text('🛒', style: TextStyle(fontSize: 22)),
              const SizedBox(width: 6),
              RichText(text: TextSpan(children: [
                TextSpan(text: 'Campus', style: GoogleFonts.poppins(
                  fontSize: 20, fontWeight: FontWeight.w800, color: Colors.white)),
                TextSpan(text: 'Cart', style: GoogleFonts.poppins(
                  fontSize: 20, fontWeight: FontWeight.w400, color: Colors.white70)),
              ])),
            ]),
            actions: [
              AnimatedBuilder(
                animation: _state,
                builder: (_, __) => Stack(children: [
                  IconButton(
                    icon: const Icon(Icons.shopping_cart_outlined),
                    onPressed: () => _goTo(const CartScreen())),
                  if (_state.cartCount > 0)
                    Positioned(right: 6, top: 6,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: AppColors.pinkAccent,
                          shape: BoxShape.circle),
                        child: Text('${_state.cartCount}',
                          style: AppText.semi(9, color: Colors.white)),
                      )),
                ]),
              ),
            ],
          ),
          body: _buildTab(),
          bottomNavigationBar: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: AppColors.divider)),
              boxShadow: [BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10, offset: const Offset(0, -2))],
            ),
            child: BottomNavigationBar(
              currentIndex: _tab,
              onTap: (i) => setState(() => _tab = i),
              elevation: 0,
              backgroundColor: Colors.transparent,
              selectedItemColor: AppColors.primary,
              unselectedItemColor: AppColors.textHint,
              type: BottomNavigationBarType.fixed,
              selectedLabelStyle: AppText.semi(11),
              unselectedLabelStyle: AppText.body(11),
              items: const [
                BottomNavigationBarItem(icon: Icon(Icons.home_outlined), activeIcon: Icon(Icons.home), label: 'Home'),
                BottomNavigationBarItem(icon: Icon(Icons.explore_outlined), activeIcon: Icon(Icons.explore), label: 'Browse'),
                BottomNavigationBarItem(icon: Icon(Icons.sell_outlined), activeIcon: Icon(Icons.sell), label: 'Sell'),
                BottomNavigationBarItem(icon: Icon(Icons.shopping_bag_outlined), activeIcon: Icon(Icons.shopping_bag), label: 'Orders'),
              ],
            ),
          ),
        );
      },
    );
  }
}
