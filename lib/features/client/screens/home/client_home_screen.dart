import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import '../../../../core/providers/barber_shop_provider.dart';
import '../../../../core/models/barber_shop.dart';
import '../../../../core/models/appointment.dart';
import '../shop_details/shop_details_screen.dart';

class ClientHomeScreen extends StatefulWidget {
  final String? shopTypeFilter; // Optional initial filter

  const ClientHomeScreen({super.key, this.shopTypeFilter});

  @override
  State<ClientHomeScreen> createState() => _ClientHomeScreenState();
}

class _ClientHomeScreenState extends State<ClientHomeScreen> {
  bool _isLoading = true;
  final TextEditingController _searchController = TextEditingController();
  List<BarberShop> _filteredShops = [];
  int _currentTab = 3; // Home is index 3
  String _activeFilter = 'nearby'; // nearby, open, gender
  late String _currentShopType;

  @override
  void initState() {
    super.initState();
    _currentShopType = widget.shopTypeFilter ?? 'men';
    _loadShops();
  }

  Future<void> _loadShops() async {
    setState(() => _isLoading = true);
    try {
      final provider = Provider.of<BarberShopProvider>(context, listen: false);
      await provider.fetchBarberShops();
      await provider.fetchUserAppointments();
      _applyFilter();
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _applyFilter() {
    final provider = Provider.of<BarberShopProvider>(context, listen: false);
    final allShops = provider.barberShops;

    setState(() {
      _filteredShops = allShops.where((shop) {
        final bool typeMatch = shop.shopType == _currentShopType;
        final bool searchMatch =
            _searchController.text.isEmpty ||
            shop.name.toLowerCase().contains(
              _searchController.text.toLowerCase(),
            );
        return typeMatch && searchMatch;
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF181611),
      bottomNavigationBar: _buildBottomNav(),
      body: SafeArea(
        child: _currentTab == 3
            ? Column(
                children: [
                  _buildAppBar(),
                  _buildSearchBar(),
                  _buildFilterRow(),
                  Expanded(
                    child: _isLoading
                        ? const Center(
                            child: CircularProgressIndicator(
                              color: Color(0xFF28728A),
                            ),
                          )
                        : CustomScrollView(
                            slivers: [
                              SliverToBoxAdapter(child: _buildSectionHeader()),
                              _buildShopGrid(),
                              SliverToBoxAdapter(child: _buildInfoBanner()),
                              const SliverToBoxAdapter(
                                child: SizedBox(height: 20),
                              ),
                            ],
                          ),
                  ),
                ],
              )
            : _buildOtherTabs(),
      ),
    );
  }

  Widget _buildOtherTabs() {
    final provider = Provider.of<BarberShopProvider>(context);
    final favoriteShops = provider.barberShops
        .where((s) => provider.isFavorite(s.id))
        .toList();

    switch (_currentTab) {
      case 0:
        return _buildTemporaryTab('حسابي');
      case 1:
        return _buildFavoritesTab(favoriteShops);
      case 2:
        return _buildBookingsTab(provider.userAppointments);
    }
    return Container();
  }

  Widget _buildFavoritesTab(List<BarberShop> shops) {
    return Column(
      children: [
        _buildAppBar(),
        Expanded(
          child: shops.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.favorite_border,
                        size: 64,
                        color: Colors.white.withValues(alpha: 0.1),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'قائمة المفضلة فارغة',
                        style: TextStyle(
                          color: Colors.white54,
                          fontFamily: 'Cairo',
                        ),
                      ),
                    ],
                  ),
                )
              : CustomScrollView(
                  slivers: [
                    const SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.all(16.0),
                        child: Text(
                          'محلاتك المفضلة',
                          textAlign: TextAlign.right,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Cairo',
                          ),
                        ),
                      ),
                    ),
                    SliverPadding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      sliver: SliverGrid(
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              mainAxisSpacing: 16,
                              crossAxisSpacing: 16,
                              childAspectRatio: 0.72,
                            ),
                        delegate: SliverChildBuilderDelegate(
                          (context, index) => _buildShopGridCard(shops[index]),
                          childCount: shops.length,
                        ),
                      ),
                    ),
                  ],
                ),
        ),
      ],
    );
  }

  Widget _buildTemporaryTab(String title) {
    return Column(
      children: [
        _buildAppBar(),
        Expanded(
          child: Center(
            child: Text(
              'واجهة $title (قيد التطوير)',
              style: const TextStyle(color: Colors.white, fontFamily: 'Cairo'),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAppBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(
              Icons.notifications_none,
              color: Color(0xFF28728A),
              size: 28,
            ),
            onPressed: () {},
          ),
          Text(
            'قائمة الصالونات',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
              fontFamily: 'Cairo',
            ),
          ),
          IconButton(
            icon: const Icon(Icons.sort, color: Colors.white, size: 28),
            onPressed: () {},
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF27241C),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: const Color(0xFF544D3B).withValues(alpha: 0.3),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.2),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: TextField(
          controller: _searchController,
          onChanged: (value) => _applyFilter(),
          textAlign: TextAlign.right,
          style: const TextStyle(color: Colors.white, fontFamily: 'Cairo'),
          decoration: InputDecoration(
            hintText: 'ابحث عن صالون أو منطقة...',
            hintStyle: const TextStyle(
              color: Color(0xFFB9B29D),
              fontSize: 14,
              fontFamily: 'Cairo',
            ),
            suffixIcon: const Icon(Icons.search, color: Color(0xFFB9B29D)),
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFilterRow() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      reverse: true, // For RTL
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          _buildFilterChip(
            label: 'مفتوح الآن',
            icon: Icons.access_time_filled,
            isActive: _activeFilter == 'open',
            onTap: () => setState(() => _activeFilter = 'open'),
          ),
          const SizedBox(width: 8),
          _buildFilterChip(
            label: 'الأقرب',
            icon: Icons.near_me,
            isActive: _activeFilter == 'nearby',
            onTap: () => setState(() => _activeFilter = 'nearby'),
          ),
          const SizedBox(width: 8),
          _buildFilterChip(
            label: _currentShopType == 'men'
                ? 'الجنس (رجال/أطفال)'
                : 'الجنس (نساء)',
            icon: _currentShopType == 'men' ? Icons.people : Icons.woman,
            isActive: _activeFilter == 'gender',
            onTap: () {
              setState(() {
                _activeFilter = 'gender';
                _currentShopType = _currentShopType == 'men' ? 'women' : 'men';
                _applyFilter();
              });
            },
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip({
    required String label,
    required IconData icon,
    required bool isActive,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? const Color(0xFF0055FF) : const Color(0xFF27241C),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isActive ? Colors.transparent : const Color(0xFF544D3B),
          ),
        ),
        child: Row(
          children: [
            Text(
              label,
              style: TextStyle(
                color: isActive ? Colors.white : const Color(0xFFB9B29D),
                fontSize: 12,
                fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
                fontFamily: 'Cairo',
              ),
            ),
            const SizedBox(width: 6),
            Icon(
              icon,
              size: 16,
              color: isActive ? Colors.white : const Color(0xFFB9B29D),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            'عرض الكل',
            style: TextStyle(
              color: Color(0xFF0055FF),
              fontSize: 14,
              fontFamily: 'Cairo',
            ),
          ),
          const Text(
            'صالونات مميزة بالقرب منك',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
              fontFamily: 'Cairo',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildShopGrid() {
    if (_filteredShops.isEmpty) {
      return SliverToBoxAdapter(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(40.0),
            child: Text(
              'لا توجد نتائج',
              style: TextStyle(color: Color(0xFFB9B29D), fontFamily: 'Cairo'),
            ),
          ),
        ),
      );
    }

    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      sliver: SliverGrid(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 16,
          crossAxisSpacing: 16,
          childAspectRatio: 0.72,
        ),
        delegate: SliverChildBuilderDelegate((context, index) {
          final shop = _filteredShops[index];
          return AnimationConfiguration.staggeredGrid(
            position: index,
            duration: const Duration(milliseconds: 375),
            columnCount: 2,
            child: ScaleAnimation(
              child: FadeInAnimation(child: _buildShopGridCard(shop)),
            ),
          );
        }, childCount: _filteredShops.length),
      ),
    );
  }

  Widget _buildShopGridCard(BarberShop shop) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ShopDetailsScreen(shop: shop),
          ),
        ).then((result) {
          if (result == true) {
            setState(() => _currentTab = 2); // Switch to 'My Bookings' tab
          }
        });
      },
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF27241C),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: const Color(0xFF544D3B).withValues(alpha: 0.2),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.3),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            // Image with Rating Badge
            Expanded(
              child: Stack(
                children: [
                  Positioned.fill(
                    child: ClipRRect(
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(15),
                      ),
                      child: shop.logoUrl != null
                          ? Image.network(
                              shop.logoUrl!,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) => _buildPlaceholder(),
                            )
                          : _buildPlaceholder(),
                    ),
                  ),
                  Positioned(
                    top: 8,
                    left: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.star,
                            color: Color(0xFFECB613),
                            size: 14,
                          ),
                          const SizedBox(width: 2),
                          const Text(
                            '4.8', // Fixed for UI as requested
                            style: TextStyle(
                              color: Colors.black,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Consumer<BarberShopProvider>(
                      builder: (context, provider, child) {
                        final isFav = provider.isFavorite(shop.id);
                        return GestureDetector(
                          onTap: () => provider.toggleFavorite(shop.id),
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.3),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              isFav ? Icons.favorite : Icons.favorite_border,
                              color: isFav ? Colors.red : Colors.white,
                              size: 18,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),

            // Shop Info
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    shop.name,
                    textAlign: TextAlign.right,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Cairo',
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Text(
                          'الروضة، على بعد 3.5 كم', // Mocked as photo
                          textAlign: TextAlign.right,
                          style: const TextStyle(
                            color: Color(0xFFB9B29D),
                            fontSize: 10,
                            fontFamily: 'Cairo',
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(
                        Icons.location_on,
                        color: Color(0xFFB9B29D),
                        size: 12,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoBanner() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF0055FF).withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: const Color(0xFF0055FF).withValues(alpha: 0.2),
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: const BoxDecoration(
                color: Color(0xFF0055FF),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.info_outline,
                color: Colors.white,
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Text(
                    'حجز الصالونات',
                    style: TextStyle(
                      color: Color(0xFF0055FF),
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Cairo',
                    ),
                  ),
                  const Text(
                    'تصفح أرقى الصالونات في منطقتك واحجز موعدك بلمسة واحدة.',
                    textAlign: TextAlign.right,
                    style: TextStyle(
                      color: Color(0xFFB9B29D),
                      fontSize: 12,
                      fontFamily: 'Cairo',
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomNav() {
    return Container(
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(
            color: const Color(0xFF544D3B).withValues(alpha: 0.2),
          ),
        ),
      ),
      child: BottomNavigationBar(
        currentIndex: _currentTab,
        onTap: (index) => setState(() => _currentTab = index),
        backgroundColor: const Color(0xFF181611),
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFF0055FF),
        unselectedItemColor: const Color(0xFFB9B29D),
        selectedLabelStyle: const TextStyle(
          fontFamily: 'Cairo',
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
        unselectedLabelStyle: const TextStyle(
          fontFamily: 'Cairo',
          fontSize: 10,
        ),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            label: 'حسابي',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.favorite_border),
            label: 'المفضلة',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_today_outlined),
            label: 'حجوزاتي',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            label: 'الرئيسية',
          ),
        ],
      ),
    );
  }

  Widget _buildBookingsTab(List<Appointment> appointments) {
    return Column(
      children: [
        _buildAppBar(),
        Expanded(
          child: appointments.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.calendar_today_outlined,
                        size: 64,
                        color: Colors.white.withValues(alpha: 0.1),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'لا توجد حجوزات حالية',
                        style: TextStyle(
                          color: Colors.white54,
                          fontFamily: 'Cairo',
                        ),
                      ),
                    ],
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: appointments.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final app = appointments[index];
                    return Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFF27241C),
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(
                          color: const Color(0xFF544D3B).withValues(alpha: 0.2),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Builder(
                                builder: (context) {
                                  Color statusColor;
                                  String statusText;

                                  switch (app.status) {
                                    case 'pending':
                                      statusColor = Colors.orange;
                                      statusText = 'بانتظار التأكيد';
                                      break;
                                    case 'confirmed':
                                      statusColor = Colors.green;
                                      statusText = 'تم الحجز';
                                      break;
                                    case 'cancelled':
                                      statusColor = Colors.red;
                                      statusText = 'تم إلغاء الحجز';
                                      break;
                                    case 'completed':
                                      statusColor = Colors.grey;
                                      statusText = 'إنهاء';
                                      break;
                                    default:
                                      statusColor = Colors.blue;
                                      statusText = app.status;
                                  }

                                  return Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: statusColor.withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Text(
                                      statusText,
                                      style: TextStyle(
                                        color: statusColor,
                                        fontSize: 10,
                                        fontFamily: 'Cairo',
                                      ),
                                    ),
                                  );
                                },
                              ),
                              Text(
                                app.serviceName,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontFamily: 'Cairo',
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Text(
                                '${app.scheduledAt.year}/${app.scheduledAt.month}/${app.scheduledAt.day} - ${app.scheduledAt.hour}:${app.scheduledAt.minute.toString().padLeft(2, '0')}',
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 12,
                                ),
                              ),
                              const SizedBox(width: 8),
                              const Icon(
                                Icons.access_time,
                                color: Color(0xFFECB613),
                                size: 14,
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildPlaceholder() {
    return Container(
      color: const Color(0xFF181611),
      child: const Center(
        child: Icon(Icons.store, size: 40, color: Colors.white10),
      ),
    );
  }
}
