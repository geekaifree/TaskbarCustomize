import 'dart:io';
import 'package:flutter/material.dart';

void main() {
  runApp(const TaskbarCustomizeApp());
}

class TaskbarCustomizeApp extends StatelessWidget {
  const TaskbarCustomizeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Dock 定制工具',
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFF3F51B5),
        useMaterial3: true,
        brightness: Brightness.light,
      ),
      darkTheme: ThemeData(
        colorSchemeSeed: const Color(0xFF3F51B5),
        useMaterial3: true,
        brightness: Brightness.dark,
      ),
      home: const TaskbarCustomizeHome(),
    );
  }
}

class TaskbarCustomizeHome extends StatefulWidget {
  const TaskbarCustomizeHome({super.key});

  @override
  State<TaskbarCustomizeHome> createState() => _TaskbarCustomizeHomeState();
}

class _TaskbarCustomizeHomeState extends State<TaskbarCustomizeHome> {
  double _tileSize = 48.0;
  bool _magnification = false;
  double _magnificationSize = 64.0;
  String _orientation = 'bottom';
  bool _autohide = false;
  String _mineffect = 'genie';
  bool _isLoading = false;
  bool _showRecent = true;
  bool _showProcessIndicators = true;

  final List<String> _orientations = ['left', 'bottom', 'right'];
  final List<String> _mineffects = ['genie', 'scale', 'suck'];

  @override
  void initState() {
    super.initState();
    _loadCurrentSettings();
  }

  Future<void> _loadCurrentSettings() async {
    setState(() => _isLoading = true);
    try {
      final result = await Process.run('defaults', [
        'read',
        'com.apple.dock',
      ]);
      if (result.exitCode == 0) {
        final output = result.stdout as String;
        _parseSettings(output);
      }
    } catch (e) {
      _showSnackBar('读取 Dock 设置失败: $e');
    }
    setState(() => _isLoading = false);
  }

  void _parseSettings(String output) {
    final lines = output.split('\n');
    for (final line in lines) {
      final trimmed = line.trim();
      if (trimmed.startsWith('tilesize =')) {
        final val = trimmed.split('=')[1].trim().replaceAll(';', '');
        final parsed = double.tryParse(val);
        if (parsed != null) setState(() => _tileSize = parsed);
      }
      if (trimmed.startsWith('magnification =')) {
        final val = trimmed.split('=')[1].trim().replaceAll(';', '');
        setState(() => _magnification = val == '1');
      }
      if (trimmed.startsWith('largesize =')) {
        final val = trimmed.split('=')[1].trim().replaceAll(';', '');
        final parsed = double.tryParse(val);
        if (parsed != null) setState(() => _magnificationSize = parsed);
      }
      if (trimmed.startsWith('orientation =')) {
        final val = trimmed
            .split('=')[1]
            .trim()
            .replaceAll(';', '')
            .replaceAll('"', '');
        setState(() => _orientation = val);
      }
      if (trimmed.startsWith('autohide =')) {
        final val = trimmed.split('=')[1].trim().replaceAll(';', '');
        setState(() => _autohide = val == '1');
      }
      if (trimmed.startsWith('mineffect =')) {
        final val = trimmed
            .split('=')[1]
            .trim()
            .replaceAll(';', '')
            .replaceAll('"', '');
        setState(() => _mineffect = val);
      }
      if (trimmed.startsWith('show-recents =')) {
        final val = trimmed.split('=')[1].trim().replaceAll(';', '');
        setState(() => _showRecent = val == '1');
      }
      if (trimmed.startsWith('show-process-indicators =')) {
        final val = trimmed.split('=')[1].trim().replaceAll(';', '');
        setState(() => _showProcessIndicators = val == '1');
      }
    }
  }

