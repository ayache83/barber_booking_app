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

class ClientRegistrationScreen extends StatefulWidget {
  const ClientRegistrationScreen({super.key});

  @override
  State<ClientRegistrationScreen> createState() =>
      _ClientRegistrationScreenState();
}

class _ClientRegistrationScreenState extends State<ClientRegistrationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  final ImagePicker _imagePicker = ImagePicker();
  String? _profileImagePath;
  String _gender = 'male'; // male, female
  bool _useEmailAuth = true;
  LatLng? _clientLocation;
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final XFile? image = await _imagePicker.pickImage(
      source: ImageSource.gallery,
    );
    if (image != null) {
      setState(() {
        _profileImagePath = image.path;
      });
    }
  }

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
        leading: IconButton(
          icon: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFF28728A),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.arrow_back_ios,
              color: Colors.white,
              size: 20,
            ),
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'إنشاء حساب عميل',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontFamily: 'Cairo',
          ),
        ),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFF28728A)),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Profile Image Picker
                    Center(
                      child: Stack(
                        children: [
                          CircleAvatar(
                            radius: 60,
                            backgroundColor: const Color(0xFF27241C),
                            backgroundImage: _profileImagePath != null
                                ? (kIsWeb
                                      ? NetworkImage(_profileImagePath!)
                                            as ImageProvider
                                      : FileImage(File(_profileImagePath!))
                                            as ImageProvider)
                                : null,
                            child: _profileImagePath == null
                                ? const Icon(
                                    Icons.person,
                                    size: 60,
                                    color: Color(0xFF544D3B),
                                  )
                                : null,
                          ),
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: GestureDetector(
                              onTap: _pickImage,
                              child: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: const BoxDecoration(
                                  color: Color(0xFF28728A),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.camera_alt,
                                  color: Colors.white,
                                  size: 20,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 30),

                    // Name Field
                    _buildInputField(
                      controller: _nameController,
                      label: 'الاسم الكامل',
                      placeholder: 'أدخل اسمك الكامل',
                      icon: Icons.person_outline,
                      validator: (v) => v!.isEmpty ? 'يرجى إدخال الاسم' : null,
                    ),
                    const SizedBox(height: 16),

                    // Gender Selection
                    const Text(
                      'الجنس',
                      style: TextStyle(
                        color: Colors.white,
                        fontFamily: 'Cairo',
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: _buildSelectionTile(
                            title: 'ذكر',
                            isSelected: _gender == 'male',
                            icon: Icons.male,
                            onTap: () => setState(() => _gender = 'male'),
                            isLeft: false,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildSelectionTile(
                            title: 'أنثى',
                            isSelected: _gender == 'female',
                            icon: Icons.female,
                            onTap: () => setState(() => _gender = 'female'),
                            isLeft: true,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Auth Method Selection
                    const Text(
                      'طريقة المصادقة المفضل',
                      style: TextStyle(
                        color: Colors.white,
                        fontFamily: 'Cairo',
                        fontWeight: FontWeight.bold,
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
                            child: _buildAuthTab(
                              'البريد الإلكتروني',
                              _useEmailAuth,
                              true,
                              () => setState(() => _useEmailAuth = true),
                            ),
                          ),
                          Expanded(
                            child: _buildAuthTab(
                              'رقم الهاتف',
                              !_useEmailAuth,
                              false,
                              () => setState(() => _useEmailAuth = false),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Email Field
                    _buildInputField(
                      controller: _emailController,
                      label: _useEmailAuth
                          ? 'البريد الإلكتروني'
                          : 'البريد الإلكتروني (اختياري)',
                      placeholder: 'example@email.com',
                      icon: Icons.email_outlined,
                      keyboardType: TextInputType.emailAddress,
                      isRTL: false,
                      validator: (v) {
                        if (_useEmailAuth && (v == null || v.isEmpty)) {
                          return 'يرجى إدخال البريد';
                        }
                        if (v!.isNotEmpty && !v.contains('@')) {
                          return 'بريد غير صالح';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // Phone Field
                    _buildInputField(
                      controller: _phoneController,
                      label: 'رقم الهاتف',
                      placeholder: '06XXXXXXXX',
                      icon: Icons.phone_android,
                      keyboardType: TextInputType.phone,
                      isRTL: false,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      validator: (v) {
                        if (!_useEmailAuth && (v == null || v.isEmpty)) {
                          return 'يرجى إدخال الرقم';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // Password
                    _buildInputField(
                      controller: _passwordController,
                      label: 'كلمة المرور',
                      placeholder: '••••••••',
                      icon: Icons.lock_outline,
                      obscureText: true,
                      validator: (v) =>
                          v!.length < 6 ? 'كلمة المرور قصيرة جداً' : null,
                    ),
                    const SizedBox(height: 16),

                    // Confirm Password
                    _buildInputField(
                      controller: _confirmPasswordController,
                      label: 'تأكيد كلمة المرور',
                      placeholder: '••••••••',
                      icon: Icons.lock_clock_outlined,
                      obscureText: true,
                      validator: (v) {
                        if (v != _passwordController.text) {
                          return 'كلمات المرور غير متطابقة';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // Location
                    const Text(
                      'موقعك الحالي',
                      style: TextStyle(
                        color: Colors.white,
                        fontFamily: 'Cairo',
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    GestureDetector(
                      onTap: () async {
                        final result = await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => LocationPickerScreen(
                              initialLocation: _clientLocation,
                            ),
                          ),
                        );
                        if (result != null) {
                          setState(() => _clientLocation = result);
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF27241C),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFF544D3B)),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.location_on,
                              color: Color(0xFFECB613),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                _clientLocation == null
                                    ? 'حدد موقعك على الخريطة'
                                    : 'تم تحديد الموقع بنجاح',
                                style: TextStyle(
                                  color: _clientLocation == null
                                      ? const Color(0xFFB9B29D)
                                      : Colors.green,
                                  fontFamily: 'Cairo',
                                ),
                              ),
                            ),
                            const Icon(Icons.chevron_right, color: Colors.grey),
                          ],
                        ),
                      ),
                    ),
                    if (_clientLocation != null)
                      Container(
                        height: 100,
                        margin: const EdgeInsets.only(top: 10),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          image: DecorationImage(
                            image: NetworkImage(
                              _getMapTileUrl(_clientLocation!, 15),
                            ),
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),

                    const SizedBox(height: 40),

                    // Register Button
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton(
                        onPressed: _handleRegistration,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF28728A),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          'إنشاء الحساب',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Cairo',
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required String label,
    required String placeholder,
    required IconData icon,
    bool obscureText = false,
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
    String? Function(String?)? validator,
    bool isRTL = true,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontFamily: 'Cairo',
            fontWeight: FontWeight.bold,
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
            obscureText: obscureText,
            keyboardType: keyboardType,
            inputFormatters: inputFormatters,
            validator: validator,
            textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
            style: const TextStyle(color: Colors.white, fontFamily: 'Cairo'),
            decoration: InputDecoration(
              hintText: placeholder,
              hintStyle: const TextStyle(
                color: Color(0xFFB9B29D),
                fontSize: 14,
              ),
              prefixIcon: Icon(icon, color: const Color(0xFF28728A)),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSelectionTile({
    required String title,
    required bool isSelected,
    required IconData icon,
    required VoidCallback onTap,
    required bool isLeft,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF28728A) : const Color(0xFF27241C),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected
                ? const Color(0xFF28728A)
                : const Color(0xFF544D3B),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 20),
            const SizedBox(width: 8),
            Text(
              title,
              style: const TextStyle(color: Colors.white, fontFamily: 'Cairo'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAuthTab(
    String title,
    bool isSelected,
    bool isRight,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF28728A) : Colors.transparent,
          borderRadius: BorderRadius.horizontal(
            right: isRight ? const Radius.circular(12) : Radius.zero,
            left: !isRight ? const Radius.circular(12) : Radius.zero,
          ),
        ),
        child: Text(
          title,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.white,
            fontFamily: 'Cairo',
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  Future<void> _handleRegistration() async {
    if (!_formKey.currentState!.validate()) return;
    if (_clientLocation == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'يرجى تحديد موقعك على الخريطة للمتابعة',
            style: TextStyle(fontFamily: 'Cairo'),
          ),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);

      final success = await authProvider.registerClient(
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
        phone: _phoneController.text.trim(),
        password: _passwordController.text,
        gender: _gender,
        verificationMethod: _useEmailAuth ? 'email' : 'phone',
        location: _clientLocation!,
        profileImagePath: _profileImagePath,
      );

      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            backgroundColor: Colors.green,
            content: Text(
              'تم إنشاء الحساب بنجاح! يرجى التحقق من بريدك أو هاتفك.',
              style: TextStyle(fontFamily: 'Cairo'),
            ),
          ),
        );

        // Navigate based on verification status or to verification screen
        if (authProvider.isVerified) {
          Navigator.pushNamedAndRemoveUntil(
            context,
            '/client_home',
            (route) => false,
          );
        } else {
          Navigator.pushNamed(context, '/account_verification');
        }
      }
    } catch (e) {
      if (mounted) {
        String errorMessage = 'حدث خطأ أثناء التسجيل، يرجى المحاولة لاحقاً';
        if (e.toString().contains('already exists')) {
          errorMessage = 'هذا الحساب موجود بالفعل';
        }

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Colors.red,
            content: Text(
              errorMessage,
              style: const TextStyle(fontFamily: 'Cairo'),
            ),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }
}
