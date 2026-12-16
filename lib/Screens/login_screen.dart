import 'add_children_screen.dart';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_theme.dart';

// 1. The widget itself is now Stateful. It only creates its State object.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState(); //we are creating state to mange the widegt which is _loginScreenstate
}

// 2. The State class holds the data that can change and builds the screen.
class _LoginScreenState extends State<LoginScreen> {
  bool isLogin = true; // true = "Log in" tab, false = "Sign up" tab
  bool hidePassword = true;
  final phoneController = TextEditingController();
  final passwordController = TextEditingController();

  String? phoneError; // null = no error, otherwise the message
  String? passwordError;

  // Flutter asks us to clean up controllers when the screen is closed
  @override
  void dispose() {
    phoneController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  void submit() {
    final phone = phoneController.text.trim();
    final password = passwordController.text;

    String? pErr;
    String? wErr;

    if (phone.isEmpty) {
      pErr = 'Enter your phone number';
    } else if (phone.length != 9) {
      pErr = 'Phone number must be 9 digits';
    } else if (!phone.startsWith('9') && !phone.startsWith('7')) {
      pErr = 'Phone number must start with 9 or 7';
    }

    if (password.isEmpty) {
      wErr = 'Enter your password';
    } else if (password.length < 6) {
      wErr = 'Password must be at least 6 characters';
    }

    setState(() {
      phoneError = pErr;
      passwordError = wErr;
    });

    if (pErr == null && wErr == null) {
      // everything is valid, the server call comes in a later step
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const AddChildrenScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 40),
              Container(
                width: 62,
                height: 62,
                decoration: BoxDecoration(
                  color: AppColors.green,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(
                  Icons.calendar_today_outlined,
                  color: Colors.white,
                  size: 28,
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Welcome back',
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Log in to see your child’s school calendar.',
                style: TextStyle(fontSize: 16, color: AppColors.textGrey),
              ),
              const SizedBox(height: 28),

              // ---- NEW: the toggle ----
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: const Color(0xFFE9ECF0),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _TabButton(
                        label: 'Log in',
                        selected: isLogin,
                        onTap: () => setState(() => isLogin = true),
                      ),
                    ),
                    Expanded(
                      child: _TabButton(
                        label: 'Sign up',
                        selected: !isLogin,
                        onTap: () => setState(() => isLogin = false),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28), //lebel above the field
              const Text(
                "Phone number",
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(height: 8),

              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: phoneError != null ? Colors.red : AppColors.border,
                  ),
                ),

                child: Row(
                  children: [
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 18),
                      child: Text(
                        "251",
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textDark,
                        ),
                      ),
                    ),
                    Container(
                      width: 1,
                      height: 56,
                      color: AppColors.border,
                    ), //for the thin vertical betwen the numbers
                    //the right part the users types the phone number
                    Expanded(
                      child: TextField(
                        controller: phoneController,
                        inputFormatters: [
                          FilteringTextInputFormatter
                              .digitsOnly, // allow 0-9 only
                          LengthLimitingTextInputFormatter(9), // max 9 digits
                        ],
                        keyboardType: TextInputType.phone,
                        style: TextStyle(fontSize: 17),
                        decoration: InputDecoration(
                          hintText: '9X XXX XXXX',
                          hintStyle: TextStyle(color: Color(0xFF9AA1A9)),
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(horizontal: 16),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (phoneError != null)
                Padding(
                  padding: const EdgeInsets.only(top: 6, left: 4),
                  child: Text(
                    phoneError!,
                    style: const TextStyle(color: Colors.red, fontSize: 13),
                  ),
                ),

              const SizedBox(height: 20),

              // Label row: "Password" on the left, "Forgot password?" on the right
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Password',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textDark,
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      // we will build "forgot password" later
                    },
                    child: const Text(
                      'Forgot password?',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.green,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              // The password field
              TextField(
                controller: passwordController,
                obscureText: hidePassword,
                style: const TextStyle(fontSize: 17),
                decoration: InputDecoration(
                  errorText: passwordError,
                  hintText: 'Your password',
                  hintStyle: const TextStyle(color: Color(0xFF9AA1A9)),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 18,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: AppColors.green),
                  ),
                  suffixIcon: IconButton(
                    icon: Icon(
                      hidePassword
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                    ),
                    onPressed: () {
                      setState(() => hidePassword = !hidePassword);
                    },
                  ),
                ),
              ),

              const SizedBox(height: 28),

              // The big green button
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.green,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  onPressed: submit,
                  // login action comes in a later step

                  child: const Text(
                    'Log in',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// 3. A small reusable widget for one tab. Put it at the bottom of the file.
class _TabButton extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _TabButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: selected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: selected ? AppColors.textDark : AppColors.textGrey,
          ),
        ),
      ),
    );
  }
}
