import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:doc_remind/controllers/auth_controller.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({Key? key}) : super(key: key);

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final authController = Get.find<AuthController>();

  late TextEditingController nameController;
  late TextEditingController emailController;
  late TextEditingController phoneController;

  String selectedBloodGroup = 'O+';
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  bool hasAccount = false;

  @override
  void initState() {
    super.initState();

    nameController = TextEditingController();
    emailController = TextEditingController();
    phoneController = TextEditingController();

    final userJson = authController.prefs.getString('currentUser');
    if (userJson != null) {
      hasAccount = true;
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 40),

              // Header
              Text(
                hasAccount ? 'Welcome Back!' : 'Create Account',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 8),

              Text(
                hasAccount
                    ? 'Login using your email or phone'
                    : 'Create your profile to get started',
                style: const TextStyle(color: Colors.grey),
              ),

              const SizedBox(height: 40),

              // 🔥 CREATE ACCOUNT FORM
              if (!hasAccount)
                Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      TextFormField(
                        controller: nameController,
                        decoration: const InputDecoration(
                          labelText: 'Full Name *',
                          prefixIcon: Icon(Icons.person),
                        ),
                        validator: (value) =>
                            value!.isEmpty ? 'Name required' : null,
                      ),
                      const SizedBox(height: 16),

                      TextFormField(
                        controller: emailController,
                        decoration: const InputDecoration(
                          labelText: 'Email',
                          prefixIcon: Icon(Icons.email),
                        ),
                      ),
                      const SizedBox(height: 16),

                      TextFormField(
                        controller: phoneController,
                        decoration: const InputDecoration(
                          labelText: 'Phone',
                          prefixIcon: Icon(Icons.phone),
                        ),
                      ),
                      const SizedBox(height: 16),

                      DropdownButtonFormField<String>(
                        value: selectedBloodGroup,
                        items: [
                          'O+',
                          'O-',
                          'A+',
                          'A-',
                          'B+',
                          'B-',
                          'AB+',
                          'AB-'
                        ]
                            .map((e) =>
                                DropdownMenuItem(value: e, child: Text(e)))
                            .toList(),
                        onChanged: (value) {
                          setState(() {
                            selectedBloodGroup = value!;
                          });
                        },
                        decoration: const InputDecoration(
                          labelText: 'Blood Group',
                          prefixIcon: Icon(Icons.bloodtype),
                        ),
                      ),
                    ],
                  ),
                ),

              // 🔥 LOGIN FORM (NEW ADD)
              if (hasAccount) ...[
                TextField(
                  controller: emailController,
                  decoration: const InputDecoration(
                    labelText: 'Email',
                    prefixIcon: Icon(Icons.email),
                  ),
                ),
                const SizedBox(height: 16),

                TextField(
                  controller: phoneController,
                  decoration: const InputDecoration(
                    labelText: 'Phone',
                    prefixIcon: Icon(Icons.phone),
                  ),
                ),
              ],

              const SizedBox(height: 30),

              // 🔥 BUTTON
              SizedBox(
                width: double.infinity,
                child: Obx(
                  () => ElevatedButton(
                    onPressed: authController.isLoading.value
                        ? null
                        : hasAccount
                            ? _login
                            : _createAccount,
                    child: authController.isLoading.value
                        ? const CircularProgressIndicator()
                        : Text(hasAccount ? 'Login' : 'Create Profile'),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // 🔥 SWITCH BUTTON
              Center(
                child: TextButton(
                  onPressed: () {
                    setState(() {
                      hasAccount = !hasAccount;
                    });
                  },
                  child: Text(
                    hasAccount
                        ? "Don't have account? Create"
                        : "Already have account? Login",
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // 🔥 CREATE ACCOUNT
  void _createAccount() async {
    if (_formKey.currentState!.validate()) {
      await authController.createUser(
        name: nameController.text.trim(),
        email: emailController.text.trim().isNotEmpty
            ? emailController.text.trim()
            : null,
        phone: phoneController.text.trim().isNotEmpty
            ? phoneController.text.trim()
            : null,
        bloodGroup: selectedBloodGroup,
      );
    }
  }

  // 🔥 LOGIN WITH VERIFY
  void _login() async {
    final email = emailController.text.trim();
    final phone = phoneController.text.trim();

    if (email.isEmpty && phone.isEmpty) {
      Get.snackbar('Error', 'Enter email or phone');
      return;
    }

    final savedUser = authController.user.value;

    if (savedUser != null &&
        (savedUser.email == email || savedUser.phone == phone)) {
      await authController.login();
    } else {
      Get.snackbar('Error', 'User not found');
    }
  }
}