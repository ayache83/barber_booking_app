import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:math' as math;
import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import '../location_picker/location_picker_screen.dart';
import '../../../../core/providers/auth_provider.dart';

class BarberRegistrationScreen extends StatefulWidget {
  const BarberRegistrationScreen({super.key});

  @override
  State<BarberRegistrationScreen> createState() =>
      _BarberRegistrationScreenState();
}

// ويدجت مخصص للتعامل مع الصور على الويب والهاتف المحمول
class PlatformImage extends StatelessWidget {
  final String imagePath;
  final double? width;
  final double? height;
  final BoxFit? fit;
  final Widget? errorWidget;

  const PlatformImage({
    super.key,
    required this.imagePath,
    this.width,
    this.height,
    this.fit,
    this.errorWidget,
  });

  @override
  Widget build(BuildContext context) {
    if (kIsWeb) {
      // على الويب، نعرض معلومات عن الصورة بدلاً من محاولة عرضها
      return Container(
        color: Colors.grey[200],
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.image, color: Colors.grey[600], size: 24),
              const SizedBox(height: 4),
              Text(
                'صورة مرفوعة',
                style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                '(لا يمكن عرض الصور على الويب)',
                style: TextStyle(color: Colors.grey[500], fontSize: 8),
              ),
            ],
          ),
        ),
      );
    } else {
      // على الهاتف المحمول، نستخدم Image.file كالمعتاد
      // تأكد من أن الصورة لها قيود مناسبة
      if (width == double.infinity || height == double.infinity) {
        return LayoutBuilder(
          builder: (context, constraints) {
            return Image.file(
              File(imagePath),
              width: width == double.infinity ? constraints.maxWidth : width,
              height: height == double.infinity
                  ? constraints.maxHeight
                  : height,
              fit: fit ?? BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return errorWidget ??
                    const Center(child: Icon(Icons.image, color: Colors.grey));
              },
            );
          },
        );
      } else {
        return Image.file(
          File(imagePath),
          width: width,
          height: height,
          fit: fit,
          errorBuilder: (context, error, stackTrace) {
            return errorWidget ??
                const Center(child: Icon(Icons.image, color: Colors.grey));
          },
        );
      }
    }
  }
}

