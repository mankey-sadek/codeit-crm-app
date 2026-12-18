import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/brand_system.dart';
import '../ui/accessible_widgets.dart';

/// Accessibility Settings Screen
/// Allows users to customize accessibility features

class AccessibilitySettingsScreen extends StatefulWidget {
  const AccessibilitySettingsScreen({super.key});

  @override
  State<AccessibilitySettingsScreen> createState() =>
      _AccessibilitySettingsScreenState();
}

class _AccessibilitySettingsScreenState
    extends State<AccessibilitySettingsScreen> {
  bool _reduceMotion = false;
  bool _highContrast = false;
  bool _largeText = false;
  bool _screenReaderOptimized = false;
  double _textScaleFactor = 1.0;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _reduceMotion = prefs.getBool('reduce_motion') ?? false;
      _highContrast = prefs.getBool('high_contrast') ?? false;
      _largeText = prefs.getBool('large_text') ?? false;
      _screenReaderOptimized =
          prefs.getBool('screen_reader_optimized') ?? false;
      _textScaleFactor = prefs.getDouble('text_scale_factor') ?? 1.0;
    });
  }

  Future<void> _saveSetting(String key, dynamic value) async {
    final prefs = await SharedPreferences.getInstance();
    if (value is bool) {
      await prefs.setBool(key, value);
    } else if (value is double) {
      await prefs.setDouble(key, value);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('إعدادات إمكانية الوصول')),
      body: ListView(
        padding: EdgeInsets.all(BrandSpacing.lg),
        children: [
          // Header
          Padding(
            padding: EdgeInsets.all(BrandSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.accessibility_new_rounded,
                  size: 48,
                  color: Theme.of(context).colorScheme.primary,
                ),
                SizedBox(height: BrandSpacing.md),
                Text(
                  'إمكانية الوصول',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                SizedBox(height: BrandSpacing.sm),
                Text(
                  'خصص التطبيق ليناسب احتياجاتك',
                  style: Theme.of(context).textTheme.bodyMedium
                      ?.copyWith(color: Theme.of(context).colorScheme.outline),
                ),
              ],
            ),
          ),

          SizedBox(height: BrandSpacing.lg),

          // Visual Settings
          _buildSection(
            title: 'الإعدادات البصرية',
            icon: Icons.visibility_rounded,
            children: [
              AccessibleListTile(
                title: const Text('تقليل الحركة'),
                subtitle: const Text('تقليل الرسوم المتحركة والتأثيرات'),
                trailing: AccessibleSwitch(
                  value: _reduceMotion,
                  onChanged: (value) {
                    setState(() => _reduceMotion = value);
                    _saveSetting('reduce_motion', value);
                  },
                  semanticLabel: 'تقليل الحركة',
                ),
                semanticLabel:
                    'تقليل الحركة. ${_reduceMotion ? "مفعل" : "غير مفعل"}',
              ),
              AccessibleListTile(
                title: const Text('تباين عالي'),
                subtitle: const Text('زيادة التباين بين الألوان'),
                trailing: AccessibleSwitch(
                  value: _highContrast,
                  onChanged: (value) {
                    setState(() => _highContrast = value);
                    _saveSetting('high_contrast', value);
                  },
                  semanticLabel: 'تباين عالي',
                ),
                semanticLabel:
                    'تباين عالي. ${_highContrast ? "مفعل" : "غير مفعل"}',
              ),
              AccessibleListTile(
                title: const Text('نص كبير'),
                subtitle: const Text('زيادة حجم الخط في التطبيق'),
                trailing: AccessibleSwitch(
                  value: _largeText,
                  onChanged: (value) {
                    setState(() => _largeText = value);
                    _saveSetting('large_text', value);
                  },
                  semanticLabel: 'نص كبير',
                ),
                semanticLabel: 'نص كبير. ${_largeText ? "مفعل" : "غير مفعل"}',
              ),
            ],
          ),

          SizedBox(height: BrandSpacing.lg),

          // Text Size Slider
          _buildSection(
            title: 'حجم النص',
            icon: Icons.format_size_rounded,
            children: [
              Padding(
                padding: EdgeInsets.all(BrandSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Semantics(
                      label: 'حجم النص: ${(_textScaleFactor * 100).toInt()}%',
                      slider: true,
                      value: _textScaleFactor.toString(),
                      child: Row(
                        children: [
                          Text(
                            'صغير',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          Expanded(
                            child: Slider(
                              value: _textScaleFactor,
                              min: 0.8,
                              max: 1.5,
                              divisions: 7,
                              label: '${(_textScaleFactor * 100).toInt()}%',
                              onChanged: (value) {
                                setState(() => _textScaleFactor = value);
                                _saveSetting('text_scale_factor', value);
                              },
                            ),
                          ),
                          Text(
                            'كبير',
                            style: Theme.of(context).textTheme.bodyLarge,
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: BrandSpacing.sm),
                    Center(
                      child: Text(
                        'مثال على النص',
                        style: Theme.of(context).textTheme.bodyLarge
                            ?.copyWith(fontSize: 16 * _textScaleFactor),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          SizedBox(height: BrandSpacing.lg),

          // Screen Reader
          _buildSection(
            title: 'قارئ الشاشة',
            icon: Icons.record_voice_over_rounded,
            children: [
              AccessibleListTile(
                title: const Text('محسّن لقارئ الشاشة'),
                subtitle: const Text('تحسين التطبيق للاستخدام مع قارئ الشاشة'),
                trailing: AccessibleSwitch(
                  value: _screenReaderOptimized,
                  onChanged: (value) {
                    setState(() => _screenReaderOptimized = value);
                    _saveSetting('screen_reader_optimized', value);
                  },
                  semanticLabel: 'محسّن لقارئ الشاشة',
                ),
                semanticLabel:
                    'محسّن لقارئ الشاشة. ${_screenReaderOptimized ? "مفعل" : "غير مفعل"}',
              ),
              Padding(
                padding: EdgeInsets.all(BrandSpacing.md),
                child: Text(
                  'عند تفعيل هذا الخيار، سيتم:\n'
                  '• إضافة تسميات توضيحية لجميع العناصر\n'
                  '• تبسيط التنقل بين الشاشات\n'
                  '• توفير تعليمات صوتية إضافية',
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: Theme.of(context).colorScheme.outline),
                ),
              ),
            ],
          ),

          SizedBox(height: BrandSpacing.lg),

          // Reset Button
          Padding(
            padding: EdgeInsets.all(BrandSpacing.md),
            child: AccessibleButton(
              onPressed: _resetSettings,
              semanticLabel: 'إعادة تعيين جميع إعدادات إمكانية الوصول',
              child: const Text('إعادة تعيين الإعدادات'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.all(BrandSpacing.md),
            child: Row(
              children: [
                Icon(icon, size: 24),
                SizedBox(width: BrandSpacing.sm),
                Text(title, style: Theme.of(context).textTheme.titleMedium),
              ],
            ),
          ),
          const Divider(height: 1),
          ...children,
        ],
      ),
    );
  }

  Future<void> _resetSettings() async {
    setState(() {
      _reduceMotion = false;
      _highContrast = false;
      _largeText = false;
      _screenReaderOptimized = false;
      _textScaleFactor = 1.0;
    });

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('reduce_motion');
    await prefs.remove('high_contrast');
    await prefs.remove('large_text');
    await prefs.remove('screen_reader_optimized');
    await prefs.remove('text_scale_factor');

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تم إعادة تعيين جميع الإعدادات')),
      );
    }
  }
}
