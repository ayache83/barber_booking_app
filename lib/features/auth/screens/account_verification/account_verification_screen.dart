import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/providers/auth_provider.dart';

class AccountVerificationScreen extends StatefulWidget {
  const AccountVerificationScreen({super.key});

  @override
  State<AccountVerificationScreen> createState() =>
      _AccountVerificationScreenState();
}

class _AccountVerificationScreenState extends State<AccountVerificationScreen> {
  final _verificationCodeController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _verificationCodeController.dispose();
    super.dispose();
  }

  String _getVerificationMethodText() {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final verificationMethod = authProvider.verificationMethod;

    if (verificationMethod == 'email') {
      return 'بريدك الإلكتروني';
    } else if (verificationMethod == 'phone') {
      return 'رقم جوالك';
    } else {
      return 'طريقتك المختارة';
    }
  }

  String _getVerificationDestination() {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final currentUser = authProvider.currentUser;

    if (currentUser != null) {
      if (currentUser.email.isNotEmpty) {
        return currentUser.email;
      } else {
        return currentUser.phone;
      }
    }
    return '';
  }

  Future<void> _checkVerificationStatus() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      await authProvider.fetchCurrentUser();

      if (authProvider.isVerified) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('تم التحقق من حسابك بنجاح')),
          );
          if (authProvider.currentUser?.role == 'barber') {
            Navigator.pushReplacementNamed(context, '/barber_management');
          } else {
            Navigator.pushReplacementNamed(context, '/client_home');
          }
        }
      } else {
        if (_verificationCodeController.text.isNotEmpty) {
          await _verifyWithCode();
        } else {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                  'لم يتم التحقق بعد. يرجى الضغط على الرابط أو إدخال الرمز.',
                ),
              ),
            );
          }
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('حدث خطأ أثناء التحقق: $e')));
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _verifyWithCode() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final enteredCode = _verificationCodeController.text.trim();
    if (enteredCode.isNotEmpty) {
      final success = await authProvider.verifyOTP(
        enteredCode,
        authProvider.verificationMethod ?? 'email',
      );
      if (success) {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('تم التحقق بنجاح')));
          if (authProvider.currentUser?.role == 'barber') {
            Navigator.pushReplacementNamed(context, '/barber_management');
          } else {
            Navigator.pushReplacementNamed(context, '/client_home');
          }
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('رمز التحقق غير صحيح أو انتهت صلاحيته'),
            ),
          );
        }
      }
    }
  }

  Future<void> _resendCode() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      await authProvider.resendVerificationCode();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تم إعادة إرسال رابط/رمز التحقق')),
        );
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

  @override
  Widget build(BuildContext context) {
    final isEmail = _getVerificationMethodText().contains('البريد');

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

          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  const SizedBox(height: 60),
                  // Icon
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: const Color(0xFF28728A).withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: const Color(0xFF28728A).withValues(alpha: 0.3),
                      ),
                    ),
                    child: Icon(
                      isEmail ? Icons.mark_email_read : Icons.sms,
                      size: 64,
                      color: const Color(0xFF28728A),
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'تأكيد الحساب',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Cairo',
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'تم إرسال رمز التحقق إلى ${_getVerificationMethodText()}',
                    style: const TextStyle(
                      color: Color(0xFFB9B29D),
                      fontSize: 16,
                      fontFamily: 'Cairo',
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _getVerificationDestination(),
                    style: const TextStyle(
                      color: Color(0xFFECB613),
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Cairo',
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 48),

                  if (isEmail) _buildEmailInstructions() else _buildOTPField(),

                  const SizedBox(height: 32),

                  // Action Button
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _checkVerificationStatus,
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
                          : Text(
                              isEmail ? 'تأكيد التحقق' : 'تأكيد الرمز',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                fontFamily: 'Cairo',
                              ),
                            ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Resend
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        'لم يصلك الرمز؟',
                        style: TextStyle(
                          color: Color(0xFFB9B29D),
                          fontFamily: 'Cairo',
                        ),
                      ),
                      TextButton(
                        onPressed: _isLoading ? null : _resendCode,
                        child: const Text(
                          'إعادة إرسال',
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
        ],
      ),
    );
  }

  Widget _buildEmailInstructions() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF27241C),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF544D3B)),
      ),
      child: const Column(
        children: [
          Icon(Icons.info_outline, color: Color(0xFF28728A), size: 32),
          SizedBox(height: 16),
          Text(
            'يرجى الضغط على رابط التأكيد في الرسالة المرسلة إليك.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.bold,
              fontFamily: 'Cairo',
            ),
          ),
          SizedBox(height: 12),
          Text(
            'بعد الضغط على الرابط في بريدك، عُد إلى هنا واضغط على زر التأكيد بالأسفل.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Color(0xFFB9B29D),
              fontSize: 13,
              fontFamily: 'Cairo',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOTPField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'رمز التحقق',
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
            controller: _verificationCodeController,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              letterSpacing: 8,
              fontWeight: FontWeight.bold,
            ),
            keyboardType: TextInputType.number,
            maxLength: 6,
            decoration: const InputDecoration(
              hintText: '000000',
              hintStyle: TextStyle(color: Color(0xFF544D3B)),
              counterText: '',
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(vertical: 16),
            ),
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'أدخل الرمز المكون من 6 أرقام المرسل عبر SMS',
          style: TextStyle(
            color: Color(0xFFB9B29D),
            fontSize: 12,
            fontFamily: 'Cairo',
          ),
        ),
      ],
    );
  }
}
