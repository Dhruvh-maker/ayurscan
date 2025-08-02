import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController _apiKeyController = TextEditingController();
  final TextEditingController _maxTokensController = TextEditingController();
  final TextEditingController _temperatureController = TextEditingController();

  bool _obscureText = true;
  bool _isDarkMode = false;
  bool _enableNotifications = true;
  bool _enableAutoSave = true;
  bool _enableHapticFeedback = true;
  String _selectedModel = 'meta-llama/Llama-2-7b-chat-hf';
  double _temperature = 0.7;
  int _maxTokens = 512;

  late AnimationController _animationController;

  final List<String> _availableModels = [
    'meta-llama/Llama-2-7b-chat-hf',
    'meta-llama/Llama-2-13b-chat-hf',
    'meta-llama/Llama-2-70b-chat-hf',
    'mistralai/Mistral-7B-Instruct-v0.1',
    'NousResearch/Nous-Hermes-2-Mixtral-8x7B-DPO',
  ];

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _loadSettings();
    _animationController.forward();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _apiKeyController.text = prefs.getString('together_api_key') ?? '';
      _isDarkMode = prefs.getBool('dark_mode') ?? false;
      _enableNotifications = prefs.getBool('enable_notifications') ?? true;
      _enableAutoSave = prefs.getBool('enable_auto_save') ?? true;
      _enableHapticFeedback = prefs.getBool('enable_haptic_feedback') ?? true;
      _selectedModel = prefs.getString('selected_model') ?? _availableModels[0];
      _temperature = prefs.getDouble('temperature') ?? 0.7;
      _maxTokens = prefs.getInt('max_tokens') ?? 512;
      _temperatureController.text = _temperature.toString();
      _maxTokensController.text = _maxTokens.toString();
    });
  }

  Future<void> _saveSettings() async {
    final prefs = await SharedPreferences.getInstance();

    // Validate inputs
    if (_apiKeyController.text.trim().isEmpty) {
      _showSnackBar('API key cannot be empty', isError: true);
      return;
    }

    final temperature = double.tryParse(_temperatureController.text);
    final maxTokens = int.tryParse(_maxTokensController.text);

    if (temperature == null || temperature < 0.0 || temperature > 2.0) {
      _showSnackBar('Temperature must be between 0.0 and 2.0', isError: true);
      return;
    }

    if (maxTokens == null || maxTokens < 1 || maxTokens > 4096) {
      _showSnackBar('Max tokens must be between 1 and 4096', isError: true);
      return;
    }

    // Save all settings
    await prefs.setString('together_api_key', _apiKeyController.text.trim());
    await prefs.setBool('dark_mode', _isDarkMode);
    await prefs.setBool('enable_notifications', _enableNotifications);
    await prefs.setBool('enable_auto_save', _enableAutoSave);
    await prefs.setBool('enable_haptic_feedback', _enableHapticFeedback);
    await prefs.setString('selected_model', _selectedModel);
    await prefs.setDouble('temperature', temperature);
    await prefs.setInt('max_tokens', maxTokens);

    if (_enableHapticFeedback) {
      HapticFeedback.lightImpact();
    }

    _showSnackBar('Settings saved successfully!');
  }

  void _showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              isError ? Icons.error_outline : Icons.check_circle_outline,
              color: Colors.white,
            ),
            const SizedBox(width: 8),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: isError ? Colors.red : Colors.green,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  Future<void> _resetSettings() async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset Settings'),
        content: const Text(
          'Are you sure you want to reset all settings to default values?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Reset'),
          ),
        ],
      ),
    );

    if (result == true) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();
      await _loadSettings();
      _showSnackBar('Settings reset successfully!');
    }
  }

  @override
  void dispose() {
    _apiKeyController.dispose();
    _maxTokensController.dispose();
    _temperatureController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: Theme.of(context).primaryColor,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.restore),
            tooltip: 'Reset Settings',
            onPressed: _resetSettings,
          ),
        ],
      ),
      body: AnimatedBuilder(
        animation: _animationController,
        builder: (context, child) {
          return Transform.translate(
            offset: Offset(0, 50 * (1 - _animationController.value)),
            child: Opacity(opacity: _animationController.value, child: child),
          );
        },
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSectionHeader('API Configuration'),
              _buildApiKeySection(),
              const SizedBox(height: 24),

              _buildSectionHeader('Model Settings'),
              _buildModelSection(),
              const SizedBox(height: 24),

              _buildSectionHeader('App Preferences'),
              _buildPreferencesSection(),
              const SizedBox(height: 32),

              _buildSaveButton(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Text(
        title,
        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
          fontWeight: FontWeight.bold,
          color: Theme.of(context).primaryColor,
        ),
      ),
    );
  }

  Widget _buildApiKeySection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _apiKeyController,
              decoration: InputDecoration(
                labelText: 'Together AI API Key',
                hintText: 'Enter your API key here',
                prefixIcon: const Icon(Icons.key),
                border: const OutlineInputBorder(),
                suffixIcon: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: Icon(
                        _obscureText ? Icons.visibility : Icons.visibility_off,
                      ),
                      onPressed: () {
                        setState(() {
                          _obscureText = !_obscureText;
                        });
                      },
                    ),
                    IconButton(
                      icon: const Icon(Icons.help_outline),
                      onPressed: () {
                        showDialog(
                          context: context,
                          builder: (context) => AlertDialog(
                            title: const Text('API Key Help'),
                            content: const Text(
                              'You can get your API key from the Together AI website. '
                              'Go to your account settings and create a new API key.',
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context),
                                child: const Text('OK'),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
              obscureText: _obscureText,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildModelSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            DropdownButtonFormField<String>(
              value: _selectedModel,
              decoration: const InputDecoration(
                labelText: 'AI Model',
                prefixIcon: Icon(Icons.psychology),
                border: OutlineInputBorder(),
              ),
              items: _availableModels.map((model) {
                return DropdownMenuItem(
                  value: model,
                  child: Text(
                    model.split('/').last,
                    overflow: TextOverflow.ellipsis,
                  ),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedModel = value!;
                });
              },
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _temperatureController,
              decoration: const InputDecoration(
                labelText: 'Temperature (0.0 - 2.0)',
                hintText: '0.7',
                prefixIcon: Icon(Icons.thermostat),
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.numberWithOptions(decimal: true),
              onChanged: (value) {
                final temp = double.tryParse(value);
                if (temp != null) {
                  setState(() {
                    _temperature = temp;
                  });
                }
              },
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _maxTokensController,
              decoration: const InputDecoration(
                labelText: 'Max Tokens (1 - 4096)',
                hintText: '512',
                prefixIcon: Icon(Icons.token),
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
              onChanged: (value) {
                final tokens = int.tryParse(value);
                if (tokens != null) {
                  setState(() {
                    _maxTokens = tokens;
                  });
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPreferencesSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildSwitchTile(
              title: 'Dark Mode',
              subtitle: 'Use dark theme',
              icon: Icons.dark_mode,
              value: _isDarkMode,
              onChanged: (value) {
                setState(() {
                  _isDarkMode = value;
                });
              },
            ),
            _buildSwitchTile(
              title: 'Push Notifications',
              subtitle: 'Receive app notifications',
              icon: Icons.notifications,
              value: _enableNotifications,
              onChanged: (value) {
                setState(() {
                  _enableNotifications = value;
                });
              },
            ),
            _buildSwitchTile(
              title: 'Auto Save',
              subtitle: 'Automatically save conversations',
              icon: Icons.save,
              value: _enableAutoSave,
              onChanged: (value) {
                setState(() {
                  _enableAutoSave = value;
                });
              },
            ),
            _buildSwitchTile(
              title: 'Haptic Feedback',
              subtitle: 'Vibrate on interactions',
              icon: Icons.vibration,
              value: _enableHapticFeedback,
              onChanged: (value) {
                setState(() {
                  _enableHapticFeedback = value;
                });
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSwitchTile({
    required String title,
    required String subtitle,
    required IconData icon,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return ListTile(
      leading: Icon(icon, color: Theme.of(context).primaryColor),
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: Switch(
        value: value,
        onChanged: onChanged,
        activeColor: Theme.of(context).primaryColor,
      ),
      contentPadding: EdgeInsets.zero,
    );
  }

  Widget _buildSaveButton() {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton.icon(
        onPressed: _saveSettings,
        icon: const Icon(Icons.save),
        label: const Text(
          'Save Settings',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: Theme.of(context).primaryColor,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 2,
        ),
      ),
    );
  }
}
