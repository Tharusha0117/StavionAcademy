import 'package:flutter/material.dart';
import '../../services/auth_service.dart';
import '../admin/admin_dashboard.dart';
import '../student/home_screen.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;
  bool _obscureText = true;

  // ADMIN CREDENTIALS
  final String adminEmail = "tharushaedu123@gmail.com";
  final String adminPassword = "123456";

  void _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    String email = _emailController.text.trim();
    String password = _passwordController.text.trim();

    // 1. Check for Admin Login
    if (email == adminEmail && password == adminPassword) {
      Navigator.pushReplacement(
          context, MaterialPageRoute(builder: (_) => AdminDashboard())
      );
    }
    // 2. Otherwise, standard student login (Example logic)
    else {
      try {
        // You would typically call a Firebase email/pass login here
        // If successful:
        Navigator.pushReplacement(
            context, MaterialPageRoute(builder: (_) => HomeScreen())
        );
      } catch (e) {
        _showError("Invalid credentials or error occurred.");
      }
    }
    setState(() => _isLoading = false);
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      // Wrap with SingleChildScrollView to prevent bottom overflow when keyboard appears
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 80),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Welcome Back", style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
                Text("Sign in to continue your learning journey", style: TextStyle(color: Colors.grey)),
                SizedBox(height: 50),

                // Email Field
                TextFormField(
                  controller: _emailController,
                  decoration: InputDecoration(
                    labelText: "Email Address",
                    prefixIcon: Icon(Icons.email_outlined),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
                  ),
                  validator: (v) => v!.isEmpty ? "Enter your email" : null,
                ),
                SizedBox(height: 20),

                // Password Field
                TextFormField(
                  controller: _passwordController,
                  obscureText: _obscureText,
                  decoration: InputDecoration(
                    labelText: "Password",
                    prefixIcon: Icon(Icons.lock_outline),
                    suffixIcon: IconButton(
                      icon: Icon(_obscureText ? Icons.visibility_off : Icons.visibility),
                      onPressed: () => setState(() => _obscureText = !_obscureText),
                    ),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
                  ),
                  validator: (v) => v!.isEmpty ? "Enter your password" : null,
                ),
                SizedBox(height: 30),

                // Login Button
                _isLoading
                    ? Center(child: CircularProgressIndicator())
                    : ElevatedButton(
                  onPressed: _handleLogin,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.teal,
                    foregroundColor: Colors.white,
                    minimumSize: Size(double.infinity, 55),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  ),
                  child: Text("Login", style: TextStyle(fontSize: 18)),
                ),

                SizedBox(height: 20),
                Center(child: Text("OR", style: TextStyle(color: Colors.grey))),
                SizedBox(height: 20),

                // FIXED GOOGLE BUTTON (Prevents Overflow)
                OutlinedButton(
                  onPressed: () => AuthService().signInWithGoogle(),
                  style: OutlinedButton.styleFrom(
                    minimumSize: Size(double.infinity, 55),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Using a safe Icon instead of a potentially broken Network Image
                      Icon(Icons.g_mobiledata, size: 30, color: Colors.blue),
                      SizedBox(width: 10),
                      Flexible( // Flexible ensures text stays within the button width
                        child: Text(
                          "Continue with Google",
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: Colors.black87),
                        ),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 40),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text("Don't have an account? "),
                    GestureDetector(
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => RegisterScreen())),
                      child: Text("Register", style: TextStyle(color: Colors.teal, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}