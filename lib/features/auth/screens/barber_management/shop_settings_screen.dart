import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../../../core/providers/barber_shop_provider.dart';
import '../../../../core/providers/auth_provider.dart';
import '../../../../core/models/barber.dart';

class ShopSettingsScreen extends StatefulWidget {
  const ShopSettingsScreen({super.key});

  @override
  State<ShopSettingsScreen> createState() => _ShopSettingsScreenState();
}

class _ShopSettingsScreenState extends State<ShopSettingsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _shopNameController = TextEditingController();
  final _shopAddressController = TextEditingController();
  final _shopPhoneController = TextEditingController();
  XFile? _imageFile;
  Uint8List? _imageBytes;
  String? _imagePath;
  bool _isLoading = false;
  String _shopType = 'men';

  // Weekly Schedule Data
  final Map<String, Map<String, dynamic>> _weeklySchedule = {
    'السبت': {
      'isOpen': true,
      'morning': {'from': '09:00 ص', 'to': '02:00 م', 'barbers': []},
      'evening': {'from': '04:00 م', 'to': '10:00 م', 'barbers': []},
    },
    'الأحد': {
      'isOpen': true,
      'morning': {'from': '09:00 ص', 'to': '02:00 م', 'barbers': []},
      'evening': {'from': '04:00 م', 'to': '10:00 م', 'barbers': []},
    },
    'الأثنين': {
      'isOpen': true,
      'morning': {'from': '09:00 ص', 'to': '02:00 م', 'barbers': []},
      'evening': {'from': '04:00 م', 'to': '10:00 م', 'barbers': []},
    },
    'الثلاثاء': {
      'isOpen': true,
      'morning': {'from': '09:00 ص', 'to': '02:00 م', 'barbers': []},
      'evening': {'from': '04:00 م', 'to': '10:00 م', 'barbers': []},
    },
    'الأربعاء': {
      'isOpen': true,
      'morning': {'from': '09:00 ص', 'to': '02:00 م', 'barbers': []},
      'evening': {'from': '04:00 م', 'to': '10:00 م', 'barbers': []},
    },
    'الخميس': {
      'isOpen': true,
      'morning': {'from': '09:00 ص', 'to': '02:00 م', 'barbers': []},
      'evening': {'from': '04:00 م', 'to': '10:00 م', 'barbers': []},
    },
    'الجمعة': {
      'isOpen': false,
      'morning': {'from': '09:00 ص', 'to': '02:00 م', 'barbers': []},
      'evening': {'from': '04:00 م', 'to': '10:00 م', 'barbers': []},
    },
  };

  // Annual Holidays Data
  final List<Map<String, String>> _annualHolidays = [
    {'name': 'عيد الأضحى', 'date': '15 يونيو - 18 يونيو'},
  ];

  @override
  void initState() {
    super.initState();
    _loadCurrentShopData();
  }

  void _loadCurrentShopData() {
    final shopProvider = Provider.of<BarberShopProvider>(
      context,
      listen: false,
    );
    final shop = shopProvider.shop;

    if (shop != null) {
      _shopNameController.text = shop.name;
      _shopAddressController.text = shop.location ?? '';
      _shopPhoneController.text = shop.phone ?? '';
      _shopType = shop.shopType;
      if (shop.logoUrl != null && shop.logoUrl!.isNotEmpty) {
        _imagePath = shop.logoUrl;
      }

      // Load phone, fallback to user phone if shop phone is missing
      if (shop.phone != null && shop.phone!.isNotEmpty) {
        _shopPhoneController.text = shop.phone!;
      } else {
        // Try to get phone from AuthProvider if available
        final authProvider = Provider.of<AuthProvider>(context, listen: false);
        if (authProvider.currentUser != null &&
            authProvider.currentUser!.phone.isNotEmpty) {
          _shopPhoneController.text = authProvider.currentUser!.phone;
        }
      }

      if (shop.workingHours != null && shop.workingHours!.isNotEmpty) {
        _weeklySchedule.clear();
        shop.workingHours!.forEach((key, value) {
          _weeklySchedule[key] = Map<String, dynamic>.from(value);
        });
      }

      if (shop.holidays != null && shop.holidays!.isNotEmpty) {
        _annualHolidays.clear();
        for (var holiday in shop.holidays!) {
          _annualHolidays.add(Map<String, String>.from(holiday));
        }
      }
    }
  }

  @override
  void dispose() {
    _shopNameController.dispose();
    _shopAddressController.dispose();
    _shopPhoneController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      final bytes = await pickedFile.readAsBytes();
      setState(() {
        _imageFile = pickedFile;
        _imageBytes = bytes;
        _imagePath = pickedFile.path;
      });
    }
  }

  Future<void> _saveShopSettings() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final shopProvider = Provider.of<BarberShopProvider>(
        context,
        listen: false,
      );
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final shop = shopProvider.shop;

      if (shop == null) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('يجب تسجيل الدخول أولاً')));
        return;
      }

      // Upload image if needed
      if (_imageBytes != null) {
        final uploadedUrl = await shopProvider.uploadImage(
          'shop_logo_${DateTime.now().millisecondsSinceEpoch}.jpg',
          _imageBytes!,
          'shop-logos', // Assuming this bucket exists
        );
        if (uploadedUrl != null) {
          _imagePath = uploadedUrl;
        }
      }

      // Update shop data
      final success = await shopProvider.updateBarberShopInDatabase(
        shop.copyWith(
          name: _shopNameController.text.trim(),
          location: _shopAddressController.text.trim(),
          phone: _shopPhoneController.text.trim(),
          shopType: _shopType,
          logoUrl: _imagePath,
          workingHours: _weeklySchedule,
          holidays: _annualHolidays,
        ),
      );

      if (success) {
        // Update auth provider as well
        authProvider.setShopName(_shopNameController.text.trim());
        authProvider.setShopType(_shopType);
        authProvider.setShopAddress(_shopAddressController.text.trim());
        if (_imagePath != null) {
          authProvider.setShopLogoUrl(_imagePath);
        }

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('تم تحديث إعدادات المحل بنجاح')),
          );
          Navigator.pop(context, true); // Return success to parent
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('فشل تحديث إعدادات المحل')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('حدث خطأ: $e')));
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _selectBarbers(BuildContext context, Map<String, dynamic> periodData) {
    final shopProvider = Provider.of<BarberShopProvider>(
      context,
      listen: false,
    );
    final allBarbers = shopProvider.shop?.barbers ?? [];
    List<String> currentBarbers = List<String>.from(periodData['barbers']);

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: const Color(0xFF1E1E1E),
              title: const Text(
                'اختر الحلاقين',
                textAlign: TextAlign.right,
                style: TextStyle(color: Colors.white, fontFamily: 'Cairo'),
              ),
              content: SizedBox(
                width: double.maxFinite,
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: allBarbers.length,
                  itemBuilder: (context, index) {
                    final barber = allBarbers[index];
                    final isSelected = currentBarbers.contains(barber.name);
                    return CheckboxListTile(
                      title: Text(
                        barber.name,
                        textAlign: TextAlign.right,
                        style: const TextStyle(color: Colors.white),
                      ),
                      value: isSelected,
                      activeColor: const Color(0xFFFFCC00),
                      checkColor: Colors.black,
                      onChanged: (val) {
                        setDialogState(() {
                          if (val == true) {
                            currentBarbers.add(barber.name);
                          } else {
                            currentBarbers.remove(barber.name);
                          }
                        });
                      },
                    );
                  },
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text(
                    'إلغاء',
                    style: TextStyle(color: Colors.white54),
                  ),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFFCC00),
                    foregroundColor: Colors.black,
                  ),
                  onPressed: () {
                    setState(() {
                      periodData['barbers'] = currentBarbers;
                    });
                    Navigator.pop(context);
                  },
                  child: const Text('حفظ'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0F0F),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: const Icon(Icons.help_outline, color: Colors.white),
        title: const Text(
          'ساعات العمل والإجازات',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
            fontFamily: 'Cairo',
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.arrow_forward, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 120),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                // Shop Logo Section
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E1E1E),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.05),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const Text(
                        'شعار المحل',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      GestureDetector(
                        onTap: _pickImage,
                        child: Container(
                          height: 160,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.05),
                            borderRadius: BorderRadius.circular(15),
                            border: Border.all(
                              color: _imageFile != null
                                  ? const Color(
                                      0xFFFFCC00,
                                    ).withValues(alpha: 0.3)
                                  : Colors.white.withValues(alpha: 0.1),
                            ),
                          ),
                          child: _imageBytes != null
                              ? ClipRRect(
                                  borderRadius: BorderRadius.circular(15),
                                  child: Image.memory(
                                    _imageBytes!,
                                    fit: BoxFit.cover,
                                  ),
                                )
                              : (_imagePath != null && _imagePath!.isNotEmpty)
                              ? ClipRRect(
                                  borderRadius: BorderRadius.circular(15),
                                  child: Image.network(
                                    _imagePath!,
                                    fit: BoxFit.cover,
                                    errorBuilder:
                                        (context, error, stackTrace) =>
                                            const Center(
                                              child: Icon(
                                                Icons.error,
                                                color: Colors.white54,
                                              ),
                                            ),
                                  ),
                                )
                              : const Center(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.image,
                                        color: Colors.white54,
                                        size: 40,
                                      ),
                                      SizedBox(height: 8),
                                      Text(
                                        'اختر صورة',
                                        style: TextStyle(
                                          color: Colors.white54,
                                          fontSize: 14,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'اختر شعاراً واضحاً لمحل الحلاقة لعرضه للعملاء',
                        style: TextStyle(color: Colors.white54, fontSize: 12),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 30),

                // Basic Information Section
                Form(
                  key: _formKey,
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E1E1E),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.05),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        const Text(
                          'المعلومات الأساسية',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 20),

                        // Shop Name Field
                        _buildInputField(
                          controller: _shopNameController,
                          label: 'اسم المحل',
                          hintText: 'أدخل اسم محل الحلاقة',
                          icon: Icons.storefront_outlined,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'يرجى إدخال اسم المحل';
                            }
                            if (value.length < 3) {
                              return 'يجب أن يكون اسم المحل على الأقل 3 أحرف';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),

                        // Shop Address Field
                        _buildInputField(
                          controller: _shopAddressController,
                          label: 'عنوان المحل',
                          hintText: 'أدخل عنوان محل الحلاقة',
                          icon: Icons.location_on_outlined,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'يرجى إدخال عنوان المحل';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),

                        // Shop Phone Field
                        _buildInputField(
                          controller: _shopPhoneController,
                          label: 'رقم هاتف المحل',
                          hintText: '+212 5 XX XX XX XX',
                          icon: Icons.phone_outlined,
                          keyboardType: TextInputType.phone,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'يرجى إدخال رقم هاتف المحل';
                            }
                            if (!RegExp(
                              r'^\+?[\d\s\-\(\)]{8,}$',
                            ).hasMatch(value)) {
                              return 'يرجى إدخال رقم هاتف صحيح';
                            }
                            return null;
                          },
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 30),

                // Shop Type Section
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E1E1E),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.05),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const Text(
                        'نوع المحل',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildShopTypeOption(
                            type: 'men',
                            label: 'رجال',
                            icon: Icons.male,
                          ),
                          _buildShopTypeOption(
                            type: 'women',
                            label: 'نساء',
                            icon: Icons.female,
                          ),
                          _buildShopTypeOption(
                            type: 'unisex',
                            label: 'مختلط',
                            icon: Icons.star,
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'اختر نوع المحل لعرض الخدمات المناسبة',
                        style: TextStyle(color: Colors.white54, fontSize: 12),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 30),

                const Text(
                  'الجدول الأسبوعي',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Cairo',
                  ),
                ),
                const SizedBox(height: 20),

                // Weekly Cards
                ..._weeklySchedule.entries.map(
                  (entry) => _buildDayCard(entry.key, entry.value),
                ),

                const SizedBox(height: 30),

                // Annual Holidays Section
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    InkWell(
                      onTap: () {
                        setState(() {
                          _annualHolidays.add({
                            'name': 'إجازة جديدة',
                            'date': '1 يناير - 2 يناير',
                          });
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1E1C14),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: const Color(
                              0xFFFFCC00,
                            ).withValues(alpha: 0.2),
                          ),
                        ),
                        child: const Row(
                          children: [
                            Icon(Icons.add, color: Color(0xFFFFCC00), size: 18),
                            SizedBox(width: 4),
                            Text(
                              'إضافة',
                              style: TextStyle(
                                color: Color(0xFFFFCC00),
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                fontFamily: 'Cairo',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const Text(
                      'إجازات سنوية',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Cairo',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Holidays Cards
                ..._annualHolidays.map((holiday) => _buildHolidayCard(holiday)),
              ],
            ),
          ),

          // Save Button Fixed at Bottom
          Positioned(
            bottom: 20,
            left: 20,
            right: 20,
            child: SizedBox(
              width: double.infinity,
              height: 60,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _saveShopSettings,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFF9A825),
                  foregroundColor: Colors.black,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                  elevation: 5,
                ),
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.black)
                    : const Text(
                        'حفظ التعديلات',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Cairo',
                        ),
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDayCard(String day, Map<String, dynamic> data) {
    bool isOpen = data['isOpen'] ?? false;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Column(
        children: [
          // Header: Day Name and Switch
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Switch(
                    value: isOpen,
                    onChanged: (val) {
                      setState(() {
                        data['isOpen'] = val;
                      });
                    },
                    activeThumbColor: Colors.white,
                    activeTrackColor: const Color(0xFFF9A825),
                    inactiveThumbColor: Colors.white,
                    inactiveTrackColor: Colors.grey[800],
                  ),
                ],
              ),
              Row(
                children: [
                  Text(
                    day,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Cairo',
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Icon(Icons.circle, color: Color(0xFFF9A825), size: 10),
                ],
              ),
            ],
          ),

          if (isOpen) ...[
            const SizedBox(height: 20),
            // Morning Period
            _buildPeriodSection(
              title: 'الفترة الصباحية',
              icon: Icons.wb_sunny_outlined,
              periodData: data['morning'],
            ),
            const SizedBox(height: 20),
            // Evening Period
            _buildPeriodSection(
              title: 'الفترة المسائية',
              icon: Icons.nights_stay_outlined,
              periodData: data['evening'],
              isEvening: true,
            ),
          ] else ...[
            const SizedBox(height: 10),
            const Text(
              'يوم إجازة',
              style: TextStyle(color: Colors.white30, fontFamily: 'Cairo'),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPeriodSection({
    required String title,
    required IconData icon,
    required Map<String, dynamic> periodData,
    bool isEvening = false,
  }) {
    List<String> barbers = List<String>.from(periodData['barbers']);

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            InkWell(
              onTap: () => _selectBarbers(context, periodData),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E1C14),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.add, color: Color(0xFFF9A825), size: 16),
                    SizedBox(width: 4),
                    Text(
                      'اختر الحلاقين',
                      style: TextStyle(
                        color: Color(0xFFF9A825),
                        fontSize: 12,
                        fontFamily: 'Cairo',
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Row(
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Color(0xFFF9A825),
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Cairo',
                  ),
                ),
                const SizedBox(width: 8),
                Icon(icon, color: Color(0xFFF9A825), size: 18),
              ],
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // From Time
            _buildTimeBox(
              label: 'من',
              data: periodData,
              key: 'from',
              isEvening: isEvening,
            ),
            const SizedBox(width: 10),
            // To Time
            _buildTimeBox(
              label: 'إلى',
              data: periodData,
              key: 'to',
              isEvening: isEvening,
            ),
          ],
        ),
        const SizedBox(height: 12),
        // Barbers Row
        if (barbers.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: Colors.white10,
                style: BorderStyle.none,
              ), // Custom dashed border needed?
            ),
            child: const Center(
              child: Text(
                'لا يوجد حلاقين معينين',
                style: TextStyle(
                  color: Colors.white24,
                  fontSize: 12,
                  fontFamily: 'Cairo',
                ),
              ),
            ),
          )
        else
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: barbers
                .map((barber) => _buildBarberAvatar(barber))
                .toList(),
          ),
      ],
    );
  }

  Widget _buildTimeBox({
    required String label,
    required Map<String, dynamic> data,
    required String key,
    bool isEvening = false,
  }) {
    String currentValue = data[key] ?? '';
    // Determine default period based on section
    String defaultPeriod = isEvening ? 'م' : 'ص';

    // Ensure we have a valid initial value or defaults
    if (currentValue.isEmpty) currentValue = '00:00 $defaultPeriod';

    // Split "09:00 ص" -> timePart="09:00", periodPart="ص"
    final split = currentValue.split(' ');
    String timePart = split.isNotEmpty ? split[0] : '00:00';
    String periodPart = split.length > 1 ? split[1] : defaultPeriod;

    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        decoration: BoxDecoration(
          color: const Color(0xFF262626),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              label,
              style: const TextStyle(
                color: Colors.white30,
                fontSize: 10,
                fontFamily: 'Cairo',
              ),
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // AM/PM Toggle
                GestureDetector(
                  onTap: () {
                    final newPeriod = periodPart == 'ص' ? 'م' : 'ص';
                    data[key] = '$timePart $newPeriod';
                    // Rebuild to show new toggle state if needed, though parent setState handles it?
                    // Since we are inside a map method of the parent build, setState on parent is best.
                    // But here we might need a Stateful wrapper or just force update:
                    (context as Element).markNeedsBuild();
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: periodPart == 'ص'
                          ? const Color(0xFFFFCC00).withValues(alpha: 0.2)
                          : const Color(0xFF1A1A1A),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: periodPart == 'ص'
                            ? const Color(0xFFFFCC00)
                            : Colors.white12,
                      ),
                    ),
                    child: Text(
                      periodPart,
                      style: TextStyle(
                        color: periodPart == 'ص'
                            ? const Color(0xFFFFCC00)
                            : Colors.white70,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                        fontFamily: 'Cairo',
                      ),
                    ),
                  ),
                ),

                const SizedBox(width: 8),

                // Time Input (e.g. 09:00)
                Expanded(
                  child: SizedBox(
                    height: 30, // constrain height
                    child: TextField(
                      controller: TextEditingController(text: timePart)
                        ..selection = TextSelection.fromPosition(
                          TextPosition(offset: timePart.length),
                        ),
                      onChanged: (newTime) {
                        data[key] = '$newTime $periodPart';
                      },
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                      textAlign: TextAlign.end,
                      keyboardType: TextInputType.datetime,
                      decoration: const InputDecoration(
                        isDense: true,
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.zero,
                        hintText: '00:00',
                        hintStyle: TextStyle(color: Colors.white30),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBarberAvatar(String name) {
    final shopProvider = Provider.of<BarberShopProvider>(
      context,
      listen: false,
    );
    final barber = shopProvider.shop?.barbers.firstWhere(
      (b) => b.name == name,
      orElse: () => Barber(id: '', name: name, specialty: '', imageUrl: null),
    );

    return Padding(
      padding: const EdgeInsets.only(left: 8),
      child: Column(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: Colors.grey[800],
            backgroundImage: barber?.imageUrl != null
                ? NetworkImage(barber!.imageUrl!)
                : null,
            child: barber?.imageUrl == null
                ? const Icon(Icons.person, color: Colors.white54, size: 20)
                : null,
          ),
          const SizedBox(height: 4),
          Text(
            name,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 10,
              fontFamily: 'Cairo',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHolidayCard(Map<String, String> holiday) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.white54),
            onPressed: () {
              setState(() {
                _annualHolidays.remove(holiday);
              });
            },
          ),
          Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    holiday['name']!,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      fontFamily: 'Cairo',
                    ),
                  ),
                  Text(
                    holiday['date']!,
                    style: const TextStyle(color: Colors.white30, fontSize: 12),
                  ),
                ],
              ),
              const SizedBox(width: 16),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E1C14),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.calendar_today,
                  color: Color(0xFFF9A825),
                  size: 20,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required String label,
    required String hintText,
    required IconData icon,
    required String? Function(String?) validator,
    TextInputType? keyboardType,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Padding(
          padding: const EdgeInsets.only(right: 8, bottom: 8),
          child: Text(
            label,
            style: const TextStyle(color: Colors.white70, fontSize: 14),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFF2A2A2A),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
          ),
          child: TextFormField(
            controller: controller,
            keyboardType: keyboardType,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              hintText: hintText,
              hintStyle: const TextStyle(color: Colors.white54),
              prefixIcon: Icon(icon, color: Colors.white54),
              prefixIconConstraints: const BoxConstraints(minWidth: 40),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 14,
              ),
              border: InputBorder.none,
              focusedBorder: InputBorder.none,
              enabledBorder: InputBorder.none,
            ),
            validator: validator,
          ),
        ),
      ],
    );
  }

  Widget _buildShopTypeOption({
    required String type,
    required String label,
    required IconData icon,
  }) {
    final isSelected = _shopType == type;

    return Column(
      children: [
        GestureDetector(
          onTap: () {
            setState(() {
              _shopType = type;
            });
          },
          child: Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: isSelected
                  ? const Color(0xFFFFCC00).withValues(alpha: 0.2)
                  : const Color(0xFF2A2A2A),
              borderRadius: BorderRadius.circular(15),
              border: Border.all(
                color: isSelected
                    ? const Color(0xFFFFCC00)
                    : Colors.white.withValues(alpha: 0.1),
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  color: isSelected ? const Color(0xFFFFCC00) : Colors.white54,
                  size: 28,
                ),
                const SizedBox(height: 8),
                Text(
                  label,
                  style: TextStyle(
                    color: isSelected
                        ? const Color(0xFFFFCC00)
                        : Colors.white54,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