  Future<void> _applySettings() async {
    setState(() => _isLoading = true);
    try {
      await _writeSetting('tilesize', _tileSize.toInt().toString());
      await _writeSetting('magnification', _magnification ? '1' : '0');
      await _writeSetting('largesize', _magnificationSize.toInt().toString());
      await _writeSetting('orientation', '"$_orientation"');
      await _writeSetting('autohide', _autohide ? '1' : '0');
      await _writeSetting('mineffect', '"$_mineffect"');
      await _writeSetting('show-recents', _showRecent ? '1' : '0');
      await _writeSetting(
          'show-process-indicators', _showProcessIndicators ? '1' : '0');

      // Restart Dock
      await Process.run('killall', ['Dock']);
      _showSnackBar('Dock 设置已应用，Dock 已重启');
    } catch (e) {
      _showSnackBar('应用设置失败: $e');
    }
    setState(() => _isLoading = false);
  }

  Future<void> _writeSetting(String key, String value) async {
    await Process.run('defaults', [
      'write',
      'com.apple.dock',
      key,
      value,
    ]);
  }

  Future<void> _resetToDefaults() async {
    setState(() => _isLoading = true);
    try {
      await _writeSetting('tilesize', '48');
      await _writeSetting('magnification', '0');
      await _writeSetting('largesize', '64');
      await _writeSetting('orientation', '"bottom"');
      await _writeSetting('autohide', '0');
      await _writeSetting('mineffect', '"genie"');
      await _writeSetting('show-recents', '1');
      await _writeSetting('show-process-indicators', '1');

      await Process.run('killall', ['Dock']);

      setState(() {
        _tileSize = 48.0;
        _magnification = false;
        _magnificationSize = 64.0;
        _orientation = 'bottom';
        _autohide = false;
        _mineffect = 'genie';
        _showRecent = true;
        _showProcessIndicators = true;
      });

      _showSnackBar('已恢复默认设置');
    } catch (e) {
      _showSnackBar('重置失败: $e');
    }
    setState(() => _isLoading = false);
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), duration: const Duration(seconds: 2)),
    );
  }

  String _getOrientationLabel(String value) {
    switch (value) {
      case 'left':
        return '左侧';
      case 'bottom':
        return '底部';
      case 'right':
        return '右侧';
      default:
        return value;
    }
  }

  String _getMineffectLabel(String value) {
    switch (value) {
      case 'genie':
        return '精灵效果';
      case 'scale':
        return '缩放效果';
      case 'suck':
        return '吸入效果';
      default:
        return value;
    }
  }

  IconData _getOrientationIcon(String value) {
    switch (value) {
      case 'left':
        return Icons.arrow_back;
      case 'bottom':
        return Icons.arrow_downward;
      case 'right':
        return Icons.arrow_forward;
      default:
        return Icons.help;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dock 定制工具'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: '重新读取',
            onPressed: _loadCurrentSettings,
          ),
          IconButton(
            icon: const Icon(Icons.restore),
            tooltip: '恢复默认',
            onPressed: _resetToDefaults,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionTitle('图标大小'),
                  _buildTileSizeSlider(),
                  const SizedBox(height: 24),
                  _buildSectionTitle('放大效果'),
                  _buildMagnificationToggle(),
                  if (_magnification) _buildMagnificationSlider(),
                  const SizedBox(height: 24),
                  _buildSectionTitle('Dock 位置'),
                  _buildOrientationSelector(),
                  const SizedBox(height: 24),
                  _buildSectionTitle('自动隐藏'),
                  _buildAutohideToggle(),
                  const SizedBox(height: 24),
                  _buildSectionTitle('最小化效果'),
                  _buildMineffectSelector(),
                  const SizedBox(height: 24),
                  _buildSectionTitle('其他选项'),
                  _buildOtherOptions(),
                  const SizedBox(height: 32),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _applySettings,
                      icon: const Icon(Icons.save),
                      label: const Text('应用设置并重启 Dock'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        backgroundColor: const Color(0xFF3F51B5),
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildCurrentValuesCard(),
                ],
              ),
            ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
      ),
    );
  }

  Widget _buildTileSizeSlider() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('小'),
                Text(
                  '${_tileSize.toInt()} px',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF3F51B5),
                      ),
                ),
                const Text('大'),
              ],
            ),
            Slider(
              value: _tileSize,
              min: 16,
              max: 128,
              divisions: 112,
              activeColor: const Color(0xFF3F51B5),
              onChanged: (v) => setState(() => _tileSize = v),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMagnificationToggle() {
    return Card(
      child: SwitchListTile(
        title: const Text('启用放大效果'),
        subtitle: const Text('鼠标悬停时放大图标'),
        value: _magnification,
        activeColor: const Color(0xFF3F51B5),
        onChanged: (v) => setState(() => _magnification = v),
      ),
    );
  }

  Widget _buildMagnificationSlider() {
    return Card(
      margin: const EdgeInsets.only(top: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('放大尺寸'),
                Text(
                  '${_magnificationSize.toInt()} px',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF3F51B5),
                      ),
                ),
              ],
            ),
            Slider(
              value: _magnificationSize,
              min: 32,
              max: 128,
              divisions: 96,
              activeColor: const Color(0xFF3F51B5),
              onChanged: (v) => setState(() => _magnificationSize = v),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOrientationSelector() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: _orientations.map((o) {
            final isSelected = _orientation == o;
            return InkWell(
              onTap: () => setState(() => _orientation = o),
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                decoration: BoxDecoration(
                  color: isSelected
                      ? const Color(0xFF3F51B5).withValues(alpha: 0.1)
                      : null,
                  border: Border.all(
                    color: isSelected
                        ? const Color(0xFF3F51B5)
                        : Colors.grey.shade300,
                    width: isSelected ? 2 : 1,
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    Icon(
                      _getOrientationIcon(o),
                      color:
                          isSelected ? const Color(0xFF3F51B5) : Colors.grey,
                      size: 32,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _getOrientationLabel(o),
                      style: TextStyle(
                        color:
                            isSelected ? const Color(0xFF3F51B5) : Colors.grey,
                        fontWeight:
                            isSelected ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildAutohideToggle() {
    return Card(
      child: SwitchListTile(
        title: const Text('自动隐藏 Dock'),
        subtitle: const Text('不使用时自动隐藏 Dock 栏'),
        value: _autohide,
        activeColor: const Color(0xFF3F51B5),
        onChanged: (v) => setState(() => _autohide = v),
      ),
    );
  }

  Widget _buildMineffectSelector() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: _mineffects.map((e) {
            return RadioListTile<String>(
              title: Text(_getMineffectLabel(e)),
              value: e,
              groupValue: _mineffect,
              activeColor: const Color(0xFF3F51B5),
              onChanged: (v) {
                if (v != null) setState(() => _mineffect = v);
              },
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildOtherOptions() {
    return Card(
      child: Column(
        children: [
          SwitchListTile(
            title: const Text('显示最近使用的应用'),
            subtitle: const Text('在 Dock 中显示最近使用的应用区域'),
            value: _showRecent,
            activeColor: const Color(0xFF3F51B5),
            onChanged: (v) => setState(() => _showRecent = v),
          ),
          const Divider(height: 1),
          SwitchListTile(
            title: const Text('显示应用运行指示器'),
            subtitle: const Text('在运行中的应用下方显示小圆点'),
            value: _showProcessIndicators,
            activeColor: const Color(0xFF3F51B5),
            onChanged: (v) => setState(() => _showProcessIndicators = v),
          ),
        ],
      ),
    );
  }

  Widget _buildCurrentValuesCard() {
    return Card(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '当前设置预览',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            _buildValueRow('图标大小', '${_tileSize.toInt()} px'),
            _buildValueRow('放大效果', _magnification ? '开启' : '关闭'),
            if (_magnification)
              _buildValueRow('放大尺寸', '${_magnificationSize.toInt()} px'),
            _buildValueRow('Dock 位置', _getOrientationLabel(_orientation)),
            _buildValueRow('自动隐藏', _autohide ? '开启' : '关闭'),
            _buildValueRow('最小化效果', _getMineffectLabel(_mineffect)),
            _buildValueRow('最近应用', _showRecent ? '显示' : '隐藏'),
            _buildValueRow(
                '运行指示器', _showProcessIndicators ? '显示' : '隐藏'),
          ],
        ),
      ),
    );
  }

  Widget _buildValueRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}
