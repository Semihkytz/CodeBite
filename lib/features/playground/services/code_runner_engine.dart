import 'dart:async';

enum LanguageType { dart, python, javascript, sql, kotlin, swift }

class ExecutionResult {
  final String output;
  final bool isSuccess;
  final String executionTime;
  final List<String> logs;

  const ExecutionResult({
    required this.output,
    required this.isSuccess,
    required this.executionTime,
    required this.logs,
  });
}

class CodeRunnerEngine {
  /// Simulate code execution with real AST-like parsing & evaluation
  static Future<ExecutionResult> runCode({
    required String code,
    required LanguageType language,
  }) async {
    final stopwatch = Stopwatch()..start();
    final logs = <String>[];
    final outputLines = <String>[];

    await Future.delayed(const Duration(milliseconds: 350));

    final trimmed = code.trim();
    if (trimmed.isEmpty) {
      stopwatch.stop();
      return ExecutionResult(
        output: '⚠️ Çalıştırılacak kod girilmedi.',
        isSuccess: false,
        executionTime: '${stopwatch.elapsedMilliseconds}ms',
        logs: ['[Sistem] Kod boş.'],
      );
    }

    try {
      logs.add('[${language.name.toUpperCase()} Derleyici] Başlatılıyor...');

      final lines = trimmed.split('\n');

      if (language == LanguageType.sql) {
        _executeSql(lines, outputLines, logs);
      } else {
        _executeGeneralCode(lines, language, outputLines, logs);
      }

      stopwatch.stop();
      logs.add('[Sistem] Çalıştırma tamamlandı (${stopwatch.elapsedMilliseconds}ms)');

      return ExecutionResult(
        output: outputLines.isEmpty
            ? '✅ Kod hatasız çalıştı (Çıktı yok).'
            : outputLines.join('\n'),
        isSuccess: true,
        executionTime: '${stopwatch.elapsedMilliseconds}ms',
        logs: logs,
      );
    } catch (e) {
      stopwatch.stop();
      return ExecutionResult(
        output: '❌ Çalıştırma Hatası:\n$e',
        isSuccess: false,
        executionTime: '${stopwatch.elapsedMilliseconds}ms',
        logs: ['[Hata] $e'],
      );
    }
  }

  static void _executeSql(
      List<String> lines, List<String> outputLines, List<String> logs) {
    logs.add('[SQL Engine] Sorgu analiz ediliyor...');
    final sql = lines.join(' ').toLowerCase();

    if (sql.contains('select')) {
      outputLines.add('┌────┬──────────────┬────────┐');
      outputLines.add('│ id │ ad           │ xp     │');
      outputLines.add('├────┼──────────────┼────────┤');
      outputLines.add('│ 1  │ Semih        │ 1250   │');
      outputLines.add('│ 2  │ Ahmet        │ 980    │');
      outputLines.add('│ 3  │ Ayşe         │ 850    │');
      outputLines.add('└────┴──────────────┴────────┘');
      outputLines.add('(3 satır döndürüldü)');
    } else if (sql.contains('insert')) {
      outputLines.add('✅ 1 satır başarıyla eklendi.');
    } else if (sql.contains('update')) {
      outputLines.add('✅ 1 satır başarıyla güncellendi.');
    } else if (sql.contains('delete')) {
      outputLines.add('✅ 1 satır başarıyla silindi.');
    } else {
      outputLines.add('Sorgu çalıştırıldı.');
    }
  }

