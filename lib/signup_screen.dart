import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'language_provider.dart';
import 'translated_text.dart';
import 'machine_linking_screen.dart'; // ✅ Changed import

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({Key? key}) : super(key: key);

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final TextEditingController _mobileController = TextEditingController();
  final TextEditingController _villageController = TextEditingController();
  final TextEditingController _districtController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  String? _selectedLanguage;

  final List<Map<String, String>> _indianLanguages = [
    {'name': 'English', 'native': 'English'},
    {'name': 'Hindi', 'native': 'हिन्दी'},
    {'name': 'Bengali', 'native': 'বাংলা'},
    {'name': 'Marathi', 'native': 'मराठी'},
    {'name': 'Telugu', 'native': 'తెలుగు'},
    {'name': 'Tamil', 'native': 'தமிழ்'},
    {'name': 'Gujarati', 'native': 'ગુજરાતી'},
    {'name': 'Urdu', 'native': 'اردو'},
    {'name': 'Kannada', 'native': 'ಕನ್ನಡ'},
  ];

  void _handleSignUp() async {
    if (_formKey.currentState!.validate()) {
      if (_selectedLanguage == null) {
        final lang = Provider.of<LanguageProvider>(context, listen: false);
        String errorMsg = await lang.translate('Please select a preferred language');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                errorMsg,
                style: const TextStyle(color: Colors.white),
              ),
              backgroundColor: const Color(0xFFD64545),
            ),
          );
        }
        return;
      }

      await Provider.of<LanguageProvider>(context, listen: false)
          .changeLanguage(_selectedLanguage!);

      if (mounted) {
        // ✅ Navigate to Machine Linking Screen
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => const MachineLinkingScreen(),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = Provider.of<LanguageProvider>(context);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F1EB),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back),
                    color: Colors.black87,
                    padding: EdgeInsets.zero,
                    alignment: Alignment.centerLeft,
                  ),

                  const SizedBox(height: 20),

                  const TranslatedText(
                    'Create Account',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),

                  const SizedBox(height: 10),

                  const TranslatedText(
                    'Sign up to get started',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.black54,
                    ),
                  ),

                  const SizedBox(height: 35),

                  const TranslatedText(
                    'Mobile Number',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF2D5F4C),
                    ),
                  ),
                  const SizedBox(height: 10),
                  FutureBuilder<String>(
                    future: lang.translate('Enter mobile number'),
                    builder: (context, hintSnapshot) {
                      return TextFormField(
                        controller: _mobileController,
                        keyboardType: TextInputType.phone,
                        maxLength: 10,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        style: const TextStyle(fontSize: 16),
                        decoration: InputDecoration(
                          hintText: hintSnapshot.data ?? 'Enter mobile number',
                          hintStyle: TextStyle(color: Colors.grey[400], fontSize: 14),
                          prefixIcon: const Icon(
                            Icons.phone_android,
                            color: Color(0xFF2D5F4C),
                            size: 22,
                          ),
                          counterText: '',
                          filled: true,
                          fillColor: Colors.white,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                            borderSide: BorderSide.none,
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                            borderSide: const BorderSide(color: Color(0xFF2D5F4C), width: 2),
                          ),
                          errorBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                            borderSide: const BorderSide(color: Color(0xFFD64545), width: 2),
                          ),
                          focusedErrorBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                            borderSide: const BorderSide(color: Color(0xFFD64545), width: 2),
                          ),
                          errorStyle: const TextStyle(fontSize: 12, height: 0.8),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return lang.translateSync('Please enter mobile number');
                          }
                          if (value.length != 10) {
                            return lang.translateSync('Mobile number must be 10 digits');
                          }
                          return null;
                        },
                      );
                    },
                  ),

                  const SizedBox(height: 20),

                  const TranslatedText(
                    'Preferred Language',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF2D5F4C),
                    ),
                  ),
                  const SizedBox(height: 10),
                  FutureBuilder<String>(
                    future: lang.translate('Select your preferred language'),
                    builder: (context, hintSnapshot) {
                      return Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: DropdownButtonFormField<String>(
                          value: _selectedLanguage,
                          isExpanded: true,
                          decoration: InputDecoration(
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
                            prefixIcon: const Icon(Icons.language, color: Color(0xFF2D5F4C)),
                            hintText: hintSnapshot.data ?? 'Select your preferred language',
                            hintStyle: TextStyle(color: Colors.grey[400], fontSize: 14),
                          ),
                          items: _indianLanguages.map((languageMap) {
                            return DropdownMenuItem<String>(
                              value: languageMap['name'],
                              child: Text(
                                '${languageMap['native']} (${languageMap['name']})',
                                style: const TextStyle(fontSize: 14),
                                overflow: TextOverflow.ellipsis,
                              ),
                            );
                          }).toList(),
                          onChanged: (value) {
                            setState(() {
                              _selectedLanguage = value;
                            });
                          },
                          dropdownColor: Colors.white,
                          icon: const Icon(Icons.arrow_drop_down, color: Color(0xFF2D5F4C)),
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 20),

                  const TranslatedText(
                    'Village',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF2D5F4C),
                    ),
                  ),
                  const SizedBox(height: 10),
                  FutureBuilder<String>(
                    future: lang.translate('Enter village name'),
                    builder: (context, hintSnapshot) {
                      return TextFormField(
                        controller: _villageController,
                        style: const TextStyle(fontSize: 16),
                        decoration: InputDecoration(
                          hintText: hintSnapshot.data ?? 'Enter village name',
                          hintStyle: TextStyle(color: Colors.grey[400], fontSize: 14),
                          prefixIcon: const Icon(Icons.location_city, color: Color(0xFF2D5F4C), size: 22),
                          filled: true,
                          fillColor: Colors.white,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                            borderSide: BorderSide.none,
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                            borderSide: const BorderSide(color: Color(0xFF2D5F4C), width: 2),
                          ),
                          errorBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                            borderSide: const BorderSide(color: Color(0xFFD64545), width: 2),
                          ),
                          focusedErrorBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                            borderSide: const BorderSide(color: Color(0xFFD64545), width: 2),
                          ),
                          errorStyle: const TextStyle(fontSize: 12, height: 0.8),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return lang.translateSync('Please enter village name');
                          }
                          return null;
                        },
                      );
                    },
                  ),

                  const SizedBox(height: 20),

                  const TranslatedText(
                    'District',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF2D5F4C),
                    ),
                  ),
                  const SizedBox(height: 10),
                  FutureBuilder<String>(
                    future: lang.translate('Enter district name'),
                    builder: (context, hintSnapshot) {
                      return TextFormField(
                        controller: _districtController,
                        style: const TextStyle(fontSize: 16),
                        decoration: InputDecoration(
                          hintText: hintSnapshot.data ?? 'Enter district name',
                          hintStyle: TextStyle(color: Colors.grey[400], fontSize: 14),
                          prefixIcon: const Icon(Icons.map, color: Color(0xFF2D5F4C), size: 22),
                          filled: true,
                          fillColor: Colors.white,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                            borderSide: BorderSide.none,
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                            borderSide: const BorderSide(color: Color(0xFF2D5F4C), width: 2),
                          ),
                          errorBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                            borderSide: const BorderSide(color: Color(0xFFD64545), width: 2),
                          ),
                          focusedErrorBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                            borderSide: const BorderSide(color: Color(0xFFD64545), width: 2),
                          ),
                          errorStyle: const TextStyle(fontSize: 12, height: 0.8),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return lang.translateSync('Please enter district name');
                          }
                          return null;
                        },
                      );
                    },
                  ),

                  const SizedBox(height: 35),

                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: FutureBuilder<String>(
                      future: lang.translate('Sign Up'),
                      builder: (context, snapshot) {
                        return ElevatedButton(
                          onPressed: _handleSignUp,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF2D5F4C),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                            elevation: 2,
                            shadowColor: const Color(0xFF2D5F4C).withOpacity(0.3),
                          ),
                          child: Text(
                            snapshot.data ?? 'Sign Up',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.5,
                            ),
                          ),
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _mobileController.dispose();
    _villageController.dispose();
    _districtController.dispose();
    super.dispose();
  }
}