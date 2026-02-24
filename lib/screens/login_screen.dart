import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:clevertap_plugin/clevertap_plugin.dart';
import 'package:permission_handler/permission_handler.dart';
import '../utils/clevertap_bridge.dart';
import 'dart:io' show Platform;

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _nameController = TextEditingController();
  final _identityController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();

  String _cleverTapId = 'Not available yet';
  String _profileDetails = 'Not available yet';

  @override
  void initState() {
    super.initState();
    _requestNotificationPermission();
    _fetchCleverTapId();
    // Listen to CleverTap ID updates if needed, e.g. after login
    // CleverTapPlugin.setCleverTapPushClickedPayloadReceivedHandler(_yourHandler);
  }

  Future<void> _requestNotificationPermission() async {
    if (Platform.isAndroid || Platform.isIOS) {
      CleverTapPlugin.registerForPush();
      PermissionStatus status = await Permission.notification.request();
      if (status.isGranted) {
        debugPrint('Notification permission granted');
      } else {
        debugPrint('Notification permission denied');
      }
    }
  }

  void _fetchCleverTapId() {
    setState(() {
      _cleverTapId = 'Fetching...';
    });
    CleverTapPlugin.getCleverTapID().then((ctId) {
      setState(() {
        _cleverTapId = ctId ?? 'Not available yet';
      });
      debugPrint('CleverTap ID: $ctId');
    }).catchError((error) {
      setState(() {
        _cleverTapId = 'Error fetching ID';
      });
      debugPrint('Error fetching CleverTap ID: $error');
    });
  }

  void _handleLogin() {
    final profileData = {
      'Name': _nameController.text.trim(),
      'Identity': _identityController.text.trim(),
      'Phone': _phoneController.text.trim(),
      'Email': _emailController.text.trim(),
    };

    final filteredProfileData = Map.fromEntries(
        profileData.entries.where((entry) => entry.value.isNotEmpty));

    if (filteredProfileData.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter at least one identifier.')),
      );
      return;
    }

    debugPrint('Logging in with: $filteredProfileData');
    CleverTapPlugin.onUserLogin(filteredProfileData);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Login Success: User profile updated.')),
    );
    _updateProfileInfo(filteredProfileData);
    _fetchCleverTapId(); // Re-fetch ID in case it changes after login
  }

  void _handleLogout() {
    CleverTapBridge.forceReset();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Logout Success: Local data cleared.')),
    );
    setState(() {
      _profileDetails = 'Not available yet';
    });
    _fetchCleverTapId(); // Re-fetch ID in case it changes after logout
  }

  void _updateProfileInfo(Map<String, dynamic> data) {
    String info = "Profile Information:\n";
    if (data['Name'] != null && data['Name']!.isNotEmpty) info += "Name: ${data['Name']}\n";
    if (data['Identity'] != null && data['Identity']!.isNotEmpty) info += "Identity: ${data['Identity']}\n";
    if (data['Phone'] != null && data['Phone']!.isNotEmpty) info += "Phone: ${data['Phone']}\n";
    if (data['Email'] != null && data['Email']!.isNotEmpty) info += "Email: ${data['Email']}\n";
    setState(() {
      _profileDetails = info.trim();
    });
  }

  void _handleCopyCtId() {
    if (_cleverTapId.isNotEmpty &&
        _cleverTapId != 'Not available yet' &&
        _cleverTapId != 'Fetching...' &&
        _cleverTapId != 'Error fetching ID') {
      Clipboard.setData(ClipboardData(text: _cleverTapId));
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('CleverTap ID copied to clipboard.')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No CleverTap ID available to copy.')),
      );
    }
  }

  void _handleClearData() {
    _nameController.clear();
    _identityController.clear();
    _phoneController.clear();
    _emailController.clear();
    setState(() {
      _profileDetails = 'Not available yet';
      // _cleverTapId = 'Not available yet'; // Or re-fetch
    });
    _fetchCleverTapId(); // Re-fetch to see if it's cleared or default
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Local app data has been reset.')),
    );
    _showResetDialog();
  }

  Future<void> _openAppSettings() async {
    if (!await openAppSettings()) {
        ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open app settings.')),
      );
    }
  }

  void _showResetDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Complete Reset Recommended'),
          content: const SingleChildScrollView(
            child: ListBody(
              children: <Widget>[
                Text('For a full reset, please follow these steps:'),
                SizedBox(height: 16),
                Text('1. Go to Settings → Apps → This app'),
                SizedBox(height: 8),
                Text('2. Clear all data AND cache'),
                SizedBox(height: 8),
                Text('3. (Optional) Reset advertising ID'),
                SizedBox(height: 8),
                Text('4. Relaunch the app'),
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: Text('Dismiss', style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant)),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.primary,
                foregroundColor: Theme.of(context).colorScheme.onPrimary,
              ),
              child: const Text('Open Settings'),
              onPressed: () {
                Navigator.of(context).pop();
                _openAppSettings();
              },
            ),
          ],
        );
      },
    );
  }

  Widget _buildTextField(TextEditingController controller, String label, {TextInputType? keyboardType, bool obscureText = false, String? Function(String?)? validator}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
        ),
        keyboardType: keyboardType,
        obscureText: obscureText,
        style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
        validator: validator,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              // Header
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 32.0),
                child: Column(
                  children: [
                    Text(
                      'CleverTap Test App',
                      style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700, color: theme.colorScheme.onSurface),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Identity Management Tester',
                      style: theme.textTheme.titleMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant, fontWeight: FontWeight.w400),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),

              // Login Form Card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text('Quick Login', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 20),
                      _buildTextField(_nameController, 'Name'),
                      _buildTextField(_identityController, 'Identity'),
                      _buildTextField(_phoneController, 'Phone Number', keyboardType: TextInputType.phone),
                      _buildTextField(_emailController, 'Email Address', keyboardType: TextInputType.emailAddress),
                      const SizedBox(height: 8),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: theme.colorScheme.onPrimary, // White background
                          foregroundColor: theme.colorScheme.surface, // Black text
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        onPressed: _handleLogin,
                        child: Text('Login to CleverTap', style: theme.textTheme.labelLarge?.copyWith(color: Colors.black)),
                      ),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: theme.colorScheme.onPrimary, // White background
                          foregroundColor: theme.colorScheme.surface, // Black text
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        onPressed: _handleLogout,
                        child: Text('Logout', style: theme.textTheme.labelLarge?.copyWith(color: Colors.black)),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 32),

              // Profile Section Card
              Text('CleverTap Profile', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600)),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.surfaceContainerHighest, // Darker shade for inner box
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: theme.colorScheme.outline),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'CLEVERTAP ID',
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: theme.colorScheme.primary,
                                      fontWeight: FontWeight.w600,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  SelectableText(
                                    _cleverTapId,
                                    style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurface, height: 1.4),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            InkWell(
                                onTap: _handleCopyCtId,
                                customBorder: CircleBorder(),
                                child: Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: theme.colorScheme.primary.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(6)
                                  ),
                                  child: Icon(Icons.copy, size: 20, color: theme.colorScheme.primary),
                                ),
                            )
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      Divider(color: theme.dividerColor),
                      const SizedBox(height: 20),
                      Text('Profile Information', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 12),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: theme.colorScheme.outline),
                        ),
                        child: Text(
                          _profileDetails,
                          style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant, height: 1.4),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 32),

              // Action Buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: theme.colorScheme.error,
                        side: BorderSide(color: theme.colorScheme.error),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      onPressed: _handleClearData,
                      child: Text('Clear Data', style: theme.textTheme.labelLarge?.copyWith(color: theme.colorScheme.error)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: theme.colorScheme.primary,
                        foregroundColor: theme.colorScheme.onPrimary,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      onPressed: () {
                        CleverTapPlugin.recordScreenView('Events Screen');
                        Navigator.pushNamed(context, '/events');
                      },
                      child: Text('Events', style: theme.textTheme.labelLarge),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32), // For scroll padding
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _identityController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    super.dispose();
  }
}