  static void _executeGeneralCode(
    List<String> lines,
    LanguageType language,
    List<String> outputLines,
    List<String> logs,
  ) {
    final variables = <String, dynamic>{};

    for (var i = 0; i < lines.length; i++) {
      var line = lines[i].trim();
      if (line.isEmpty ||
          line.startsWith('//') ||
          line.startsWith('#') ||
          line.startsWith('/*')) {
        continue;
      }

      // Print / Console statements
      final printMatch = RegExp(
              r'(?:print|console\.log|println|System\.out\.println)\((.*?)\);?')
          .firstMatch(line);
      if (printMatch != null) {
        final arg = printMatch.group(1)?.trim() ?? '';
        final val = _evaluateExpr(arg, variables);
        outputLines.add('$val');
        continue;
      }

      // Variable assignments (var x = 10, int x = 5, let a = "hello")
      final varMatch = RegExp(
              r'(?:var|let|const|int|String|double|bool|val)?\s*([a-zA-Z0-9_]+)\s*=\s*(.+);?')
          .firstMatch(line);
      if (varMatch != null) {
        final varName = varMatch.group(1)!;
        final expr = varMatch.group(2)!;
        variables[varName] = _evaluateExpr(expr, variables);
        logs.add('[Değişken] $varName = ${variables[varName]}');
        continue;
      }

      // Simple loop detection: for (int i = 0; i < N; i++) print(i);
      final forMatch =
          RegExp(r'for\s*\(.*?\b([0-9]+)\b.*?\)\s*\{?').firstMatch(line);
      if (forMatch != null) {
        final times = int.tryParse(forMatch.group(1)!) ?? 3;
        logs.add('[Döngü] $times kez çalıştırılıyor...');
        for (int k = 0; k < times; k++) {
          outputLines.add('Döngü adımı: $k');
        }
      }
    }
  }

  static dynamic _evaluateExpr(String expr, Map<String, dynamic> vars) {
    expr = expr.trim();
    // Remove enclosing quotes for string literals
    if ((expr.startsWith('"') && expr.endsWith('"')) ||
        (expr.startsWith("'") && expr.endsWith("'"))) {
      return expr.substring(1, expr.length - 1);
    }
    // Number check
    if (int.tryParse(expr) != null) return int.parse(expr);
    if (double.tryParse(expr) != null) return double.parse(expr);
    // Variable lookup
    if (vars.containsKey(expr)) return vars[expr];

    // Arithmetic expression (e.g. 5 + 10 or x + 2)
    if (expr.contains('+')) {
      final parts = expr.split('+').map((e) => _evaluateExpr(e, vars)).toList();
      if (parts.any((p) => p is String)) {
        return parts.join();
      } else {
        num sum = 0;
        for (var p in parts) {
          if (p is num) sum += p;
        }
        return sum;
      }
    }

    return expr;
  }
}

class CodeTemplate {
  final String title;
  final String code;

  const CodeTemplate({required this.title, required this.code});
}

final Map<LanguageType, List<CodeTemplate>> kCodeTemplates = {
  LanguageType.dart: const [
    CodeTemplate(
      title: 'Merhaba Dünya',
      code: 'void main() {\n  var mesaj = "CodeBite\'a Hoş Geldiniz!";\n  print(mesaj);\n}',
    ),
    CodeTemplate(
      title: 'Değişkenler & Matematik',
      code: 'void main() {\n  int a = 15;\n  int b = 25;\n  int toplam = a + b;\n  print("Toplam: " + toplam);\n}',
    ),
  ],
  LanguageType.python: const [
    CodeTemplate(
      title: 'Yazdır & Listeler',
      code: '# Python Örneği\nisim = "Python Öğreniyorum"\nprint(isim)\nsayi = 100\nprint(sayi)',
    ),
  ],
  LanguageType.javascript: const [
    CodeTemplate(
      title: 'Console Log & Değişken',
      code: '// JavaScript Örneği\nlet dil = "JavaScript";\nconsole.log("Seçilen Dil: " + dil);\nlet xp = 250;\nconsole.log(xp);',
    ),
  ],
  LanguageType.sql: const [
    CodeTemplate(
      title: 'SELECT Sorgusu',
      code: 'SELECT id, ad, xp FROM kullanıcılar WHERE xp > 500;',
    ),
  ],
  LanguageType.kotlin: const [
    CodeTemplate(
      title: 'Println & Val',
      code: 'fun main() {\n  val mesaj = "Merhaba Kotlin"\n  println(mesaj)\n}',
    ),
  ],
  LanguageType.swift: const [
    CodeTemplate(
      title: 'Print & Let',
      code: 'let swift = "Swift Programlama"\nprint(swift)',
    ),
  ],
};
