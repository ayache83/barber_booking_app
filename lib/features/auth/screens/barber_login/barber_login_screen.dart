import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/providers/auth_provider.dart';

class BarberLoginScreen extends StatefulWidget {
  const BarberLoginScreen({super.key});

  @override
  State<BarberLoginScreen> createState() => _BarberLoginScreenState();
}

class _BarberLoginScreenState extends State<BarberLoginScreen> {
  final _emailOrPhoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  bool _useEmailAuth = true;

  @override
  void dispose() {
    _emailOrPhoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);

      final success = await authProvider.loginBarber(
        emailOrPhone: _emailOrPhoneController.text.trim(),
        password: _passwordController.text,
      );

      if (success) {
        if (mounted) {
          if (authProvider.currentUser?.role == 'barber') {
            Navigator.pushReplacementNamed(context, '/barber_management');
          } else {
            Navigator.pushReplacementNamed(context, '/client_home');
          }
        }
      } else {
        final user = authProvider.currentUser;
        if (user != null && !user.isVerified) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('يرجى التحقق من حسابك أولاً')),
            );
            Navigator.pushReplacementNamed(context, '/account_verification');
          }
        } else {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('معلومات تسجيل الدخول غير صحيحة')),
            );
          }
        }
      }
    } catch (e) {
      String errorMsg = 'حدث خطأ أثناء تسجيل الدخول';
      if (e.toString().contains('Invalid login credentials')) {
        errorMsg = 'المعلومات المدخلة غير صحيحة';
      } else if (e.toString().contains('Email not confirmed')) {
        errorMsg = 'يرجى تأكيد بريدك الإلكتروني أولاً';
      }

      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(errorMsg)));
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF181611),
      body: Stack(
        children: [
          // Background Image with Gradient
          Positioned.fill(
            child: Image.asset(
              'images/barber_background.jpg',
              fit: BoxFit.cover,
            ),
          ),
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.4),
                    const Color(0xFF181611).withValues(alpha: 0.95),
                    const Color(0xFF181611),
                  ],
                ),
              ),
            ),
          ),

          // Content
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    const SizedBox(height: 60),
                    // Logo/Icon
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: const Color(0xFFECB613).withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: const Color(0xFFECB613).withValues(alpha: 0.3),
                        ),
                      ),
                      child: const Icon(
                        Icons.storefront,
                        size: 64,
                        color: Color(0xFFECB613),
                      ),
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'مرحباً بك مجدداً',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Cairo',
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'سجل دخولك لإدارة صالونك ومواعيدك',
                      style: TextStyle(
                        color: Color(0xFFB9B29D),
                        fontSize: 16,
                        fontFamily: 'Cairo',
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 48),

                    // Auth Method Toggle
                    Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFF27241C),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFF544D3B)),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: _buildToggleButton(
                              label: 'البريد الإلكتروني',
                              isActive: _useEmailAuth,
                              onTap: () => setState(() => _useEmailAuth = true),
                              isRight: true,
                            ),
                          ),
                          Expanded(
                            child: _buildToggleButton(
                              label: 'رقم الجوال',
                              isActive: !_useEmailAuth,
                              onTap: () =>
                                  setState(() => _useEmailAuth = false),
                              isRight: false,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Email/Phone Input
                    _buildInputField(
                      controller: _emailOrPhoneController,
                      label: _useEmailAuth ? 'البريد الإلكتروني' : 'رقم الجوال',
                      placeholder: _useEmailAuth
                          ? 'example@email.com'
                          : '05XXXXXXXX',
                      prefixIcon: _useEmailAuth
                          ? Icons.email
                          : Icons.phone_iphone,
                      keyboardType: _useEmailAuth
                          ? TextInputType.emailAddress
                          : TextInputType.phone,
                      isRTL: false,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return _useEmailAuth
                              ? 'يرجى إدخال البريد الإلكتروني'
                              : 'يرجى إدخال رقم الجوال';
                        }
                        if (_useEmailAuth && !value.contains('@')) {
                          return 'يرجى إدخال بريد إلكتروني صحيح';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // Password Input
                    _buildInputField(
                      controller: _passwordController,
                      label: 'كلمة المرور',
                      placeholder: 'أدخل كلمة المرور',
                      prefixIcon: Icons.lock,
                      obscureText: true,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'يرجى إدخال كلمة المرور';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 32),

                    // Login Button
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _login,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFECB613),
                          foregroundColor: const Color(0xFF181611),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: _isLoading
                            ? const CircularProgressIndicator(
                                color: Color(0xFF181611),
                              )
                            : const Text(
                                'تسجيل الدخول',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  fontFamily: 'Cairo',
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Footer Links
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          'ليس لديك حساب؟',
                          style: TextStyle(
                            color: Color(0xFFB9B29D),
                            fontFamily: 'Cairo',
                          ),
                        ),
                        TextButton(
                          onPressed: () => Navigator.pushReplacementNamed(
                            context,
                            '/barber_registration',
                          ),
                          child: const Text(
                            'إنشاء حساب جديد',
                            style: TextStyle(
                              color: Color(0xFFECB613),
                              fontWeight: FontWeight.bold,
                              fontFamily: 'Cairo',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Back Button
          Positioned(
            top: 40,
            right: 16,
            child: IconButton(
              icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
              onPressed: () => Navigator.pop(context),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildToggleButton({
    required String label,
    required bool isActive,
    required VoidCallback onTap,
    required bool isRight,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isActive ? const Color(0xFF28728A) : Colors.transparent,
          borderRadius: BorderRadius.only(
            topRight: Radius.circular(isRight ? 12 : 0),
            bottomRight: Radius.circular(isRight ? 12 : 0),
            topLeft: Radius.circular(!isRight ? 12 : 0),
            bottomLeft: Radius.circular(!isRight ? 12 : 0),
          ),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.white,
            fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
            fontFamily: 'Cairo',
          ),
        ),
      ),
    );
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required String label,
    required String placeholder,
    required IconData prefixIcon,
    bool obscureText = false,
    TextInputType? keyboardType,
    bool isRTL = true,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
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
            obscureText: obscureText,
            keyboardType: keyboardType,
            textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontFamily: 'Cairo',
            ),
            decoration: InputDecoration(
              hintText: placeholder,
              hintStyle: const TextStyle(
                color: Color(0xFFB9B29D),
                fontSize: 16,
                fontFamily: 'Cairo',
              ),
              prefixIcon: Icon(
                prefixIcon,
                color: const Color(0xFFECB613),
                size: 24,
              ),
              contentPadding: const EdgeInsets.all(16),
              border: InputBorder.none,
            ),
            validator: validator,
          ),
        ),
      ],
    );
  }
}
