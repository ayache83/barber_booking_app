import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/models/barber_shop.dart';
import '../../../../core/models/service.dart' as service_model;
import '../../../../core/models/barber.dart';
import '../../../../core/providers/barber_shop_provider.dart';

class ShopDetailsScreen extends StatefulWidget {
  final BarberShop shop;

  const ShopDetailsScreen({super.key, required this.shop});

  @override
  State<ShopDetailsScreen> createState() => _ShopDetailsScreenState();
}

class _ShopDetailsScreenState extends State<ShopDetailsScreen> {
  final List<service_model.Service> _selectedServices = [];
  Barber? _selectedBarber;
  DateTime _selectedDate = DateTime.now();
  String? _selectedTime;
  bool _isTimeAvailable = true;
  bool _isCheckingAvailability = false;
  final TextEditingController _timeController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF181611),
      body: CustomScrollView(
        slivers: [
          _buildSliverAppBar(),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  _buildShopInfoHeader(),
                  const SizedBox(height: 24),
                  _buildSectionTitle('اختر الخدمات'),
                  const SizedBox(height: 12),
                  _buildServicesList(),
                  const SizedBox(height: 24),
                  _buildSectionTitle('اختر الحلاق'),
                  const SizedBox(height: 12),
                  _buildBarbersList(),
                  const SizedBox(height: 24),
                  _buildSectionTitle('موعد الحجز'),
                  const SizedBox(height: 12),
                  _buildDateTimePicker(),
                  const SizedBox(height: 100), // Space for bottom bar
                ],
              ),
            ),
          ),
        ],
      ),
      bottomSheet: _buildBottomConfirmBar(),
    );
  }

  Widget _buildSliverAppBar() {
    return SliverAppBar(
      expandedHeight: 250,
      pinned: true,
      backgroundColor: const Color(0xFF181611),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: Colors.white),
        onPressed: () => Navigator.pop(context),
      ),
      actions: [
        Consumer<BarberShopProvider>(
          builder: (context, provider, _) {
            final isFav = provider.isFavorite(widget.shop.id);
            return IconButton(
              icon: Icon(
                isFav ? Icons.favorite : Icons.favorite_border,
                color: isFav ? Colors.red : Colors.white,
              ),
              onPressed: () => provider.toggleFavorite(widget.shop.id),
            );
          },
        ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          fit: StackFit.expand,
          children: [
            widget.shop.logoUrl != null
                ? Image.network(
                    widget.shop.logoUrl!,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => _buildPlaceholder(),
                  )
                : Container(color: Colors.grey[900]),
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.7),
                    Colors.transparent,
                    const Color(0xFF181611),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildShopInfoHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          widget.shop.name,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontWeight: FontWeight.bold,
            fontFamily: 'Cairo',
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            const Text(
              'الروضة، الرياض', // Placeholder for location details
              style: TextStyle(
                color: Color(0xFFB9B29D),
                fontSize: 14,
                fontFamily: 'Cairo',
              ),
            ),
            const SizedBox(width: 4),
            const Icon(Icons.location_on, color: Color(0xFF28728A), size: 16),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            _buildStatItem(Icons.star, '4.8', 'التقييم'),
            const SizedBox(width: 24),
            _buildStatItem(Icons.access_time, '45 دقيقة', 'متوسط الوقت'),
          ],
        ),
      ],
    );
  }

  Widget _buildStatItem(IconData icon, String value, String label) {
    return Row(
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            Text(
              label,
              style: const TextStyle(color: Colors.white54, fontSize: 10),
            ),
          ],
        ),
        const SizedBox(width: 8),
        Icon(icon, color: const Color(0xFFECB613), size: 20),
      ],
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 18,
        fontWeight: FontWeight.bold,
        fontFamily: 'Cairo',
      ),
    );
  }

  Widget _buildServicesList() {
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: widget.shop.services.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final service = widget.shop.services[index];
        final isSelected = _selectedServices.contains(service);
        return GestureDetector(
          onTap: () {
            setState(() {
              if (isSelected) {
                _selectedServices.remove(service);
              } else {
                _selectedServices.add(service);
              }
            });
          },
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isSelected
                  ? const Color(0xFFECB613).withValues(alpha: 0.1)
                  : const Color(0xFF27241C),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isSelected
                    ? const Color(0xFFECB613)
                    : const Color(0xFF544D3B).withValues(alpha: 0.3),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  isSelected ? Icons.check_circle : Icons.add_circle_outline,
                  color: isSelected
                      ? const Color(0xFFECB613)
                      : const Color(0xFFB9B29D),
                ),
                const Spacer(),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      service.name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Cairo',
                      ),
                    ),
                    Text(
                      '${service.durationMinutes} دقيقة',
                      style: const TextStyle(
                        color: Colors.white54,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 12),
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    image: service.imageUrl != null
                        ? DecorationImage(
                            image: NetworkImage(service.imageUrl!),
                            fit: BoxFit.cover,
                          )
                        : null,
                    color: Colors.white.withValues(alpha: 0.05),
                  ),
                  child: service.imageUrl == null
                      ? const Icon(
                          Icons.image_outlined,
                          color: Colors.white24,
                          size: 20,
                        )
                      : null,
                ),
                const SizedBox(width: 16),
                Text(
                  '${service.price} ر.س',
                  style: const TextStyle(
                    color: Color(0xFF0055FF),
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildBarbersList() {
    return SizedBox(
      height: 100,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        reverse: true,
        itemCount: widget.shop.barbers.length,
        separatorBuilder: (_, _) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final barber = widget.shop.barbers[index];
          final isSelected = _selectedBarber == barber;
          return GestureDetector(
            onTap: () => setState(() => _selectedBarber = barber),
            child: Column(
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isSelected
                          ? const Color(0xFFECB613)
                          : Colors.transparent,
                      width: 2,
                    ),
                    image: barber.imageUrl != null
                        ? DecorationImage(
                            image: NetworkImage(barber.imageUrl!),
                            fit: BoxFit.cover,
                          )
                        : null,
                  ),
                  child: barber.imageUrl == null
                      ? const Icon(
                          Icons.person,
                          color: Colors.white24,
                          size: 30,
                        )
                      : null,
                ),
                const SizedBox(height: 4),
                Text(
                  barber.name,
                  style: TextStyle(
                    color: isSelected
                        ? const Color(0xFF28728A)
                        : Colors.white70,
                    fontSize: 12,
                    fontFamily: 'Cairo',
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildDateTimePicker() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF27241C),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: _isTimeAvailable
              ? const Color(0xFF544D3B).withValues(alpha: 0.3)
              : Colors.red,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              TextButton(
                onPressed: () async {
                  final date = await showDatePicker(
                    context: context,
                    initialDate: _selectedDate,
                    firstDate: DateTime.now(),
                    lastDate: DateTime.now().add(const Duration(days: 30)),
                  );
                  if (date != null) {
                    setState(() {
                      _selectedDate = date;
                      _checkAvailability();
                    });
                  }
                },
                child: Text(
                  '${_selectedDate.year}/${_selectedDate.month}/${_selectedDate.day}',
                  style: const TextStyle(color: Color(0xFFECB613)),
                ),
              ),
              const Text(
                'اختر التاريخ',
                style: TextStyle(color: Colors.white, fontFamily: 'Cairo'),
              ),
            ],
          ),
          const Divider(color: Colors.white10),
          const SizedBox(height: 12),
          const Text(
            'أدخل وقت الحجز (مثال: 14:30)',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 14,
              fontFamily: 'Cairo',
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              if (_isCheckingAvailability)
                const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Color(0xFFECB613),
                  ),
                ),
              const SizedBox(width: 12),
              SizedBox(
                width: 120,
                child: TextField(
                  controller: _timeController,
                  keyboardType: TextInputType.datetime,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                  decoration: InputDecoration(
                    hintText: 'HH:MM',
                    hintStyle: const TextStyle(color: Colors.white24),
                    filled: true,
                    fillColor: Colors.black.withValues(alpha: 0.3),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(
                        color: _isTimeAvailable
                            ? const Color(0xFFECB613)
                            : Colors.red,
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(
                        color: _isTimeAvailable
                            ? const Color(0xFFECB613)
                            : Colors.red,
                      ),
                    ),
                    suffixIcon: IconButton(
                      icon: const Icon(
                        Icons.access_time,
                        color: Color(0xFFECB613),
                      ),
                      onPressed: () async {
                        final time = await showTimePicker(
                          context: context,
                          initialTime: TimeOfDay.now(),
                        );
                        if (time != null) {
                          final formattedTime =
                              '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
                          _timeController.text = formattedTime;
                          _checkAvailability();
                        }
                      },
                    ),
                  ),
                  onChanged: (v) {
                    if (v.length == 5) {
                      _checkAvailability();
                    }
                  },
                ),
              ),
            ],
          ),
          if (!_isTimeAvailable)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: const Text(
                'عذراً، هذا الموعد محجوز مسبقاً. يرجى اختيار وقت آخر.',
                style: TextStyle(
                  color: Colors.red,
                  fontSize: 12,
                  fontFamily: 'Cairo',
                ),
                textAlign: TextAlign.right,
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _checkAvailability() async {
    final time = _timeController.text;
    if (time.length != 5 || !time.contains(':')) return;

    setState(() {
      _isCheckingAvailability = true;
      _selectedTime = time;
    });

    final provider = Provider.of<BarberShopProvider>(context, listen: false);
    final available = await provider.checkTimeSlotAvailability(
      widget.shop.id,
      _selectedDate,
      time,
    );

    if (mounted) {
      setState(() {
        _isTimeAvailable = available;
        _isCheckingAvailability = false;
      });
    }
  }

  Widget _buildBottomConfirmBar() {
    if (_selectedServices.isEmpty) return const SizedBox.shrink();

    double total = _selectedServices.fold(0, (sum, item) => sum + item.price);
    final bool isTimeSelected = _selectedTime != null && _isTimeAvailable;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
      decoration: BoxDecoration(
        color: const Color(0xFF1D1B16),
        border: Border(
          top: BorderSide(
            color: const Color(0xFF544D3B).withValues(alpha: 0.5),
            width: 0.5,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.5),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!isTimeSelected)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.info_outline,
                    color: Color(0xFFECB613),
                    size: 16,
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'يرجى اختيار التوقيت المناسب والحلاق (اختياري)',
                    style: TextStyle(
                      color: Color(0xFFECB613),
                      fontSize: 12,
                      fontFamily: 'Cairo',
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          Row(
            children: [
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    gradient: isTimeSelected && !_isCheckingAvailability
                        ? const LinearGradient(
                            colors: [Color(0xFF0055FF), Color(0xFF00AAFF)],
                            begin: Alignment.centerRight,
                            end: Alignment.centerLeft,
                          )
                        : null,
                    color: isTimeSelected && !_isCheckingAvailability
                        ? null
                        : Colors.white10,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: isTimeSelected && !_isCheckingAvailability
                        ? [
                            BoxShadow(
                              color: const Color(
                                0xFF0055FF,
                              ).withValues(alpha: 0.3),
                              blurRadius: 15,
                              offset: const Offset(0, 4),
                            ),
                          ]
                        : [],
                  ),
                  child: ElevatedButton(
                    onPressed: _isCheckingAvailability
                        ? null
                        : () async {
                            if (!isTimeSelected) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'يرجى اختيار التوقيت المناسب أولاً',
                                    textAlign: TextAlign.right,
                                    style: TextStyle(fontFamily: 'Cairo'),
                                  ),
                                  backgroundColor: Colors.redAccent,
                                ),
                              );
                              return;
                            }

                            // Show loading
                            setState(() => _isCheckingAvailability = true);

                            final provider = Provider.of<BarberShopProvider>(
                              context,
                              listen: false,
                            );

                            final success = await provider.createBooking(
                              shopId: widget.shop.id,
                              services: _selectedServices,
                              date: _selectedDate,
                              time: _selectedTime!,
                              barberId: _selectedBarber?.id,
                              barberName: _selectedBarber?.name,
                            );

                            if (mounted) {
                              setState(() => _isCheckingAvailability = false);

                              if (success) {
                                // Show success dialog or snackbar
                                showDialog(
                                  context: context,
                                  barrierDismissible: false,
                                  builder: (context) => AlertDialog(
                                    backgroundColor: const Color(0xFF27241C),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(15),
                                    ),
                                    title: const Text(
                                      'تم الحجز بنجاح',
                                      textAlign: TextAlign.right,
                                      style: TextStyle(
                                        color: Color(0xFFECB613),
                                        fontFamily: 'Cairo',
                                      ),
                                    ),
                                    content: const Text(
                                      'يمكنك متابعة حالة حجزك في تبويب "حجوزاتي"',
                                      textAlign: TextAlign.right,
                                      style: TextStyle(
                                        color: Colors.white70,
                                        fontFamily: 'Cairo',
                                      ),
                                    ),
                                    actions: [
                                      TextButton(
                                        onPressed: () {
                                          Navigator.pop(context); // Pop dialog
                                          Navigator.pop(
                                            context,
                                            true,
                                          ); // Pop screen with success value
                                        },
                                        child: const Text(
                                          'حسناً',
                                          style: TextStyle(
                                            color: Color(0xFF0055FF),
                                            fontFamily: 'Cairo',
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              } else {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'فشل إنشاء الحجز. يرجى المحاولة لاحقاً.',
                                      textAlign: TextAlign.right,
                                      style: TextStyle(fontFamily: 'Cairo'),
                                    ),
                                    backgroundColor: Colors.redAccent,
                                  ),
                                );
                              }
                            }
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'تأكيد الحجز الآن',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        fontFamily: 'Cairo',
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 24),
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Text(
                    'المجموع الكلي',
                    style: TextStyle(color: Colors.white54, fontSize: 12),
                  ),
                  Text(
                    '$total ر.س',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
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
