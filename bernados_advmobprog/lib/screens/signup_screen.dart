import 'package:flutter/material.dart';
import '../services/user_service.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

//This is the state class for the SignupScreen widget. It manages the state of the sign-up form, including user input and form validation.
class _SignupScreenState extends State<SignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firstName = TextEditingController();
  final _lastName = TextEditingController();
  final _age = TextEditingController();
  final _contactNo = TextEditingController();
  final _username = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _loading = false;
  bool _obscurePassword = true;

  @override
  void dispose() {
    for (final controller in [_firstName, _lastName, _age, _contactNo, _username, _email, _password]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _createAccount() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      final service = UserService();
      
      // This creates a Firebase Auth user
      final credential = await service.createAccount(
        email: _email.text.trim(),
        password: _password.text,
      );
      
      await credential.user?.updateDisplayName(_username.text.trim());
      await service.updateUsername(username: _username.text.trim());
      
      // This saves detailed profile info to SharedPreferences (isolated by user ID)
      await service.saveProfileDetails(
        firstName: _firstName.text.trim(),
        lastName: _lastName.text.trim(),
        age: int.parse(_age.text.trim()),
        contactNo: _contactNo.text.trim(),
      );

      if (!mounted) return;
      Navigator.pushNamedAndRemoveUntil(context, '/signin', (route) => false);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Account creation failed: $error')),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  String? _required(String? value, String label) {
    return value == null || value.trim().isEmpty ? 'Enter $label' : null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create account')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            _field(_firstName, 'First name', validator: (value) => _required(value, 'first name')),
            _field(_lastName, 'Last name', validator: (value) => _required(value, 'last name')),
            _field(_age, 'Age', keyboardType: TextInputType.number, validator: (value) {
              final age = int.tryParse(value?.trim() ?? '');
              return age == null || age < 13 ? 'Enter a valid age (13+)' : null;
            }),
            _field(_contactNo, 'Contact number', keyboardType: TextInputType.phone, validator: (value) => _required(value, 'contact number')),
            _field(_username, 'Username', validator: (value) => _required(value, 'username')),
            _field(_email, 'Email address', keyboardType: TextInputType.emailAddress, validator: (value) {
              if (value == null || value.trim().isEmpty) return 'Enter email address';
              return RegExp(r'^[^@]+@[^@]+\.[^@]+$').hasMatch(value.trim()) ? null : 'Enter a valid email';
            }),
            _field(_password, 'Password', obscureText: _obscurePassword, validator: (value) {
              if (value == null || value.length < 6) return 'Use at least 6 characters';
              if (!RegExp(r'[A-Z]').hasMatch(value) || !RegExp(r'[0-9]').hasMatch(value)) {
                return 'Use an uppercase letter and a number';
              }
              return null;
            }, suffixIcon: IconButton(
              icon: Icon(_obscurePassword ? Icons.visibility : Icons.visibility_off),
              onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
            )),
            const SizedBox(height: 16),
            SizedBox(
              height: 52,
              child: ElevatedButton(
                onPressed: _loading ? null : _createAccount,
                child: _loading ? const CircularProgressIndicator() : const Text('Create account'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _field(
    TextEditingController controller,
    String label, {
    TextInputType? keyboardType,
    bool obscureText = false,
    String? Function(String?)? validator,
    Widget? suffixIcon,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        obscureText: obscureText,
        validator: validator,
        decoration: InputDecoration(labelText: label, border: const OutlineInputBorder(), suffixIcon: suffixIcon),
      ),
    );
  }
}