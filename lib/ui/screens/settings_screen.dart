import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/theme.dart';
import '../../core/localization.dart';
import '../../providers/data_providers.dart';
import '../../models/shop_profile.dart';
import 'products_screen.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  Future<void> _pickProfileImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      ref.read(shopProfileProvider.notifier).updateProfile(imagePath: pickedFile.path);
    }
  }

  void _showEditProfileDialog(ShopProfile profile) {
    final nameController = TextEditingController(text: profile.shopkeeperName);
    final storeController = TextEditingController(text: profile.storeName);
    final contactController = TextEditingController(text: profile.contactNumber ?? '');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit Profile'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameController, decoration: const InputDecoration(labelText: 'Name')),
            TextField(controller: storeController, decoration: const InputDecoration(labelText: 'Store Name')),
            TextField(controller: contactController, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'Contact Number')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              if (nameController.text.trim().isEmpty || storeController.text.trim().isEmpty || contactController.text.trim().isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Please enter all fields.')),
                );
                return;
              }
              ref.read(shopProfileProvider.notifier).updateProfile(
                name: nameController.text.trim(),
                store: storeController.text.trim(),
                contactNumber: contactController.text.trim(),
              );
              Navigator.pop(ctx);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _showApiKeyDialog(String? currentKey) {
    final keyController = TextEditingController(text: currentKey ?? '');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Gemini API Key'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'To use voice features, get a free Gemini API key from Google AI Studio.',
              style: TextStyle(fontSize: 14),
            ),
            const SizedBox(height: 12),
            InkWell(
              onTap: () async {
                final url = Uri.parse('https://aistudio.google.com/app/apikey');
                if (await canLaunchUrl(url)) {
                  await launchUrl(url);
                }
              },
              child: const Text(
                'Get Free API Key here',
                style: TextStyle(color: Colors.blue, decoration: TextDecoration.underline),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: keyController,
              decoration: const InputDecoration(labelText: 'Paste API Key here'),
              obscureText: true,
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              ref.read(apiKeyProvider.notifier).setKey(keyController.text.trim());
              Navigator.pop(ctx);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(languageProvider);
    final profile = ref.watch(shopProfileProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(AppTranslations.translate('settings', lang)),
        elevation: 0,
      ),
      body: ListView(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 16),
            color: AppTheme.primaryColor,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Stack(
                  alignment: Alignment.bottomRight,
                  children: [
                    GestureDetector(
                      onTap: _pickProfileImage,
                      child: CircleAvatar(
                        radius: 50,
                        backgroundColor: AppTheme.accentColor,
                        backgroundImage: profile.profileImagePath != null 
                            ? FileImage(File(profile.profileImagePath!)) 
                            : null,
                        child: profile.profileImagePath == null
                            ? Text(profile.shopkeeperName.isNotEmpty ? profile.shopkeeperName[0].toUpperCase() : 'S', style: const TextStyle(fontSize: 40, color: AppTheme.primaryColor))
                            : null,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                      child: const Icon(Icons.camera_alt, size: 20, color: AppTheme.primaryColor),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      profile.shopkeeperName,
                      style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      profile.storeName,
                      style: const TextStyle(fontSize: 16, color: Colors.white70, fontWeight: FontWeight.w500),
                      textAlign: TextAlign.center,
                    ),
                    if (profile.contactNumber != null && profile.contactNumber!.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.phone, size: 14, color: Colors.white54),
                          const SizedBox(width: 4),
                          Text(
                            profile.contactNumber!,
                            style: const TextStyle(fontSize: 14, color: Colors.white70),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ],
                    const SizedBox(height: 16),
                    OutlinedButton.icon(
                      onPressed: () => _showEditProfileDialog(profile),
                      icon: const Icon(Icons.edit, size: 16),
                      label: const Text('Edit Profile'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: const BorderSide(color: Colors.white54),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          ListTile(
            leading: const Icon(Icons.language),
            title: Text(AppTranslations.translate('language_preference', lang)),
            subtitle: Text(lang == 'en' ? 'English' : lang == 'hi' ? 'हिंदी (Hindi)' : 'বাংলা (Bengali)'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              showDialog(
                context: context,
                builder: (_) => AlertDialog(
                  title: Text(AppTranslations.translate('language_preference', lang)),
                  content: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ListTile(title: const Text('English'), onTap: () { ref.read(languageProvider.notifier).setLanguage('en'); Navigator.pop(context); }),
                      ListTile(title: const Text('हिंदी (Hindi)'), onTap: () { ref.read(languageProvider.notifier).setLanguage('hi'); Navigator.pop(context); }),
                      ListTile(title: const Text('বাংলা (Bengali)'), onTap: () { ref.read(languageProvider.notifier).setLanguage('bn'); Navigator.pop(context); }),
                    ],
                  ),
                ),
              );
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.vpn_key),
            title: const Text('Gemini API Key'),
            subtitle: Text(ref.watch(apiKeyProvider) != null && ref.watch(apiKeyProvider)!.isNotEmpty ? 'Key is set' : 'Not set'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              _showApiKeyDialog(ref.read(apiKeyProvider));
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.inventory_2),
            title: Text(AppTranslations.translate('manage_products', lang)),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const ProductsScreen()));
            },
          ),
        ],
      ),
    );
  }
}
