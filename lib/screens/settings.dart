import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../providers/auth_provider.dart';
import '../providers/theme_provider.dart';
import '../providers/user_provider.dart';
import '../widgets/pin_input_field.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final ImagePicker _picker = ImagePicker();
  String _oldPin = '';
  String _newPin = '';
  String _confirmPin = '';
  bool _isOldPinEntered = false;
  bool _isNewPinEntered = false;

  Future<void> _changeProfileImage() async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('اختر مصدر الصورة'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('الكاميرا'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('المعرض'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? image = await _picker.pickImage(source: source);
      if (image != null && mounted) {
        final userProvider = Provider.of<UserProvider>(context, listen: false);
        await userProvider.setProfileImage(image.path);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('تم تحديث صورة الملف الشخصي'),
              backgroundColor: Colors.green,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('حدث خطأ: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _changePin() async {
    if (_oldPin.length < 4 || _newPin.length < 4) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('يجب أن يكون PIN مكون من 4 أرقام على الأقل'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (_newPin != _confirmPin) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('PIN الجديد غير متطابق'),
          backgroundColor: Colors.red,
        ),
      );
      setState(() {
        _newPin = '';
        _confirmPin = '';
        _isNewPinEntered = false;
      });
      return;
    }

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final success = await authProvider.changePin(_oldPin, _newPin);

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تم تغيير PIN بنجاح'),
          backgroundColor: Colors.green,
        ),
      );
      setState(() {
        _oldPin = '';
        _newPin = '';
        _confirmPin = '';
        _isOldPinEntered = false;
        _isNewPinEntered = false;
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('PIN القديم غير صحيح'),
          backgroundColor: Colors.red,
        ),
      );
      setState(() {
        _oldPin = '';
        _isOldPinEntered = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('الإعدادات'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Consumer<UserProvider>(
            builder: (context, userProvider, child) {
              return Center(
                child: Column(
                  children: [
                    GestureDetector(
                      onTap: _changeProfileImage,
                      child: Stack(
                        children: [
                          CircleAvatar(
                            radius: 60,
                            backgroundImage: userProvider.profileImagePath != null
                                ? FileImage(File(userProvider.profileImagePath!))
                                : null,
                            child: userProvider.profileImagePath == null
                                ? const Icon(Icons.person, size: 60)
                                : null,
                          ),
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: const BoxDecoration(
                                color: Colors.blue,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.camera_alt,
                                color: Colors.white,
                                size: 20,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'صورة الملف الشخصي',
                      style: TextStyle(fontSize: 16),
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 32),
          Consumer<ThemeProvider>(
            builder: (context, themeProvider, child) {
              return Card(
                child: ListTile(
                  leading: const Icon(Icons.dark_mode),
                  title: const Text('الوضع الليلي'),
                  trailing: Switch(
                    value: themeProvider.isDarkMode,
                    onChanged: (value) {
                      themeProvider.setThemeMode(
                        value ? ThemeMode.dark : ThemeMode.light,
                      );
                    },
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 16),
          Card(
            child: ExpansionTile(
              leading: const Icon(Icons.lock),
              title: const Text('تغيير PIN'),
              children: [
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      if (!_isOldPinEntered) ...[
                        const Text('أدخل PIN الحالي'),
                        const SizedBox(height: 16),
                        PinInputField(
                          length: 4,
                          onCompleted: (pin) {
                            setState(() {
                              _oldPin = pin;
                              _isOldPinEntered = true;
                            });
                          },
                          obscureText: true,
                        ),
                      ] else if (!_isNewPinEntered) ...[
                        const Text('أدخل PIN الجديد'),
                        const SizedBox(height: 16),
                        PinInputField(
                          length: 4,
                          onCompleted: (pin) {
                            setState(() {
                              _newPin = pin;
                              _isNewPinEntered = true;
                            });
                          },
                          obscureText: true,
                        ),
                      ] else ...[
                        const Text('أعد إدخال PIN الجديد'),
                        const SizedBox(height: 16),
                        PinInputField(
                          length: 4,
                          onCompleted: (pin) {
                            setState(() {
                              _confirmPin = pin;
                            });
                            _changePin();
                          },
                          obscureText: true,
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Card(
            child: ListTile(
              leading: Icon(Icons.info_outline),
              title: Text('حول التطبيق'),
              subtitle: Text('الإصدار 1.0.0'),
            ),
          ),
          const SizedBox(height: 16),
          const Card(
            child: ListTile(
              leading: Icon(Icons.person),
              title: Text('المطور'),
              subtitle: Text('م / عبدالعليم القانص'),
            ),
          ),
          const SizedBox(height: 8),
          const Card(
            child: ListTile(
              leading: Icon(Icons.school),
              title: Text('تحت إشراف'),
              subtitle: Text('الدكتورة سندس النظاري'),
            ),
          ),
        ],
      ),
    );
  }
}
