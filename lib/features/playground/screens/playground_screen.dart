import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../services/code_runner_engine.dart';

class PlaygroundScreen extends StatefulWidget {
  const PlaygroundScreen({super.key});

  @override
  State<PlaygroundScreen> createState() => _PlaygroundScreenState();
}

class _PlaygroundScreenState extends State<PlaygroundScreen> {
  LanguageType _selectedLang = LanguageType.dart;
  final TextEditingController _codeController = TextEditingController();
  ExecutionResult? _result;
  bool _isRunning = false;
  bool _showLogs = false;

  @override
  void initState() {
    super.initState();
    _loadTemplate(0);
  }

  void _loadTemplate(int index) {
    final templates = kCodeTemplates[_selectedLang];
    if (templates != null && templates.isNotEmpty) {
      final t = templates[index % templates.length];
      _codeController.text = t.code;
    } else {
      _codeController.text = '// ${_selectedLang.name.toUpperCase()} Kodu Yazın\n';
    }
  }

  Future<void> _runCode() async {
    setState(() {
      _isRunning = true;
      _result = null;
    });

    final res = await CodeRunnerEngine.runCode(
      code: _codeController.text,
      language: _selectedLang,
    );

    if (mounted) {
      setState(() {
        _result = res;
        _isRunning = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surfaceAlt,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded,
              color: Colors.white, size: 20),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Row(
          children: [
            Text('💻 ', style: TextStyle(fontSize: 18)),
            Text(
              'Kod Bahçesi (Playground)',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.cleaning_services_rounded,
                color: Colors.white54, size: 20),
            tooltip: 'Temizle',
            onPressed: () {
              _codeController.clear();
              setState(() => _result = null);
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Language selection tabs
          _buildLanguageSelector(),
          const SizedBox(height: 8),

          // Code editor
          Expanded(
            flex: 5,
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: const Color(0xFF1E1E2E),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              child: Stack(
                children: [
                  TextField(
                    controller: _codeController,
                    maxLines: null,
                    expands: true,
                    style: const TextStyle(
                      color: Color(0xFFE2E8F0),
                      fontFamily: 'monospace',
                      fontSize: 13.5,
                      height: 1.5,
                    ),
                    decoration: const InputDecoration(
                      contentPadding: EdgeInsets.all(16),
                      border: InputBorder.none,
                      hintText: 'Buraya kodunuzu yazın...',
                      hintStyle: TextStyle(color: Colors.white24),
                    ),
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: _TemplateMenu(
                      lang: _selectedLang,
                      onSelect: _loadTemplate,
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 12),

          // Run action bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _isRunning ? null : _runCode,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF58CC02),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      elevation: 4,
                    ),
                    icon: _isRunning
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : const Icon(Icons.play_arrow_rounded, size: 24),
                    label: Text(
                      _isRunning ? 'Çalıştırılıyor...' : 'Kodu Çalıştır',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // Console output
          Expanded(
            flex: 4,
            child: _buildConsoleOutput(),
          ),
        ],
      ),
    );
  }

  Widget _buildLanguageSelector() {
    final langs = [
      (LanguageType.dart, '🎯 Dart'),
      (LanguageType.python, '🐍 Python'),
      (LanguageType.javascript, '⚡ JS'),
      (LanguageType.kotlin, '🟣 Kotlin'),
      (LanguageType.swift, '🍊 Swift'),
      (LanguageType.sql, '🗄️ SQL'),
    ];

    return Container(
      height: 46,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: langs.length,
        itemBuilder: (context, i) {
          final item = langs[i];
          final isSelected = _selectedLang == item.$1;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(item.$2),
              selected: isSelected,
              onSelected: (_) {
                setState(() {
                  _selectedLang = item.$1;
                  _loadTemplate(0);
                  _result = null;
                });
              },
              selectedColor: AppColors.primary,
              backgroundColor: AppColors.surface,
              labelStyle: TextStyle(
                color: isSelected ? Colors.white : Colors.white60,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                fontSize: 12,
              ),
              side: BorderSide(
                color: isSelected
                    ? AppColors.primary
                    : AppColors.border,
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildConsoleOutput() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF334155)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Console Header Bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFF1E293B),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(15)),
            ),
            child: Row(
              children: [
                const Icon(Icons.terminal_rounded,
                    color: Color(0xFF38BDF8), size: 16),
                const SizedBox(width: 8),
                const Text(
                  'Konsol Çıktısı',
                  style: TextStyle(
                    color: Color(0xFFCBD5E1),
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                if (_result != null) ...[
                  Text(
                    _result!.executionTime,
                    style: const TextStyle(
                        color: Colors.white38, fontSize: 10),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: () => setState(() => _showLogs = !_showLogs),
                    child: Text(
                      _showLogs ? 'Çıktı' : 'Loglar',
                      style: const TextStyle(
                        color: Color(0xFF38BDF8),
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),

          // Console Content Body
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: SingleChildScrollView(
                child: _result == null
                    ? const Text(
                        'Kod çıktısını görmek için yukarıdaki "Kodu Çalıştır" butonuna basın.',
                        style: TextStyle(color: Colors.white38, fontSize: 12),
                      )
                    : Text(
                        _showLogs
                            ? _result!.logs.join('\n')
                            : _result!.output,
                        style: TextStyle(
                          color: _result!.isSuccess
                              ? const Color(0xFF4ADE80)
                              : const Color(0xFFF87171),
                          fontFamily: 'monospace',
                          fontSize: 12.5,
                          height: 1.4,
                        ),
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TemplateMenu extends StatelessWidget {
  final LanguageType lang;
  final ValueChanged<int> onSelect;

  const _TemplateMenu({required this.lang, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    final templates = kCodeTemplates[lang] ?? [];
    if (templates.isEmpty) return const SizedBox.shrink();

    return PopupMenuButton<int>(
      onSelected: onSelect,
      icon: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.border),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.code_rounded, color: Colors.white70, size: 14),
            SizedBox(width: 4),
            Text('Şablonlar',
                style: TextStyle(color: Colors.white70, fontSize: 11)),
          ],
        ),
      ),
      itemBuilder: (context) {
        return List.generate(
          templates.length,
          (i) => PopupMenuItem<int>(
            value: i,
            child: Text(templates[i].title,
                style: const TextStyle(fontSize: 13)),
          ),
        );
      },
    );
  }
}
