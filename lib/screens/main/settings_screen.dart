import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
// --- FIX: Use the correct, auto-generated import path for localizations ---
import '../../l10n/app_localizations.dart';
import '../../main.dart';
import '../legal/privacy_policy_screen.dart';
import '../legal/terms_of_service_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  _SettingsScreenState createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  // Form controllers and state variables
  final _nameController = TextEditingController();
  final _nicknameController = TextEditingController();
  final _bioController = TextEditingController();
  double _age = 28;
  String? _gender;
  final _heightController = TextEditingController();
  final _weightController = TextEditingController();
  String? _fitnessLevel;
  String _appVersion = 'Loading...';

  bool _isLoading = true;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _loadUserData();
    _getAppVersion();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _nicknameController.dispose();
    _bioController.dispose();
    _heightController.dispose();
    _weightController.dispose();
    super.dispose();
  }

  Future<void> _getAppVersion() async {
    final packageInfo = await PackageInfo.fromPlatform();
    setState(() {
      _appVersion = 'v${packageInfo.version} (${packageInfo.buildNumber})';
    });
  }

  Future<void> _loadUserData() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    try {
      final doc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
      if (doc.exists && doc.data() != null) {
        final data = doc.data()!;
        _nameController.text = data['fullName'] ?? '';
        _nicknameController.text = data['nickname'] ?? '';
        _bioController.text = data['biography'] ?? '';
        _age = (data['age'] ?? 28).toDouble();
        _gender = data['gender'];
        _heightController.text = (data['heightCm'] ?? '').toString();
        _weightController.text = (data['weightKg'] ?? '').toString();
        _fitnessLevel = data['fitnessLevel'];
      }
    } catch (e) {
       ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error loading profile: $e"), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _saveChanges() async {
    setState(() {
      _isSaving = true;
    });

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    try {
      await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
        'fullName': _nameController.text.trim(),
        'nickname': _nicknameController.text.trim(),
        'biography': _bioController.text.trim(),
        'age': _age.toInt(),
        'gender': _gender,
        'heightCm': double.tryParse(_heightController.text) ?? 0,
        'weightKg': double.tryParse(_weightController.text) ?? 0,
        'fitnessLevel': _fitnessLevel,
      }, SetOptions(merge: true));

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Profile updated successfully!"), backgroundColor: Colors.green),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to update profile: $e"), backgroundColor: Colors.red),
      );
    } finally {
       if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }
  
  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.grey[900],
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text(AppLocalizations.of(context)!.logout, style: const TextStyle(color: Colors.white)),
          content: const Text("Are you sure you want to logout?", style: TextStyle(color: Colors.white70)),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text("Cancel", style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.of(context).pop();
                await FirebaseAuth.instance.signOut();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red[600],
                foregroundColor: Colors.white,
              ),
              child: Text(AppLocalizations.of(context)!.logout),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // Use AppLocalizations for all translated text
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text(l10n.settings, style: const TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.black,
        elevation: 0,
        centerTitle: true,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: CircleAvatar(backgroundImage: NetworkImage(FirebaseAuth.instance.currentUser?.photoURL ?? 'https://i.pravatar.cc/150?img=3')),
          ),
        ],
      ),
      body: _isLoading
        ? const Center(child: CircularProgressIndicator())
        : SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                _buildProfileCard(l10n),
                const SizedBox(height: 16),
                _buildPreferencesCard(),
                const SizedBox(height: 16),
                _buildLegalCard(),
                const SizedBox(height: 16),
                _buildLogoutButton(l10n),
              ],
            ),
          ),
    );
  }

  Widget _buildProfileCard(AppLocalizations l10n) {
    return Card(
      color: const Color(0xFF1F1F1F),
      elevation: 4,
      shadowColor: Colors.black.withOpacity(0.5),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.editProfile, style: const TextStyle(color: Colors.orange, fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            _buildTextField("Name", _nameController),
            _buildTextField("Nickname", _nicknameController),
            _buildTextField("Biography", _bioController, maxLines: 3),
            _buildAgeSlider(),
            _buildDropdown("Gender", _gender, ["Male", "Female", "Prefer not to say"], (val) => setState(() => _gender = val)),
            Row(
              children: [
                Expanded(child: _buildTextField("Height (cm)", _heightController, keyboardType: TextInputType.number)),
                const SizedBox(width: 16),
                Expanded(child: _buildTextField("Weight (kg)", _weightController, keyboardType: TextInputType.number)),
              ],
            ),
            _buildChoiceChips("Fitness Level", ["Beginner", "Intermediate", "Advanced"], _fitnessLevel, (val) => setState(() => _fitnessLevel = val)),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isSaving ? null : _saveChanges,
                child: _isSaving ? const SizedBox(height: 24, width: 24, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black)) : const Text("Save Changes"),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPreferencesCard() {
    return Card(
        color: const Color(0xFF1F1F1F),
        elevation: 4,
        shadowColor: Colors.black.withOpacity(0.5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
               const Text("General Preferences", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
               const SizedBox(height: 16),
               Row(
                 children: [
                    const Icon(Icons.language, color: Colors.grey),
                    const SizedBox(width: 16),
                    const Text("Language", style: TextStyle(color: Colors.white, fontSize: 16)),
                    const Spacer(),
                    DropdownButton<String>(
                      // --- FIX: Access the public getter from MyAppState ---
                      value: myAppKey.currentState?.locale.languageCode ?? 'en',
                      dropdownColor: Colors.grey[850],
                      underline: const SizedBox(),
                      icon: const Icon(Icons.arrow_drop_down_rounded, color: Colors.orange),
                      items: const [
                        DropdownMenuItem(value: 'en', child: Text("English")),
                        DropdownMenuItem(value: 'ta', child: Text("தமிழ்")),
                        DropdownMenuItem(value: 'hi', child: Text("हिंदी")),
                        DropdownMenuItem(value: 'fr', child: Text("Français")),
                      ],
                      onChanged: (String? langCode) {
                        if (langCode != null) {
                           myAppKey.currentState?.setLocale(Locale(langCode));
                        }
                      },
                    )
                 ],
               )
            ],
          ),
        ),
    );
  }
  
  Widget _buildLegalCard() {
    return Card(
       color: const Color(0xFF1F1F1F),
       elevation: 4,
       shadowColor: Colors.black.withOpacity(0.5),
       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
       child: Padding(
         padding: const EdgeInsets.all(20.0),
         child: Column(
           crossAxisAlignment: CrossAxisAlignment.start,
           children: [
              const Text("Legal & About", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              _buildLegalRow("Privacy Policy", () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PrivacyPolicyScreen()))),
              _buildLegalRow("Terms of Service", () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TermsOfServiceScreen()))),
              const Divider(color: Colors.grey, height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text("App Version", style: TextStyle(color: Colors.white, fontSize: 16)),
                  Text(_appVersion, style: const TextStyle(color: Colors.grey, fontSize: 16)),
                ],
              )
           ],
         ),
       ),
    );
  }

  Widget _buildLogoutButton(AppLocalizations l10n) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: _showLogoutDialog,
        icon: const Icon(Icons.logout, color: Colors.red),
        label: Text(
          l10n.logout,
          style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold)
        ),
        style: OutlinedButton.styleFrom(
          side: const BorderSide(color: Colors.red),
        ),
      ),
    );
  }

  Widget _buildLegalRow(String title, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 16.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(title, style: const TextStyle(color: Colors.white, fontSize: 16)),
            const Icon(Icons.arrow_forward_ios, color: Colors.grey, size: 16),
          ],
        ),
      ),
    );
  }
  
  Widget _buildTextField(String label, TextEditingController controller, {int maxLines = 1, TextInputType? keyboardType}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: Colors.white70)),
          const SizedBox(height: 8),
          TextFormField(
            controller: controller,
            maxLines: maxLines,
            keyboardType: keyboardType,
          ),
        ],
      ),
    );
  }
  
  Widget _buildAgeSlider() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Age: ${_age.toInt()}", style: const TextStyle(color: Colors.white70)),
          Slider(
            value: _age,
            min: 12,
            max: 100,
            divisions: 88,
            label: _age.round().toString(),
            onChanged: (double value) {
              setState(() {
                _age = value;
              });
            },
          ),
        ],
      ),
    );
  }

  Widget _buildDropdown(String label, String? currentValue, List<String> items, ValueChanged<String?> onChanged) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
           Text(label, style: const TextStyle(color: Colors.white70)),
           const SizedBox(height: 8),
           DropdownButtonFormField<String>(
            value: currentValue,
            items: items.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
            onChanged: onChanged,
            decoration: const InputDecoration(
              contentPadding: EdgeInsets.symmetric(horizontal: 16)
            ),
           ),
        ],
      ),
    );
  }

  Widget _buildChoiceChips(String label, List<String> items, String? currentValue, ValueChanged<String?> onChanged) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: Colors.white70)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8.0,
            children: items.map((item) {
              final isSelected = currentValue == item;
              return ChoiceChip(
                label: Text(item),
                selected: isSelected,
                onSelected: (_) => onChanged(item),
                backgroundColor: Colors.grey[800],
                selectedColor: Colors.orange,
                labelStyle: TextStyle(color: isSelected ? Colors.black : Colors.white, fontWeight: FontWeight.bold),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

