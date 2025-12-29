import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'config/api.dart';

class LoginRegisterPage extends StatefulWidget {
  const LoginRegisterPage({super.key});

  @override
  State<LoginRegisterPage> createState() => _LoginRegisterPageState();
}

class _LoginRegisterPageState extends State<LoginRegisterPage> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final namaController = TextEditingController();

  final forgotEmailController = TextEditingController();
  final newPasswordController = TextEditingController();

  bool isLogin = true;
  bool isLoading = false;

  // =========================
  //        LOGIN
  // =========================
  Future<void> login() async {
    if (emailController.text.isEmpty || passwordController.text.isEmpty) {
      showError("Email & Password wajib diisi");
      return;
    }

    setState(() => isLoading = true);

    try {
      final response = await http.post(
        Uri.parse(Api.login),
        body: {
          "email": emailController.text.trim(),
          "password": passwordController.text.trim(),
        },
      );

      final data = json.decode(response.body);

      if (response.statusCode == 200 && data["user"] != null) {
        final prefs = await SharedPreferences.getInstance();

        final userId = data["user"]["id"].toString();
        final namaUser = data["user"]["name"].toString();

        await prefs.setString("user_id", userId);
        await prefs.setString("name", namaUser);

        Navigator.pushReplacementNamed(
          context,
          "/home",
          arguments: {
            "userId": userId,
            "namaUser": namaUser,
          },
        );
      } else {
        showError(data["message"] ?? "Login gagal");
      }
    } catch (e) {
      showError("Tidak dapat terhubung ke server");
    }

    setState(() => isLoading = false);
  }

  // =========================
  //        REGISTER
  // =========================
  Future<void> register() async {
    if (namaController.text.isEmpty ||
        emailController.text.isEmpty ||
        passwordController.text.isEmpty) {
      showError("Semua field wajib diisi");
      return;
    }

    setState(() => isLoading = true);

    try {
      final response = await http.post(
        Uri.parse(Api.register),
        body: {
          "name": namaController.text.trim(),
          "email": emailController.text.trim(),
          "password": passwordController.text.trim(),
        },
      );

      final data = json.decode(response.body);

      if (response.statusCode == 200 && data["user"] != null) {
        final prefs = await SharedPreferences.getInstance();

        final userId = data["user"]["id"].toString();
        final namaUser = data["user"]["name"].toString();

        await prefs.setString("user_id", userId);
        await prefs.setString("name", namaUser);

        Navigator.pushReplacementNamed(
          context,
          "/home",
          arguments: {
            "userId": userId,
            "namaUser": namaUser,
          },
        );
      } else {
        showError(data["message"] ?? "Register gagal");
      }
    } catch (e) {
      showError("Tidak dapat terhubung ke server");
    }

    setState(() => isLoading = false);
  }

  // =========================
  //      FORGOT PASSWORD
  // =========================
  Future<void> forgotPassword() async {
    if (forgotEmailController.text.isEmpty ||
        newPasswordController.text.isEmpty) {
      showError("Email & Password baru wajib diisi");
      return;
    }

    try {
      final response = await http.post(
        Uri.parse(Api.forgotPassword),
        body: {
          "email": forgotEmailController.text.trim(),
          "password": newPasswordController.text.trim(),
        },
      );

      final data = json.decode(response.body);

      if (response.statusCode == 200) {
        Navigator.pop(context);
        showError(data["message"]);
      } else {
        showError(data["message"] ?? "Gagal reset password");
      }
    } catch (e) {
      showError("Tidak dapat terhubung ke server");
    }
  }

  // =========================
  //        ERROR MSG
  // =========================
  void showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg)),
    );
  }

  // =========================
  //            UI
  // =========================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Image.asset('assets/images/logo1.png', width: 300),
              const SizedBox(height: 20),
              Text(
                isLogin ? "LOGIN" : "REGISTER",
                style:
                    const TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 25),
              if (!isLogin)
                TextField(
                  controller: namaController,
                  decoration: const InputDecoration(
                    labelText: "Nama Lengkap",
                    border: OutlineInputBorder(),
                  ),
                ),
              if (!isLogin) const SizedBox(height: 15),
              TextField(
                controller: emailController,
                decoration: const InputDecoration(
                  labelText: "Email",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 15),
              TextField(
                controller: passwordController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: "Password",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 25),
              isLoading
                  ? const CircularProgressIndicator()
                  : SizedBox(
                      width: double.infinity,
                      height: 45,
                      child: ElevatedButton(
                        onPressed: isLogin ? login : register,
                        child: Text(isLogin ? "LOGIN" : "REGISTER"),
                      ),
                    ),
              const SizedBox(height: 15),
              TextButton(
                onPressed: () => setState(() => isLogin = !isLogin),
                child: Text(
                  isLogin
                      ? "Belum punya akun? Daftar"
                      : "Sudah punya akun? Login",
                ),
              ),
              TextButton(
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (_) => AlertDialog(
                      title: const Text("Lupa Password"),
                      content: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          TextField(
                            controller: forgotEmailController,
                            decoration:
                                const InputDecoration(labelText: "Email"),
                          ),
                          const SizedBox(height: 10),
                          TextField(
                            controller: newPasswordController,
                            obscureText: true,
                            decoration: const InputDecoration(
                                labelText: "Password Baru"),
                          ),
                        ],
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text("Batal"),
                        ),
                        ElevatedButton(
                          onPressed: forgotPassword,
                          child: const Text("Reset"),
                        ),
                      ],
                    ),
                  );
                },
                child: const Text("Lupa Password?"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