class _BarberRegistrationScreenState extends State<BarberRegistrationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _shopNameController = TextEditingController();
  final ImagePicker _imagePicker = ImagePicker();
  final List<String> _documentPaths = [];
  final _ownerNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _commercialRegController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _useEmailAuth = true;
  String _shopType = 'men'; // Default to men
  LatLng? _shopLocation;
  bool _mapImageError = false;

  // دالة لحساب إحداثيات البلاط من إحداثيات خطوط الطول والعرض
  String _getMapTileUrl(LatLng location, int zoom) {
    final x = ((location.longitude + 180) / 360 * math.pow(2, zoom)).floor();
    final latRad = location.latitude * math.pi / 180;
    final y =
        ((1 - math.log(math.tan(latRad) + 1 / math.cos(latRad)) / math.pi) /
                2 *
                math.pow(2, zoom))
            .floor();
    return 'https://tile.openstreetmap.org/$zoom/$x/$y.png';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF181611),
      appBar: AppBar(
        backgroundColor: const Color(0xFF181611),
        elevation: 0,
        leading: GestureDetector(
          onTap: () {
            Navigator.pop(context);
          },
          child: Container(
            margin: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFF28728A),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.arrow_back_ios,
              color: Colors.white,
              size: 24,
            ),
          ),
        ),
        title: Text(
          'تسجيل حلاق / صاحب عمل جديد',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
            fontFamily: 'Cairo',
          ),
        ),
        centerTitle: true,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(
            color: const Color(0xFF544D3B).withValues(alpha: 0.2),
            height: 1,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Headline Section
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'ابدأ عملك اليوم',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Cairo',
                      letterSpacing: -0.015,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'أدخل بيانات المحل ليتمكن العملاء من العثور عليك بسهولة',
                    style: TextStyle(
                      color: const Color(0xFFB9B29D),
                      fontSize: 16,
                      fontFamily: 'Cairo',
                    ),
                  ),
                ],
              ),
            ),

            // Registration Form
            Form(
              key: _formKey,
              child: Column(
                children: [
                  const SizedBox(height: 16),

                  // Shop Name
                  _buildInputField(
                    controller: _shopNameController,
                    label: 'اسم المحل',
                    placeholder: 'إسم شهرة المحل ',
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'يرجى إدخال اسم المحل';
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 16),

                  // Owner Name
                  _buildInputField(
                    controller: _ownerNameController,
                    label: 'اسم صاحب العمل',
                    placeholder: 'أدخل اسمك ',
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'يرجى إدخال اسم صاحب العمل';
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 16),

                  // Shop Type Selection (Men/Women)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'نوع الخدمات المقدمة',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Cairo',
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFF27241C),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFF544D3B)),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: GestureDetector(
                                onTap: () {
                                  setState(() {
                                    _shopType = 'men';
                                  });
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 12,
                                  ),
                                  decoration: BoxDecoration(
                                    color: _shopType == 'men'
                                        ? const Color(0xFF28728A)
                                        : Colors.transparent,
                                    borderRadius: const BorderRadius.only(
                                      topRight: Radius.circular(12),
                                      bottomRight: Radius.circular(12),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.man,
                                        color: Colors.white,
                                        size: 20,
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        'حلاقة رجالية',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontWeight: _shopType == 'men'
                                              ? FontWeight.bold
                                              : FontWeight.normal,
                                          fontFamily: 'Cairo',
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            Expanded(
                              child: GestureDetector(
                                onTap: () {
                                  setState(() {
                                    _shopType = 'women';
                                  });
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 12,
                                  ),
                                  decoration: BoxDecoration(
                                    color: _shopType == 'women'
                                        ? const Color(0xFF28728A)
                                        : Colors.transparent,
                                    borderRadius: const BorderRadius.only(
                                      topLeft: Radius.circular(12),
                                      bottomLeft: Radius.circular(12),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.woman,
                                        color: Colors.white,
                                        size: 20,
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        'حلاقة نسائية',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontWeight: _shopType == 'women'
                                              ? FontWeight.bold
                                              : FontWeight.normal,
                                          fontFamily: 'Cairo',
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // Authentication Method Selection
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'طريقة المصادقة',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Cairo',
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFF27241C),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFF544D3B)),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: GestureDetector(
                                onTap: () {
                                  setState(() {
                                    _useEmailAuth = true;
                                  });
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 12,
                                  ),
                                  decoration: BoxDecoration(
                                    color: _useEmailAuth
                                        ? const Color(0xFF28728A)
                                        : Colors.transparent,
                                    borderRadius: const BorderRadius.only(
                                      topRight: Radius.circular(12),
                                      bottomRight: Radius.circular(12),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      if (_useEmailAuth)
                                        const Padding(
                                          padding: EdgeInsets.only(left: 8),
                                          child: Icon(
                                            Icons.check_circle,
                                            color: Color(0xFFECB613),
                                            size: 20,
                                          ),
                                        ),
                                      Text(
                                        'البريد الإلكتروني',
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontWeight: _useEmailAuth
                                              ? FontWeight.bold
                                              : FontWeight.normal,
                                          fontFamily: 'Cairo',
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            Expanded(
                              child: GestureDetector(
                                onTap: () {
                                  setState(() {
                                    _useEmailAuth = false;
                                  });
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 12,
                                  ),
                                  decoration: BoxDecoration(
                                    color: !_useEmailAuth
                                        ? const Color(0xFF28728A)
                                        : Colors.transparent,
                                    borderRadius: const BorderRadius.only(
                                      topLeft: Radius.circular(12),
                                      bottomLeft: Radius.circular(12),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      if (!_useEmailAuth)
                                        const Padding(
                                          padding: EdgeInsets.only(left: 8),
                                          child: Icon(
                                            Icons.check_circle,
                                            color: Color(0xFFECB613),
                                            size: 20,
                                          ),
                                        ),
                                      Text(
                                        'رقم الجوال',
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontWeight: !_useEmailAuth
                                              ? FontWeight.bold
                                              : FontWeight.normal,
                                          fontFamily: 'Cairo',
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // Phone Number (Always Required)
                  _buildInputField(
                    controller: _phoneController,
                    label: 'رقم الهاتف',
                    placeholder: '05XXXXXXXX',
                    keyboardType: TextInputType.phone,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(10),
                    ],
                    prefixIcon: Icons.phone_iphone,
                    isRTL: false,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'يرجى إدخال رقم الهاتف';
                      }
                      if (value.length != 10) {
                        return 'رقم الهاتف يجب أن يكون 10 أرقام';
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 16),

                  // Email (Only when selected as authentication method)
                  if (_useEmailAuth)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              'البريد الإلكتروني',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                fontFamily: 'Cairo',
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(
                                  0xFF28728A,
                                ).withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: const Color(0xFF28728A),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.verified_user,
                                    color: Color(0xFFECB613),
                                    size: 14,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    'وسيلة المصادقة',
                                    style: TextStyle(
                                      color: const Color(0xFFECB613),
                                      fontSize: 11,
                                      fontFamily: 'Cairo',
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Container(
                          decoration: BoxDecoration(
                            color: const Color(0xFF27241C),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFF544D3B)),
                          ),
                          child: TextFormField(
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            textDirection: TextDirection.ltr,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontFamily: 'Cairo',
                            ),
                            decoration: InputDecoration(
                              hintText: 'example@email.com',
                              hintStyle: TextStyle(
                                color: const Color(0xFFB9B29D),
                                fontSize: 16,
                                fontFamily: 'Cairo',
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 16,
                              ),
                              border: InputBorder.none,
                              prefixIcon: const Icon(
                                Icons.email,
                                color: Color(0xFFECB613),
                                size: 24,
                              ),
                              prefixIconConstraints: const BoxConstraints(
                                minWidth: 40,
                                minHeight: 40,
                              ),
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'يرجى إدخال البريد الإلكتروني';
                              }
                              if (!RegExp(
                                r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
                              ).hasMatch(value)) {
                                return 'يرجى إدخال بريد إلكتروني صحيح';
                              }
                              return null;
                            },
                          ),
                        ),
                      ],
                    ),

                  const SizedBox(height: 16),

                  // Password
                  _buildInputField(
                    controller: _passwordController,
                    label: 'كلمة المرور',
                    placeholder: 'أدخل كلمة المرور',
                    obscureText: true,
                    prefixIcon: Icons.lock,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'يرجى إدخال كلمة المرور';
                      }
                      if (value.length < 6) {
                        return 'كلمة المرور يجب أن تكون 6 أحرف على الأقل';
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 16),

                  // Confirm Password
                  _buildInputField(
                    controller: _confirmPasswordController,
                    label: 'تأكيد كلمة المرور',
                    placeholder: 'أعد إدخال كلمة المرور',
                    obscureText: true,
                    prefixIcon: Icons.lock_outline,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'يرجى تأكيد كلمة المرور';
                      }
                      if (value != _passwordController.text) {
                        return 'كلمتا المرور غير متطابقتين';
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 16),

                  // Commercial Registration (Optional)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'رقم السجل التجاري',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'Cairo',
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFF27241C),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: const Color(0xFF544D3B),
                              ),
                            ),
                            child: Text(
                              'اختياري',
                              style: TextStyle(
                                color: const Color(0xFFB9B29D),
                                fontSize: 12,
                                fontFamily: 'Cairo',
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      _buildInputField(
                        controller: _commercialRegController,
                        placeholder: 'أدخل رقم السجل إذا وجد',
                        showLabel: false,
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // Location Picker
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'الموقع الجغرافي',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Cairo',
                        ),
                      ),
                      const SizedBox(height: 8),
                      GestureDetector(
                        onTap: () async {
                          final result = await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => LocationPickerScreen(
                                initialLocation: _shopLocation,
                              ),
                            ),
                          );

                          if (result != null) {
                            setState(() {
                              _shopLocation = result;
                              _mapImageError = false;
                            });
                          }
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          decoration: BoxDecoration(
                            color: const Color(0xFF27241C),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFF544D3B)),
                          ),
                          height: 56,
                          child: Row(
                            children: [
                              Icon(
                                Icons.location_on,
                                color: const Color(0xFFECB613),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  _shopLocation != null
                                      ? 'تم تحديد موقع المحل (${_shopLocation!.latitude.toStringAsFixed(4)}, ${_shopLocation!.longitude.toStringAsFixed(4)})'
                                      : 'حدد موقع المحل على الخريطة',
                                  style: TextStyle(
                                    color: _shopLocation != null
                                        ? Colors.green
                                        : const Color(0xFFB9B29D),
                                    fontFamily: 'Cairo',
                                  ),
                                ),
                              ),
                              Icon(
                                Icons.arrow_back_ios,
                                color: const Color(0xFFB9B29D),
                                size: 16,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        height: 128,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFF544D3B)),
                        ),
                        child: Stack(
                          children: [
                            // Map Preview
                            Container(
                              decoration: BoxDecoration(
                                color: Colors.grey[800],
                                borderRadius: BorderRadius.circular(12),
                                image: _shopLocation != null && !_mapImageError
                                    ? DecorationImage(
                                        image: NetworkImage(
                                          _getMapTileUrl(_shopLocation!, 14),
                                        ),
                                        fit: BoxFit.cover,
                                        onError: (error, stackTrace) {
                                          setState(() {
                                            _mapImageError = true;
                                          });
                                        },
                                      )
                                    : null,
                              ),
                              child: _shopLocation == null
                                  ? const Center(
                                      child: Text(
                                        'خريطة الموقع',
                                        style: TextStyle(color: Colors.white),
                                      ),
                                    )
                                  : _mapImageError
                                  ? const Center(
                                      child: Text(
                                        'عرض صورة توضيحية للموقع\nتم تحديد الإحداثيات بنجاح',
                                        textAlign: TextAlign.center,
                                        style: TextStyle(color: Colors.white),
                                      ),
                                    )
                                  : null,
                            ),
                            // Location Pin
                            Positioned(
                              top: 0,
                              left: 0,
                              right: 0,
                              bottom: 0,
                              child: Center(
                                child: Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: const Color(
                                      0xFFECB613,
                                    ).withValues(alpha: 0.2),
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      color: const Color(
                                        0xFFECB613,
                                      ).withValues(alpha: 0.4),
                                    ),
                                  ),
                                  child: Icon(
                                    Icons.location_on,
                                    color: const Color(0xFFECB613),
                                    size: 24,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // Document Upload
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '   صورة أو شعار المحل ',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Cairo',
                        ),
                      ),
                      const SizedBox(height: 8),
                      GestureDetector(
                        onTap: () async {
                          if (_documentPaths.isNotEmpty) {
                            // إذا كانت هناك صورة مرفوعة مسبقًا، احذفها أولاً
                            setState(() {
                              _documentPaths.clear();
                            });
                          }

                          if (!mounted) return;
                          final scaffoldMessenger = ScaffoldMessenger.of(
                            context,
                          );

                          try {
                            final XFile? pickedFile = await _imagePicker
                                .pickImage(
                                  source: ImageSource.gallery,
                                  maxWidth: 1200,
                                  maxHeight: 1200,
                                  imageQuality: 85,
                                );

                            if (pickedFile != null) {
                              setState(() {
                                _documentPaths.add(pickedFile.path);
                              });

                              scaffoldMessenger.showSnackBar(
                                const SnackBar(
                                  content: Text('تم إضافة المستند بنجاح'),
                                ),
                              );
                            }
                          } catch (e) {
                            scaffoldMessenger.showSnackBar(
                              SnackBar(
                                content: Text(
                                  'حدث خطأ أثناء تحميل المستند: $e',
                                ),
                              ),
                            );
                          }
                        },
                        child: Container(
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: const Color(
                              0xFF27241C,
                            ).withValues(alpha: 0.3),
                            borderRadius: BorderRadius.circular(12),
                            border: Border(
                              top: BorderSide(
                                color: const Color(0xFF544D3B),
                                style: BorderStyle.solid,
                              ),
                              bottom: BorderSide(
                                color: const Color(0xFF544D3B),
                                style: BorderStyle.solid,
                              ),
                              left: BorderSide(
                                color: const Color(0xFF544D3B),
                                style: BorderStyle.solid,
                              ),
                              right: BorderSide(
                                color: const Color(0xFF544D3B),
                                style: BorderStyle.solid,
                              ),
                            ),
                          ),
                          child: _documentPaths.isNotEmpty
                              ? SizedBox(
                                  width: double.infinity,
                                  height:
                                      200, // Fixed height for the image preview
                                  child: Stack(
                                    children: [
                                      // Image preview
                                      Center(
                                        child: PlatformImage(
                                          imagePath: _documentPaths.first,
                                          width: double.infinity,
                                          height: double.infinity,
                                          fit: BoxFit.cover,
                                          errorWidget: const Center(
                                            child: Icon(
                                              Icons.image,
                                              color: Colors.grey,
                                              size: 32,
                                            ),
                                          ),
                                        ),
                                      ),
                                      // Delete button
                                      Positioned(
                                        top: 4,
                                        right: 4,
                                        child: GestureDetector(
                                          onTap: () {
                                            setState(() {
                                              _documentPaths.clear();
                                            });
                                          },
                                          child: Container(
                                            width: 20,
                                            height: 20,
                                            decoration: BoxDecoration(
                                              color: Colors.black.withValues(
                                                alpha: 0.6,
                                              ),
                                              shape: BoxShape.circle,
                                            ),
                                            child: const Icon(
                                              Icons.close,
                                              color: Colors.white,
                                              size: 14,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                )
                              : Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      width: 56,
                                      height: 56,
                                      decoration: BoxDecoration(
                                        color: const Color(
                                          0xFFECB613,
                                        ).withValues(alpha: 0.1),
                                        borderRadius: BorderRadius.circular(28),
                                        border: Border.all(
                                          color: const Color(
                                            0xFFECB613,
                                          ).withValues(alpha: 0.4),
                                        ),
                                      ),
                                      child: const Icon(
                                        Icons.cloud_upload,
                                        color: Color(0xFFECB613),
                                        size: 32,
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    Text(
                                      'اضغط هنا للرفع',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        fontFamily: 'Cairo',
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'PNG, JPG (حد أقصى 5MB)',
                                      style: TextStyle(
                                        color: const Color(0xFFB9B29D),
                                        fontSize: 12,
                                        fontFamily: 'Cairo',
                                      ),
                                    ),
                                  ],
                                ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Bottom Action Button
            Align(
              alignment: Alignment.bottomCenter,
              child: Container(
                padding: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      const Color(0xFF181611).withValues(alpha: 0.8),
                    ],
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: SizedBox(
                    height: 56,
                    child: ElevatedButton(
                      onPressed: () async {
                        if (_formKey.currentState!.validate()) {
                          if (_shopLocation == null) {
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'يرجى تحديد موقع المحل على الخريطة',
                                  ),
                                ),
                              );
                            }
                            return;
                          }

                          // Register barber and navigate to verification
                          final authProvider = Provider.of<AuthProvider>(
                            context,
                            listen: false,
                          );
                          // Save shop data
                          authProvider.setShopName(_shopNameController.text);

                          // Pass the local logo path if picked
                          String? localLogoPath;
                          if (_documentPaths.isNotEmpty) {
                            localLogoPath = _documentPaths.first;
                            authProvider.setShopLogoUrl(localLogoPath);
                          }

                          // Save shop location if selected
                          if (_shopLocation != null) {
                            authProvider.setShopLocation(_shopLocation);
                          }

                          // Save shop type
                          authProvider.setShopType(_shopType);

                          if (!mounted) return;
                          final scaffoldMessenger = ScaffoldMessenger.of(
                            context,
                          );
                          final navigator = Navigator.of(context);

                          try {
                            final success = await authProvider.registerBarber(
                              name: _ownerNameController.text,
                              email: _emailController.text,
                              phone: _phoneController.text,
                              password: _passwordController.text,
                              verificationMethod: _useEmailAuth
                                  ? 'email'
                                  : 'phone',
                              shopName: _shopNameController.text,
                              shopType: _shopType,
                              logoPath: localLogoPath,
                            );

                            if (success) {
                              if (authProvider.isVerified) {
                                navigator.pushReplacementNamed(
                                  '/barber_management',
                                );
                              } else {
                                navigator.pushReplacementNamed(
                                  '/account_verification',
                                );
                              }
                            } else {
                              scaffoldMessenger.showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'فشل التسجيل، يرجى المحاولة مرة أخرى',
                                  ),
                                ),
                              );
                            }
                          } catch (e) {
                            String errorMsg = 'حدث خطأ أثناء التسجيل';
                            if (e.toString().contains(
                              'email rate limit exceeded',
                            )) {
                              errorMsg =
                                  'تم تجاوز حد إرسال الرسائل. يرجى الانتظار قليلاً.';
                            } else if (e.toString().contains(
                              'already registered',
                            )) {
                              errorMsg = 'هذا الحساب مسجل مسبقاً.';
                            }

                            bool isKnownError =
                                e.toString().contains(
                                  'email rate limit exceeded',
                                ) ||
                                e.toString().contains('already registered');

                            scaffoldMessenger.showSnackBar(
                              SnackBar(
                                content: Text(
                                  isKnownError
                                      ? errorMsg
                                      : 'REGISTRATION_ERROR: $e',
                                ),
                              ),
                            );
                          }
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFECB613),
                        foregroundColor: const Color(0xFF181611),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 4,
                        shadowColor: const Color(
                          0xFFECB613,
                        ).withValues(alpha: 0.2),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            ' تسجيل',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'Cairo',
                            ),
                          ),
                          const SizedBox(width: 8),
                          Icon(Icons.app_registration, size: 24),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputField({
    required TextEditingController controller,
    String? label,
    String? placeholder,
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
    IconData? prefixIcon,
    bool showLabel = true,
    bool isRTL = true,
    bool obscureText = false,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showLabel && label != null)
          Text(
            label,
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
              fontFamily: 'Cairo',
            ),
          ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFF27241C),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFF544D3B)),
          ),
          child: TextFormField(
            controller: controller,
            keyboardType: keyboardType,
            inputFormatters: inputFormatters,
            obscureText: obscureText,
            textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontFamily: 'Cairo',
            ),
            decoration: InputDecoration(
              hintText: placeholder,
              hintStyle: TextStyle(
                color: const Color(0xFFB9B29D),
                fontSize: 16,
                fontFamily: 'Cairo',
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 16,
              ),
              border: InputBorder.none,
              prefixIcon: prefixIcon != null
                  ? Icon(prefixIcon, color: const Color(0xFFECB613), size: 24)
                  : null,
              prefixIconConstraints: const BoxConstraints(
                minWidth: 40,
                minHeight: 40,
              ),
            ),
            validator: validator,
          ),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _shopNameController.dispose();
    _ownerNameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _commercialRegController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }
}
