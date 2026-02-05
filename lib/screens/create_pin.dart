import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../widgets/pin_input_field.dart';
import 'home.dart';

class CreatePinScreen extends StatefulWidget {
  const CreatePinScreen({super.key});

  @override
  State<CreatePinScreen> createState() => _CreatePinScreenState();
}

class _CreatePinScreenState extends State<CreatePinScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  String _pin = '';
  String _confirmPin = '';
  bool _isFirstPin = true;
  bool _isLoading = false;

  void _onPinCompleted(String pin) {
    setState(() {
      if (_isFirstPin) {
        _pin = pin;
      } else {
        _confirmPin = pin;
      }
    });
  }

  Future<void> _savePin() async {
    if (_pin.length < 4) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('يجب أن يكون PIN مكون من 4 أرقام على الأقل'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (_isFirstPin) {
      setState(() {
        _isFirstPin = false;
        _confirmPin = '';
      });
      return;
    }

    if (_pin != _confirmPin) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('PIN غير متطابق. يرجى المحاولة مرة أخرى'),
          backgroundColor: Colors.red,
        ),
      );
      setState(() {
        _isFirstPin = true;
        _pin = '';
        _confirmPin = '';
      });
      return;
    }

    setState(() {
      _isLoading = true;
    });

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final success = await authProvider.savePin(_pin);

    if (!mounted) return;

    setState(() {
      _isLoading = false;
    });

    if (success) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('حدث خطأ أثناء حفظ PIN'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('إنشاء PIN'),
          automaticallyImplyLeading: false,
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.lock_outline,
                    size: 80,
                    color: Theme.of(context).primaryColor,
                  ),
                  const SizedBox(height: 32),
                  Text(
                    _isFirstPin
                        ? 'أدخل PIN جديد'
                        : 'أعد إدخال PIN للتأكيد',
                    style: Theme.of(context).textTheme.headlineSmall,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'يجب أن يكون PIN مكون من 4 أرقام على الأقل',
                    style: Theme.of(context).textTheme.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 48),
                  PinInputField(
                    length: 4,
                    onCompleted: _onPinCompleted,
                    obscureText: true,
                    
                  ),
                  const SizedBox(height: 48),
                  if (_isLoading)
                    const CircularProgressIndicator()
                  else
                    ElevatedButton(
                      onPressed: _savePin,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 48,
                          vertical: 16,
                        ),
                      ),
                      child: Text(
                        _isFirstPin ? 'التالي' : 'حفظ',
                        style: const TextStyle(fontSize: 16),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
