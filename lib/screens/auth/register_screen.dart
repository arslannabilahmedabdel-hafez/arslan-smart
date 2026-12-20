import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../../theme/app_colors.dart';
import '../../utils/app_utils.dart';
import '../../widgets/app_logo.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/primary_button.dart';
import '../customer/customer_shell.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmController = TextEditingController();
  bool _accepted = false;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (!_accepted) {
      AppUtils.showSnack(context, 'يجب الموافقة على الشروط والأحكام', isError: true);
      return;
    }

    final AuthProvider auth = context.read<AuthProvider>();
    final bool success = await auth.signUp(
      email: _emailController.text,
      password: _passwordController.text,
      fullName: _nameController.text,
      phone: _phoneController.text,
      address: _addressController.text,
    );

    if (!mounted) return;

    if (success) {
      AppUtils.showSnack(context, 'تم إنشاء الحساب بنجاح');
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute<void>(builder: (_) => const CustomerShell()),
        (Route<dynamic> route) => false,
      );
    } else {
      AppUtils.showSnack(
        context,
        auth.error ?? 'تعذر إنشاء الحساب',
        isError: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final AuthProvider auth = context.watch<AuthProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('إنشاء حساب جديد')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                const Center(child: AppLogo(size: 82)),
                const SizedBox(height: 18),
                Text(
                  'انضم إلينا واستمتع بتجربة تسوق ذكية',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: 24),
                AppTextField(
                  controller: _nameController,
                  label: 'الاسم الكامل',
                  icon: Icons.person_outline_rounded,
                  validator: (String? value) =>
                      Validators.requiredField(value, label: 'الاسم'),
                ),
                AppTextField(
                  controller: _phoneController,
                  label: 'رقم الجوال',
                  icon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone,
                  validator: Validators.phone,
                ),
                AppTextField(
                  controller: _addressController,
                  label: 'العنوان (اختياري)',
                  icon: Icons.location_on_outlined,
                  maxLines: 1,
                ),
                AppTextField(
                  controller: _emailController,
                  label: 'البريد الإلكتروني',
                  icon: Icons.alternate_email_rounded,
                  keyboardType: TextInputType.emailAddress,
                  validator: Validators.email,
                ),
                AppTextField(
                  controller: _passwordController,
                  label: 'كلمة المرور',
                  icon: Icons.lock_outline_rounded,
                  obscure: true,
                  validator: Validators.password,
                ),
                AppTextField(
                  controller: _confirmController,
                  label: 'تأكيد كلمة المرور',
                  icon: Icons.lock_reset_rounded,
                  obscure: true,
                  textInputAction: TextInputAction.done,
                  validator: (String? value) =>
                      Validators.confirmPassword(value, _passwordController.text),
                  onSubmitted: (_) => _submit(),
                ),
                const SizedBox(height: 4),
                CheckboxListTile(
                  value: _accepted,
                  onChanged: (bool? value) =>
                      setState(() => _accepted = value ?? false),
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  activeColor: AppColors.electricBlue,
                  title: Text(
                    'أوافق على الشروط والأحكام وسياسة الخصوصية',
                    style: theme.textTheme.bodySmall,
                  ),
                ),
                const SizedBox(height: 10),
                PrimaryButton(
                  text: 'إنشاء الحساب',
                  icon: Icons.person_add_alt_1_rounded,
                  isLoading: auth.isLoading,
                  onPressed: _submit,
                ),
                const SizedBox(height: 14),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('لديك حساب بالفعل؟ تسجيل الدخول'),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
