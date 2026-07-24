import '../models/chapter_model.dart';
import '../models/question_model.dart';

// ═══════════════════════════════════════════════════════════════════════════
//  DART TRACK
// ═══════════════════════════════════════════════════════════════════════════

// ─── Chapter 1: Temel Programlama ─────────────────────────────────────────

const List<QuestionModel> kDartLessons = [
  QuestionModel(
    id: 'dart_L1',
    topic: 'Dart Değişkenleri',
    theoryText:
        "Dart dilinde metinleri saklamak için String, tam sayıları saklamak "
        "için int kullanılır. Her satırın sonuna ';' konmalıdır.",
    questionTitle: "Değişkenleri doğru sözdizimi ile sıraya koy.",
    correctOrder: ["String", "isim", "=", "'Ali';", "int", "notu", "=", "95;"],
    scrambledBlocks: [
      "int", "notu", "String", "=", "'Ali';", "95;", "isim", "="
    ],
    hintText:
        "Dart'ta: 'Tür isim = değer;' — tür önce, noktalı virgül sonda!",
    explanationHint:
        "Dart'ta değişken sırası: tür (String/int) → isim → '=' → değer → ';'.",
    xpReward: 50,
  ),
  QuestionModel(
    id: 'dart_L1_type',
    topic: 'Dart Değişkenleri — Yazma',
    theoryText:
        "Dart'ta bir String değişken tanımlamak için önce tipi, sonra ismi, "
        "sonra '=' ve değeri yazarsın. Satır sonuna ';' koyulur.",
    questionTitle: "Aşağıdaki kodu tamamla: 'Ali' değerini tutan 'isim' değişkeni.",
    correctOrder: [],
    scrambledBlocks: [],
    hintText: "String isim = 'Ali';",
    explanationHint: "String tipi metin değerleri tutar. Değer tek tırnak içine alınır.",
    xpReward: 60,
    questionType: QuestionType.typeAnswer,
    typeAnswerCorrect: "String isim = 'Ali';",
  ),
  QuestionModel(
    id: 'dart_L2',
    topic: 'Koşullu İfadeler (If-Else)',
    theoryText:
        "If-else yapısı, bir koşulun doğru ya da yanlış olmasına göre "
        "farklı kod bloklarını çalıştırır. '>=' büyük veya eşit anlamına gelir.",
    questionTitle:
        "Yaşa göre 'Yetişkin' veya 'Genç' yazan if-else bloğu oluştur.",
    correctOrder: [
      "int yas = 18;",
      "if (yas >= 18)",
      "print('Yetişkin');",
      "else",
      "print('Genç');",
    ],
    scrambledBlocks: [
      "else",
      "int yas = 18;",
      "print('Genç');",
      "if (yas >= 18)",
      "print('Yetişkin');",
    ],
    hintText:
        "Önce değişkeni tanımla, sonra if koşulunu yaz.",
    explanationHint:
        "Dart if-else: değişken → if (koşul) → print(...); → else → print(...);.",
    xpReward: 75,
  ),
  QuestionModel(
    id: 'dart_L3',
    topic: 'For Döngüsü',
    theoryText:
        "For döngüsü bir kod bloğunu belirli sayıda tekrarlar. "
        "Üç bölümden oluşur: başlangıç (int i=0), koşul (i<3) ve artış adımı (i++).",
    questionTitle: "'Hello' metnini 3 kez ekrana yazdıran for döngüsü yaz.",
    correctOrder: ["for", "int i = 0;", "i < 3;", "i++", "print('Hello');"],
    scrambledBlocks: [
      "i < 3;",
      "print('Hello');",
      "int i = 0;",
      "for",
      "i++",
    ],
    hintText: "For döngüsü: 'for' → başlangıç → koşul → artış → komut.",
    explanationHint:
        "Dart for: 'for' → 'int i = 0;' → 'i < 3;' → 'i++' → 'print(...);'.",
    xpReward: 100,
  ),
];

// ─── Chapter 2: Fonksiyonlar ───────────────────────────────────────────────

const List<QuestionModel> kDartChapter2Lessons = [
  QuestionModel(
    id: 'dart_L4',
    topic: 'Fonksiyon Tanımlama',
    theoryText:
        "Fonksiyonlar tekrar kullanılabilir kod bloklarıdır. "
        "'void' anahtar kelimesi fonksiyonun değer döndürmediğini belirtir. "
        "Fonksiyon adından sonra () ve içine işlemler yazılır.",
    questionTitle:
        "Ekrana 'Kodlama eğlencelidir!' yazan fonksiyonu tanımlayıp çağır.",
    correctOrder: [
      "void mesajYaz()",
      "{",
      "print('Kodlama eğlencelidir!');",
      "}",
      "mesajYaz();",
    ],
    scrambledBlocks: [
      "mesajYaz();",
      "}",
      "print('Kodlama eğlencelidir!');",
      "{",
      "void mesajYaz()",
    ],
    hintText: "Önce 'void isim()' ile tanımla, sonra 'isim();' ile çağır.",
    explanationHint:
        "Fonksiyon sırası: void + isim + () → { → içerik → } → fonksiyonu çağır.",
    xpReward: 90,
  ),
  QuestionModel(
    id: 'dart_L4_type',
    topic: 'void Fonksiyon — Yazma',
    theoryText:
        "void kelimesi fonksiyonun geriye değer döndürmediğini belirtir. "
        "Fonksiyon ismi küçük harfle başlar ve camelCase yazılır.",
    questionTitle: "'Merhaba!' yazdıran 'yazdir' adlı void fonksiyonu tanımla (sadece imza satırı).",
    correctOrder: [],
    scrambledBlocks: [],
    hintText: "void yazdir()",
    explanationHint: "void anahtar kelimesi → fonksiyon adı → () parantez.",
    xpReward: 80,
    questionType: QuestionType.typeAnswer,
    typeAnswerCorrect: "void yazdir()",
  ),
  QuestionModel(
    id: 'dart_L5',
    topic: 'Parametreli Fonksiyon',
    theoryText:
        "Parametreler fonksiyona dışarıdan veri göndermenin yoludur. "
        "Parametre tipi ve adı parantez içine yazılır: void fonk(String isim).",
    questionTitle:
        "İsim parametresi alan ve 'Merhaba, Ali!' yazan fonksiyon oluştur.",
    correctOrder: [
      "void selamla(String isim)",
      "{",
      "print('Merhaba, ' + isim + '!');",
      "}",
    ],
    scrambledBlocks: [
      "{",
      "void selamla(String isim)",
      "}",
      "print('Merhaba, ' + isim + '!');",
    ],
    hintText: "Parametre tipi String olmalı, isim değişken gibi içeride kullanılır.",
    explanationHint:
        "Parametreli fonksiyon: void isim(Tip param) { print(param); }.",
    xpReward: 100,
  ),
  QuestionModel(
    id: 'dart_L6',
    topic: 'Geri Dönüş Değeri',
    theoryText:
        "Değer döndüren fonksiyonlar 'void' yerine dönüş tipini yazar. "
        "'return' komutu sonucu geri gönderir. "
        "Örneğin int döndüren fonksiyon: int topla(int a, int b) {...}",
    questionTitle: "İki sayıyı toplayıp sonucu döndüren fonksiyonu yaz.",
    correctOrder: [
      "int topla(int a, int b)",
      "{",
      "return a + b;",
      "}",
      "print(topla(3, 7));",
    ],
    scrambledBlocks: [
      "return a + b;",
      "{",
      "print(topla(3, 7));",
      "int topla(int a, int b)",
      "}",
    ],
    hintText:
        "'void' yerine 'int' yaz, içeride 'return' ile değeri gönder.",
    explanationHint:
        "Return fonksiyonu: int topla(int a, int b) → { → return a + b; → } → kullan.",
    xpReward: 120,
  ),
];

// ─── Chapter 3: Listeler & Map (Premium) ──────────────────────────────────

const List<QuestionModel> kDartChapter3Lessons = [
  QuestionModel(
    id: 'dart_L7',
    topic: 'Liste Oluşturma',
    theoryText:
        "List<Tip> ile liste oluşturulur. Elemanlar köşeli parantez içinde, "
        "virgülle ayrılarak yazılır. İlk elemana [0] indeksiyle erişilir.",
    questionTitle: "Meyve listesi oluştur ve ilk elemanı yazdır.",
    correctOrder: [
      "List<String>",
      "meyveler",
      "=",
      "['Elma', 'Armut', 'Muz'];",
      "print(meyveler[0]);",
    ],
    scrambledBlocks: [
      "print(meyveler[0]);",
      "['Elma', 'Armut', 'Muz'];",
      "meyveler",
      "List<String>",
      "=",
    ],
    hintText: "List<String> ile başla, köşeli parantez içine elemanları yaz.",
    explanationHint:
        "Liste tanımı: List<String> isim = ['...', '...']; ardından erişim: liste[0].",
    xpReward: 110,
  ),
  QuestionModel(
    id: 'dart_L8',
    topic: 'Liste Metodları',
    theoryText:
        ".add() listenin sonuna eleman ekler. "
        ".length listenin eleman sayısını döndürür. "
        ".remove() belirtilen elemanı listeden çıkarır.",
    questionTitle: "Boş listeye sayılar ekle ve uzunluğu yazdır.",
    correctOrder: [
      "List<int> sayilar = [];",
      "sayilar.add(10);",
      "sayilar.add(25);",
      "sayilar.add(37);",
      "print(sayilar.length);",
    ],
    scrambledBlocks: [
      "sayilar.add(25);",
      "print(sayilar.length);",
      "sayilar.add(37);",
      "List<int> sayilar = [];",
      "sayilar.add(10);",
    ],
    hintText: "Önce boş liste oluştur, add() ile doldur, length ile say.",
    explanationHint:
        "Liste metodları: List<int> boş = []; → .add() ile ekle → .length ile say.",
    xpReward: 120,
  ),
  QuestionModel(
    id: 'dart_L9',
    topic: 'For-Each Döngüsü',
    theoryText:
        "'for (var eleman in liste)' yapısı listenin her elemanını "
        "sırasıyla işler. Eleman tipi belirtilmesi kodu daha okunabilir yapar.",
    questionTitle: "Dil listesinin her elemanını ekrana yazdır.",
    correctOrder: [
      "List<String> diller = ['Dart', 'Python'];",
      "for",
      "(String dil",
      "in diller)",
      "print(dil);",
    ],
    scrambledBlocks: [
      "(String dil",
      "for",
      "List<String> diller = ['Dart', 'Python'];",
      "print(dil);",
      "in diller)",
    ],
    hintText: "for → (tip değişken → in liste) → komut sırasını takip et.",
    explanationHint:
        "For-each: List tanımla → for → (String dil → in diller) → print(dil).",
    xpReward: 130,
  ),
];

// ─── Chapter 4: Nesne Yönelimli (Premium) — Coming Soon ───────────────────

const List<QuestionModel> kDartChapter4Lessons = [];

// ═══════════════════════════════════════════════════════════════════════════
//  PYTHON TRACK
// ═══════════════════════════════════════════════════════════════════════════

// ─── Chapter 1: Temel Programlama ─────────────────────────────────────────

const List<QuestionModel> kPythonLessons = [
  QuestionModel(
    id: 'py_L1',
    topic: 'Python Değişkenleri',
    theoryText:
        "Python dilinde değişken tanımlarken veri tipi belirtmeye gerek yoktur. "
        "Doğrudan atama yapılır. Satır sonuna ';' konmaz.",
    questionTitle: "Python sözdizimi ile değişkenleri doğru sıraya koy.",
    correctOrder: ["isim", "=", "'Ali'", "notu", "=", "95"],
    scrambledBlocks: ["notu", "=", "isim", "'Ali'", "95", "="],
    hintText:
        "Python'da: sadece 'isim = değer' — tür yok, noktalı virgül yok!",
    explanationHint:
        "Python'da değişken tanımı: sadece 'isim = değer'. Tip belirtme gerekmez.",
    xpReward: 50,
  ),
  QuestionModel(
    id: 'py_L1_type',
    topic: 'Python Değişkenleri — Yazma',
    theoryText:
        "Python'da değişken tanımlamak çok basittir: sadece isim = değer yazarsın. "
        "Tür belirtmek gerekmez, noktalı virgül koymak gerekmez.",
    questionTitle: "'Ali' değerini tutan 'isim' adlı Python değişkenini yaz.",
    correctOrder: [],
    scrambledBlocks: [],
    hintText: "isim = 'Ali'",
    explanationHint: "Python'da tip belirtmeden doğrudan atama yapılır.",
    xpReward: 55,
    questionType: QuestionType.typeAnswer,
    typeAnswerCorrect: "isim = 'Ali'",
  ),
  QuestionModel(
    id: 'py_L2',
    topic: 'Koşullu İfadeler (If-Else)',
    theoryText:
        "Python'da if-else koşulun sonuna ':' koyularak oluşturulur. "
        "Alt bloklar 4 boşluk girintileme ile yazılır. Parantez zorunlu değil.",
    questionTitle:
        "Yaşa göre 'Yetişkin' veya 'Genç' yazan if-else bloğu oluştur.",
    correctOrder: [
      "yas = 18",
      "if yas >= 18:",
      "print('Yetişkin')",
      "else:",
      "print('Genç')",
    ],
    scrambledBlocks: [
      "else:",
      "yas = 18",
      "print('Genç')",
      "if yas >= 18:",
      "print('Yetişkin')",
    ],
    hintText: "Python'da koşul parantez olmadan yazılır ve ':' ile biter.",
    explanationHint:
        "Python if-else: değişken → 'if koşul:' → print → 'else:' → print.",
    xpReward: 75,
  ),
  QuestionModel(
    id: 'py_L3',
    topic: 'For Döngüsü',
    theoryText:
        "Python'da for döngüsü 'for değişken in range(n):' şeklinde yazılır. "
        "range(3) → 0, 1, 2 değerlerini üretir ve döngüyü 3 kez çalıştırır.",
    questionTitle: "'Hello' metnini 3 kez ekrana yazdıran for döngüsü yaz.",
    correctOrder: ["for", "i", "in", "range(3):", "print('Hello')"],
    scrambledBlocks: ["in", "print('Hello')", "for", "range(3):", "i"],
    hintText: "Python for: 'for değişken in range(n):' ardından komut.",
    explanationHint:
        "Python for: 'for' → değişken (i) → 'in' → 'range(3):' → 'print(...)'.",
    xpReward: 100,
  ),
];

// ─── Chapter 2: Fonksiyonlar ───────────────────────────────────────────────

const List<QuestionModel> kPythonChapter2Lessons = [
  QuestionModel(
    id: 'py_L4',
    topic: 'Fonksiyon Tanımlama',
    theoryText:
        "Python'da fonksiyonlar 'def' anahtar kelimesiyle tanımlanır. "
        "Fonksiyon adından sonra () ve ':' gelir. "
        "İçerik 4 boşluk girintilenerek yazılır.",
    questionTitle:
        "Ekrana 'Kodlama eğlencelidir!' yazan fonksiyonu tanımlayıp çağır.",
    correctOrder: [
      "def mesajyaz():",
      "print('Kodlama eğlencelidir!')",
      "mesajyaz()",
    ],
    scrambledBlocks: [
      "mesajyaz()",
      "print('Kodlama eğlencelidir!')",
      "def mesajyaz():",
    ],
    hintText: "'def isim():' ile başla, içeriği girintile, ardından çağır.",
    explanationHint:
        "Python fonksiyon: def isim(): → print(...) → isim() ile çağır.",
    xpReward: 90,
  ),
  QuestionModel(
    id: 'py_L4_type',
    topic: 'def Fonksiyon — Yazma',
    theoryText:
        "Python'da fonksiyon tanımı 'def' ile başlar. "
        "İsimden sonra parantez ve iki nokta üst üste ':' gelir.",
    questionTitle: "'selam' adlı Python fonksiyonunun tanım satırını yaz.",
    correctOrder: [],
    scrambledBlocks: [],
    hintText: "def selam():",
    explanationHint: "def → fonksiyon adı → () → : şeklinde yazılır.",
    xpReward: 75,
    questionType: QuestionType.typeAnswer,
    typeAnswerCorrect: "def selam():",
  ),
  QuestionModel(
    id: 'py_L5',
    topic: 'Parametreli Fonksiyon',
    theoryText:
        "Python'da parametreler tip belirtmeden yazılır. "
        "'def fonksiyon(parametre):' yeterlidir. "
        "Parametre fonksiyon içinde normal değişken gibi kullanılır.",
    questionTitle: "İsim parametresi alan ve 'Merhaba!' yazan fonksiyon yaz.",
    correctOrder: [
      "def selamla(isim):",
      "print('Merhaba, ' + isim + '!')",
      "selamla('Semih')",
    ],
    scrambledBlocks: [
      "selamla('Semih')",
      "def selamla(isim):",
      "print('Merhaba, ' + isim + '!')",
    ],
    hintText: "def ile tanımla, parametreyi doğrudan kullan, sonra çağır.",
    explanationHint:
        "Parametreli fonksiyon: def selamla(isim): → print(isim) → selamla('...').",
    xpReward: 100,
  ),
  QuestionModel(
    id: 'py_L6',
    topic: 'Geri Dönüş Değeri',
    theoryText:
        "Python'da 'return' ile değer döndürülür. "
        "Tip belirtmeye gerek yoktur, herhangi bir değer döndürülebilir. "
        "Döndürülen değer değişkene atanabilir veya direkt kullanılabilir.",
    questionTitle: "İki sayıyı toplayıp sonucu döndüren fonksiyon yaz.",
    correctOrder: [
      "def topla(a, b):",
      "return a + b",
      "sonuc = topla(3, 7)",
      "print(sonuc)",
    ],
    scrambledBlocks: [
      "return a + b",
      "sonuc = topla(3, 7)",
      "def topla(a, b):",
      "print(sonuc)",
    ],
    hintText: "def → return → sonucu değişkene ata → yazdır sırasını takip et.",
    explanationHint:
        "Return: def topla(a,b): → return a+b → sonuc = topla(3,7) → print(sonuc).",
    xpReward: 120,
  ),
];

// ─── Chapter 3: Listeler (Premium) ────────────────────────────────────────

const List<QuestionModel> kPythonChapter3Lessons = [
  QuestionModel(
    id: 'py_L7',
    topic: 'Liste Oluşturma',
    theoryText:
        "Python'da listeler köşeli parantezle oluşturulur. "
        "Elemanlar virgülle ayrılır. "
        "İlk elemana [0] ile, uzunluğa len() fonksiyonu ile erişilir.",
    questionTitle: "Meyve listesi oluştur, ilk elemanı ve uzunluğu yazdır.",
    correctOrder: [
      "meyveler",
      "=",
      "['Elma', 'Armut', 'Muz']",
      "print(meyveler[0])",
      "print(len(meyveler))",
    ],
    scrambledBlocks: [
      "print(len(meyveler))",
      "['Elma', 'Armut', 'Muz']",
      "meyveler",
      "print(meyveler[0])",
      "=",
    ],
    hintText: "Liste = [...], indeks ile eriş, len() ile uzunluğu bul.",
    explanationHint:
        "Python liste: isim = ['...'] → print(isim[0]) → print(len(isim)).",
    xpReward: 110,
  ),
  QuestionModel(
    id: 'py_L8',
    topic: 'Liste Metodları',
    theoryText:
        ".append() listenin sonuna eleman ekler. "
        "len() listenin eleman sayısını döndürür. "
        ".remove() belirtilen değeri listeden çıkarır.",
    questionTitle: "Boş listeye sayılar ekle ve listeleyi yazdır.",
    correctOrder: [
      "sayilar = []",
      "sayilar.append(10)",
      "sayilar.append(25)",
      "sayilar.append(37)",
      "print(sayilar)",
    ],
    scrambledBlocks: [
      "sayilar.append(25)",
      "print(sayilar)",
      "sayilar.append(37)",
      "sayilar = []",
      "sayilar.append(10)",
    ],
    hintText: "Boş liste → append() ile doldur → print ile göster.",
    explanationHint:
        "Python liste metodları: [] → .append() ile ekle → print(liste) ile göster.",
    xpReward: 120,
  ),
  QuestionModel(
    id: 'py_L9',
    topic: 'For-Each Döngüsü',
    theoryText:
        "'for eleman in liste:' yapısı listenin her elemanını sırasıyla işler. "
        "Bu yapı, liste ne kadar uzun olursa olsun tüm elemanları dolaşır.",
    questionTitle: "Dil listesinin her elemanını ekrana yazdır.",
    correctOrder: [
      "diller = ['Python', 'Dart', 'JS']",
      "for",
      "dil",
      "in diller:",
      "print(dil)",
    ],
    scrambledBlocks: [
      "in diller:",
      "for",
      "diller = ['Python', 'Dart', 'JS']",
      "print(dil)",
      "dil",
    ],
    hintText: "diller listesini tanımla, for dil in diller: ile dön.",
    explanationHint:
        "Python for-each: liste tanımla → for dil → in diller: → print(dil).",
    xpReward: 130,
  ),
];

// ─── Chapter 4: OOP (Premium) — Coming Soon ───────────────────────────────

const List<QuestionModel> kPythonChapter4Lessons = [];

// ═══════════════════════════════════════════════════════════════════════════
//  JAVASCRIPT TRACK
// ═══════════════════════════════════════════════════════════════════════════

// ─── Chapter 1: Temel Programlama ─────────────────────────────────────────

const List<QuestionModel> kJsLessons = [
  QuestionModel(
    id: 'js_L1',
    topic: 'JS Değişkenler (let & const)',
    theoryText:
        "JavaScript'te değişken tanımlamak için 'let' veya 'const' kullanılır. "
        "'let' değeri sonradan değiştirilebilen, 'const' ise sabit değişkenler içindir. "
        "Tip belirtmeye gerek yoktur.",
    questionTitle: "let ile değiştirilemeyen 'const' değişkeni doğru sıraya koy.",
    correctOrder: ["const", "isim", "=", "'Ali';"],
    scrambledBlocks: ["=", "const", "'Ali';", "isim"],
    hintText: "const → isim → = → değer → ; sırasını takip et.",
    explanationHint:
        "JS'te sabit değişken: const isim = 'değer'; şeklinde tanımlanır.",
    xpReward: 50,
  ),
  QuestionModel(
    id: 'js_L1_type',
    topic: 'JS let Değişken — Yazma',
    theoryText:
        "'let' ile tanımlanan değişkenler daha sonra değiştirilebilir. "
        "JS'te tip yazmak gerekmez, sadece let, isim ve değer yeterlidir.",
    questionTitle: "5 değerini tutan 'sayi' adlı let değişkenini yaz.",
    correctOrder: [],
    scrambledBlocks: [],
    hintText: "let sayi = 5;",
    explanationHint: "let anahtar kelimesi → değişken adı → = → değer → ;",
    xpReward: 55,
    questionType: QuestionType.typeAnswer,
    typeAnswerCorrect: "let sayi = 5;",
  ),
  QuestionModel(
    id: 'js_L2',
    topic: 'Fonksiyon Tanımlama',
    theoryText:
        "JavaScript'te fonksiyonlar 'function' anahtar kelimesiyle tanımlanır. "
        "İçerik süslü parantez {} içine yazılır. "
        "console.log() ile ekrana yazdırma yapılır.",
    questionTitle: "'Merhaba!' yazan bir JS fonksiyonu oluştur.",
    correctOrder: [
      "function selamla()",
      "{",
      "console.log('Merhaba!');",
      "}",
      "selamla();",
    ],
    scrambledBlocks: [
      "{",
      "selamla();",
      "console.log('Merhaba!');",
      "function selamla()",
      "}",
    ],
    hintText: "function → isim() → { → içerik → } → çağır.",
    explanationHint:
        "JS fonksiyon: function isim() { console.log(...); } ardından isim();",
    xpReward: 80,
  ),
  QuestionModel(
    id: 'js_L3',
    topic: 'If-Else Koşul',
    theoryText:
        "JavaScript'te if-else Dart'a çok benzer. "
        "Koşul parantez içine alınır. Bloklar süslü parantez {} ile çevrilir.",
    questionTitle: "Sayının pozitif mi negatif mi olduğunu yazdır.",
    correctOrder: [
      "let x = 10;",
      "if (x > 0)",
      "console.log('Pozitif');",
      "else",
      "console.log('Negatif');",
    ],
    scrambledBlocks: [
      "console.log('Negatif');",
      "if (x > 0)",
      "let x = 10;",
      "else",
      "console.log('Pozitif');",
    ],
    hintText: "Önce değişkeni tanımla, sonra if (koşul) → else sırasını takip et.",
    explanationHint:
        "JS if-else: let x = 10; → if (x > 0) → console.log → else → console.log.",
    xpReward: 90,
  ),
  QuestionModel(
    id: 'js_L4',
    topic: 'Array (Dizi)',
    theoryText:
        "JavaScript'te diziler köşeli parantezle oluşturulur, tıpkı Python'daki gibi. "
        ".length ile uzunluk, [0] ile ilk elemana erişilir.",
    questionTitle: "Renk dizisi oluştur ve ilk rengi yazdır.",
    correctOrder: [
      "const renkler",
      "=",
      "['Kırmızı', 'Mavi', 'Yeşil'];",
      "console.log(renkler[0]);",
    ],
    scrambledBlocks: [
      "['Kırmızı', 'Mavi', 'Yeşil'];",
      "console.log(renkler[0]);",
      "=",
      "const renkler",
    ],
    hintText: "const → isim → = → [...] → console.log ile eriş.",
    explanationHint:
        "JS dizi: const isim = ['...', '...']; ardından isim[0] ile erişim.",
    xpReward: 100,
  ),
];

// ─── Chapter 2: Fonksiyonlar & ES6 ────────────────────────────────────────

const List<QuestionModel> kJsChapter2Lessons = [
  QuestionModel(
    id: 'js_L5',
    topic: 'Arrow Function',
    theoryText:
        "ES6 ile gelen arrow function sözdizimi daha kısa fonksiyon yazımı sağlar. "
        "'const isim = (param) => { ... }' şeklinde kullanılır. "
        "'function' kelimesine gerek kalmaz.",
    questionTitle: "İki sayıyı toplayan arrow function oluştur.",
    correctOrder: [
      "const topla",
      "=",
      "(a, b)",
      "=>",
      "a + b;",
    ],
    scrambledBlocks: [
      "(a, b)",
      "a + b;",
      "const topla",
      "=>",
      "=",
    ],
    hintText: "const isim = (parametreler) => sonuç; sırasını takip et.",
    explanationHint:
        "Arrow function: const isim = (a, b) => a + b; — tek satır return.",
    xpReward: 110,
  ),
  QuestionModel(
    id: 'js_L5_type',
    topic: 'Arrow Function — Yazma',
    theoryText:
        "Arrow function'larda süslü paranteze gerek olmadan tek satırda "
        "sonuç döndürülebilir. Bu 'implicit return' olarak bilinir.",
    questionTitle: "Bir sayının karesini döndüren 'kare' adlı arrow function'ı yaz.",
    correctOrder: [],
    scrambledBlocks: [],
    hintText: "const kare = (x) => x * x;",
    explanationHint: "const kare = (x) => x * x; — x'i alır, x*x döndürür.",
    xpReward: 100,
    questionType: QuestionType.typeAnswer,
    typeAnswerCorrect: "const kare = (x) => x * x;",
  ),
  QuestionModel(
    id: 'js_L6',
    topic: 'Template Literal',
    theoryText:
        "Template literal backtick (`) işareti ile oluşturulur. "
        "Değişkenler \${değişken} sözdizimi ile string içine gömülür. "
        "Bu, string birleştirmeden çok daha okunabilir kod sağlar.",
    questionTitle: "İsim değişkenini kullanan bir selamlama mesajı oluştur.",
    correctOrder: [
      "const isim = 'Semih';",
      "const mesaj",
      "=",
      "`Merhaba, \${isim}!`;",
      "console.log(mesaj);",
    ],
    scrambledBlocks: [
      "`Merhaba, \${isim}!`;",
      "const mesaj",
      "console.log(mesaj);",
      "const isim = 'Semih';",
      "=",
    ],
    hintText: "Backtick ile açıp kapat, değişkeni \${} içine yaz.",
    explanationHint:
        "Template literal: const mesaj = `Merhaba, \${isim}!`; — değişkeni içine göm.",
    xpReward: 120,
  ),
  QuestionModel(
    id: 'js_L7',
    topic: 'forEach Döngüsü',
    theoryText:
        "JavaScript dizileri üzerinde forEach() metodu ile dönülebilir. "
        "forEach bir callback fonksiyon alır ve her eleman için onu çağırır.",
    questionTitle: "Sayı dizisindeki her elemanı yazdır.",
    correctOrder: [
      "const sayilar = [1, 2, 3];",
      "sayilar.forEach(",
      "(sayi)",
      "=>",
      "console.log(sayi)",
      ");",
    ],
    scrambledBlocks: [
      "sayilar.forEach(",
      "(sayi)",
      "console.log(sayi)",
      "const sayilar = [1, 2, 3];",
      ");",
      "=>",
    ],
    hintText: "dizi.forEach((eleman) => console.log(eleman)); sırasını takip et.",
    explanationHint:
        "forEach: dizi.forEach((eleman) => console.log(eleman)); şeklinde kullanılır.",
    xpReward: 130,
  ),
];

// ─── Chapter 3 & 4 (Premium) ───────────────────────────────────────────────

const List<QuestionModel> kJsChapter3Lessons = [];
const List<QuestionModel> kJsChapter4Lessons = [];

// ═══════════════════════════════════════════════════════════════════════════
//  KOTLIN TRACK
// ═══════════════════════════════════════════════════════════════════════════

// ─── Chapter 1: Temel Programlama ─────────────────────────────────────────

const List<QuestionModel> kKotlinLessons = [
  QuestionModel(
    id: 'kt_L1',
    topic: 'Kotlin val & var',
    theoryText:
        "Kotlin'de değiştirilemeyen değişkenler için 'val', "
        "değiştirilebilen için 'var' kullanılır. "
        "Tip belirtmek opsiyoneldir, Kotlin tipi otomatik çıkarsar.",
    questionTitle: "Sabit 'isim' değişkenini doğru sıraya koy.",
    correctOrder: ["val", "isim", "=", "\"Ali\""],
    scrambledBlocks: ["\"Ali\"", "isim", "val", "="],
    hintText: "val → isim → = → değer sırasını kullan.",
    explanationHint: "Kotlin'de val isim = \"değer\" — noktalı virgül zorunlu değil.",
    xpReward: 50,
  ),
  QuestionModel(
    id: 'kt_L1_type',
    topic: 'Kotlin var — Yazma',
    theoryText:
        "'var' ile tanımlanan değişkenler sonradan değiştirilebilir. "
        "Kotlin'de string değerler çift tırnak içine alınır.",
    questionTitle: "'Merhaba' değerini tutan 'mesaj' adlı var değişkenini yaz.",
    correctOrder: [],
    scrambledBlocks: [],
    hintText: 'var mesaj = "Merhaba"',
    explanationHint: 'var → değişken adı → = → "değer" şeklinde yazılır.',
    xpReward: 55,
    questionType: QuestionType.typeAnswer,
    typeAnswerCorrect: 'var mesaj = "Merhaba"',
  ),
  QuestionModel(
    id: 'kt_L2',
    topic: 'println Fonksiyonu',
    theoryText:
        "Kotlin'de ekrana yazdırmak için println() kullanılır. "
        "String şablonlarda \$değişken sözdizimi ile değişken gömülebilir. "
        "Bu Python f-string'ine veya JS template literal'a benzer.",
    questionTitle: "İsim değişkenini kullanan bir selamlama yazdır.",
    correctOrder: [
      "val isim = \"Kotlin\"",
      "println(",
      "\"Merhaba, \$isim!\"",
      ")",
    ],
    scrambledBlocks: [
      "println(",
      "\"Merhaba, \$isim!\"",
      "val isim = \"Kotlin\"",
      ")",
    ],
    hintText: "val ile tanımla, println içinde \$isim ile kullan.",
    explanationHint:
        "Kotlin string şablonu: println(\"Merhaba, \$isim!\") — \$ ile değişken gömülür.",
    xpReward: 80,
  ),
  QuestionModel(
    id: 'kt_L3',
    topic: 'when İfadesi',
    theoryText:
        "Kotlin'in 'when' ifadesi, diğer dillerdeki switch-case'e benzer ama çok daha güçlüdür. "
        "Her dal '->' operatörüyle belirtilir. 'else' varsayılan dal için kullanılır.",
    questionTitle: "Notu harf notuna çeviren when ifadesi yaz.",
    correctOrder: [
      "val not = 85",
      "when (not)",
      "{",
      "in 90..100 -> println(\"A\")",
      "in 80..89 -> println(\"B\")",
      "else -> println(\"C\")",
      "}",
    ],
    scrambledBlocks: [
      "when (not)",
      "in 80..89 -> println(\"B\")",
      "{",
      "val not = 85",
      "else -> println(\"C\")",
      "}",
      "in 90..100 -> println(\"A\")",
    ],
    hintText: "val → when (değişken) → { → dallar → else → }.",
    explanationHint:
        "Kotlin when: when(değer) { koşul -> sonuç; else -> varsayılan }",
    xpReward: 120,
  ),
  QuestionModel(
    id: 'kt_L4',
    topic: 'Kotlin Listesi',
    theoryText:
        "Kotlin'de değiştirilemez liste için listOf(), "
        "değiştirilebilir liste için mutableListOf() kullanılır. "
        ".size ile uzunluk, [0] ile ilk elemana erişilir.",
    questionTitle: "Sayı listesi oluştur ve boyutunu yazdır.",
    correctOrder: [
      "val sayilar",
      "=",
      "listOf(1, 2, 3, 4, 5)",
      "println(sayilar.size)",
    ],
    scrambledBlocks: [
      "listOf(1, 2, 3, 4, 5)",
      "val sayilar",
      "println(sayilar.size)",
      "=",
    ],
    hintText: "val isim = listOf(...) → println(isim.size) sırasını kullan.",
    explanationHint:
        "Kotlin listOf: val sayilar = listOf(1, 2, 3); → sayilar.size ile boyut.",
    xpReward: 100,
  ),
];

// ─── Chapter 2: Fonksiyonlar ───────────────────────────────────────────────

const List<QuestionModel> kKotlinChapter2Lessons = [
  QuestionModel(
    id: 'kt_L5',
    topic: 'fun Tanımlama',
    theoryText:
        "Kotlin'de fonksiyonlar 'fun' anahtar kelimesiyle tanımlanır. "
        "Dönüş tipi belirtilmezse 'Unit' (void benzeri) varsayılır. "
        "Parametre tipi ':' ile belirtilir: fun isim(param: Tip).",
    questionTitle: "Selamlama yapan bir Kotlin fonksiyonu oluştur.",
    correctOrder: [
      "fun selamla(isim: String)",
      "{",
      "println(\"Merhaba, \$isim!\")",
      "}",
      "selamla(\"Kotlin\")",
    ],
    scrambledBlocks: [
      "println(\"Merhaba, \$isim!\")",
      "selamla(\"Kotlin\")",
      "}",
      "fun selamla(isim: String)",
      "{",
    ],
    hintText: "fun → isim(param: Tip) → { → içerik → } → çağır.",
    explanationHint:
        "Kotlin fun: fun isim(param: Tip) { println(...) } → isim(değer)",
    xpReward: 110,
  ),
  QuestionModel(
    id: 'kt_L5_type',
    topic: 'fun — Yazma',
    theoryText:
        "Kotlin'de fonksiyon dönüş tipi ':' ile belirtilir. "
        "Örneğin Int döndüren bir fonksiyon: fun topla(a: Int, b: Int): Int",
    questionTitle: "İki Int alan ve Int döndüren 'topla' fonksiyonunun imzasını yaz.",
    correctOrder: [],
    scrambledBlocks: [],
    hintText: "fun topla(a: Int, b: Int): Int",
    explanationHint: "fun → isim → (param: Tip, param: Tip) → : DönüşTipi",
    xpReward: 100,
    questionType: QuestionType.typeAnswer,
    typeAnswerCorrect: "fun topla(a: Int, b: Int): Int",
  ),
  QuestionModel(
    id: 'kt_L6',
    topic: 'Return Değeri',
    theoryText:
        "Kotlin fonksiyonları tek satırlık expression body sözdizimini destekler. "
        "'=' kullanıldığında return tipi ve return kelimesi otomatik çıkarsar.",
    questionTitle: "İki sayının toplamını döndüren fonksiyon yaz.",
    correctOrder: [
      "fun topla(a: Int, b: Int): Int",
      "=",
      "a + b",
      "println(topla(3, 7))",
    ],
    scrambledBlocks: [
      "a + b",
      "println(topla(3, 7))",
      "=",
      "fun topla(a: Int, b: Int): Int",
    ],
    hintText: "fun imza = ifade → çağır sırasını takip et.",
    explanationHint:
        "Kotlin expression body: fun topla(a: Int, b: Int): Int = a + b",
    xpReward: 130,
  ),
  QuestionModel(
    id: 'kt_L7',
    topic: 'for Döngüsü',
    theoryText:
        "Kotlin'de for döngüsü 'for (i in 1..5)' şeklinde range üzerinde döner. "
        "'1..5' 1'den 5'e kadar (dahil) anlamına gelir. "
        "'until' kullanılırsa son değer hariç tutulur.",
    questionTitle: "1'den 5'e kadar sayıları yazdır.",
    correctOrder: [
      "for",
      "(i in 1..5)",
      "{",
      "println(i)",
      "}",
    ],
    scrambledBlocks: [
      "(i in 1..5)",
      "println(i)",
      "{",
      "for",
      "}",
    ],
    hintText: "for (i in range) { içerik } sırasını takip et.",
    explanationHint:
        "Kotlin for: for (i in 1..5) { println(i) } — 1'den 5'e kadar döner.",
    xpReward: 110,
  ),
];

// ─── Chapter 3 & 4 (Premium) ───────────────────────────────────────────────

const List<QuestionModel> kKotlinChapter3Lessons = [];
const List<QuestionModel> kKotlinChapter4Lessons = [];

// ═══════════════════════════════════════════════════════════════════════════
//  SWIFT TRACK (PREMIUM)
// ═══════════════════════════════════════════════════════════════════════════

// ─── Chapter 1: Temel Programlama ─────────────────────────────────────────

const List<QuestionModel> kSwiftLessons = [
  QuestionModel(
    id: 'sw_L1',
    topic: 'Swift let & var',
    theoryText:
        "Swift'te değiştirilemez sabitler için 'let', "
        "değiştirilebilen değişkenler için 'var' kullanılır. "
        "Swift güçlü tip sistemine sahiptir ama tip çıkarımı (inference) yapar.",
    questionTitle: "Sabit 'isim' değişkenini Swift ile tanımla.",
    correctOrder: ["let", "isim", "=", "\"Swift\""],
    scrambledBlocks: ["=", "\"Swift\"", "let", "isim"],
    hintText: "let → isim → = → değer sırası.",
    explanationHint: "Swift'te let isim = \"değer\" — Kotlin'e çok benzer!",
    xpReward: 50,
  ),
  QuestionModel(
    id: 'sw_L1_type',
    topic: 'Swift var — Yazma',
    theoryText:
        "Swift'te var ile değiştirilebilen değişkenler tanımlanır. "
        "Tip belirtmek opsiyoneldir, Swift tipi otomatik anlar.",
    questionTitle: "42 değerini tutan 'sayi' adlı var değişkenini yaz.",
    correctOrder: [],
    scrambledBlocks: [],
    hintText: "var sayi = 42",
    explanationHint: "var → değişken adı → = → sayısal değer",
    xpReward: 55,
    questionType: QuestionType.typeAnswer,
    typeAnswerCorrect: "var sayi = 42",
  ),
  QuestionModel(
    id: 'sw_L2',
    topic: 'print Fonksiyonu',
    theoryText:
        "Swift'te ekrana yazdırmak için print() kullanılır. "
        "String interpolation için \\(değişken) sözdizimi kullanılır. "
        "Bu Kotlin'deki \$değişken ile aynı işi yapar.",
    questionTitle: "İsim değişkenini içeren bir mesaj yazdır.",
    correctOrder: [
      "let isim = \"Swift\"",
      "print(\"Merhaba,",
      "\\(isim)!\")",
    ],
    scrambledBlocks: [
      "\\(isim)!\")",
      "let isim = \"Swift\"",
      "print(\"Merhaba,",
    ],
    hintText: "let ile tanımla, print içinde \\(isim) sözdizimini kullan.",
    explanationHint:
        "Swift interpolation: print(\"Merhaba, \\(isim)!\") — \\ işareti ile değişken gömülür.",
    xpReward: 80,
  ),
  QuestionModel(
    id: 'sw_L3',
    topic: 'if-else Koşul',
    theoryText:
        "Swift'te if-else koşulda parantez opsiyoneldir ama süslü parantez zorunludur. "
        "Bu diğer dillerden en önemli farkıdır.",
    questionTitle: "Sayının pozitif olup olmadığını kontrol eden if-else yaz.",
    correctOrder: [
      "let x = 10",
      "if x > 0 {",
      "print(\"Pozitif\")",
      "} else {",
      "print(\"Negatif\")",
      "}",
    ],
    scrambledBlocks: [
      "} else {",
      "if x > 0 {",
      "print(\"Negatif\")",
      "let x = 10",
      "}",
      "print(\"Pozitif\")",
    ],
    hintText: "let → if koşul { → içerik → } else { → içerik → }",
    explanationHint:
        "Swift if-else: if koşul { ... } else { ... } — parantez opsiyonel.",
    xpReward: 90,
  ),
  QuestionModel(
    id: 'sw_L4',
    topic: 'Swift Array',
    theoryText:
        "Swift'te diziler köşeli parantezle oluşturulur. "
        "count özelliği uzunluğu verir (Python'un len() yerine). "
        "append() ile eleman eklenir ama 'var' ile tanımlanmış olmalıdır.",
    questionTitle: "Meyve dizisi oluştur ve eleman sayısını yazdır.",
    correctOrder: [
      "let meyveler",
      "=",
      "[\"Elma\", \"Armut\", \"Muz\"]",
      "print(meyveler.count)",
    ],
    scrambledBlocks: [
      "print(meyveler.count)",
      "=",
      "[\"Elma\", \"Armut\", \"Muz\"]",
      "let meyveler",
    ],
    hintText: "let → isim → = → [...] → .count ile uzunluk.",
    explanationHint:
        "Swift dizi: let dizi = [\"a\", \"b\"]; → dizi.count ile uzunluk.",
    xpReward: 100,
  ),
];

// ─── Chapter 2: Fonksiyonlar ───────────────────────────────────────────────

const List<QuestionModel> kSwiftChapter2Lessons = [
  QuestionModel(
    id: 'sw_L5',
    topic: 'func Tanımlama',
    theoryText:
        "Swift'te fonksiyonlar 'func' anahtar kelimesiyle tanımlanır. "
        "Parametre tipi ':' ile, dönüş tipi '->' ile belirtilir. "
        "func isim(param: Tip) -> DönüşTipi { ... }",
    questionTitle: "İki sayıyı toplayan bir Swift fonksiyonu yaz.",
    correctOrder: [
      "func topla(a: Int, b: Int) -> Int",
      "{",
      "return a + b",
      "}",
      "print(topla(a: 3, b: 7))",
    ],
    scrambledBlocks: [
      "return a + b",
      "func topla(a: Int, b: Int) -> Int",
      "print(topla(a: 3, b: 7))",
      "{",
      "}",
    ],
    hintText: "func → imza → { → return → } → çağır (parametre etiketiyle).",
    explanationHint:
        "Swift func: func topla(a: Int, b: Int) -> Int { return a + b }",
    xpReward: 120,
  ),
  QuestionModel(
    id: 'sw_L5_type',
    topic: 'func — Yazma',
    theoryText:
        "Swift'te fonksiyon dönüş tipi '->' ile belirtilir. "
        "Parametreler çağrılırken etiketiyle (label) birlikte verilir.",
    questionTitle: "String döndüren 'selamla' fonksiyonunun imzasını yaz.",
    correctOrder: [],
    scrambledBlocks: [],
    hintText: "func selamla(isim: String) -> String",
    explanationHint: "func → isim → (param: Tip) → -> DönüşTipi",
    xpReward: 100,
    questionType: QuestionType.typeAnswer,
    typeAnswerCorrect: "func selamla(isim: String) -> String",
  ),
  QuestionModel(
    id: 'sw_L6',
    topic: 'for-in Döngüsü',
    theoryText:
        "Swift'te for-in döngüsü Python'a çok benzer. "
        "'for eleman in dizi' şeklinde kullanılır. "
        "Range için 1...5 (dahil) veya 1..<5 (hariç) sözdizimi kullanılır.",
    questionTitle: "Dizi elemanlarını yazdıran for-in döngüsü oluştur.",
    correctOrder: [
      "let renkler = [\"Kırmızı\", \"Mavi\"]",
      "for renk in renkler",
      "{",
      "print(renk)",
      "}",
    ],
    scrambledBlocks: [
      "for renk in renkler",
      "print(renk)",
      "}",
      "let renkler = [\"Kırmızı\", \"Mavi\"]",
      "{",
    ],
    hintText: "let dizi → for eleman in dizi { → print → }",
    explanationHint:
        "Swift for-in: for renk in renkler { print(renk) } — Python gibi!",
    xpReward: 110,
  ),
];

// ─── Chapter 3 & 4 (Premium) ───────────────────────────────────────────────

const List<QuestionModel> kSwiftChapter3Lessons = [];
const List<QuestionModel> kSwiftChapter4Lessons = [];

// ═══════════════════════════════════════════════════════════════════════════
//  SQL TRACK (PREMIUM)
// ═══════════════════════════════════════════════════════════════════════════

// ─── Chapter 1: Temel Sorgular ─────────────────────────────────────────────

const List<QuestionModel> kSqlLessons = [
  QuestionModel(
    id: 'sql_L1',
    topic: 'SELECT Sorgusu',
    theoryText:
        "SQL'de veritabanından veri çekmek için SELECT kullanılır. "
        "'*' tüm sütunları getirir. FROM ile hangi tablodan alınacağı belirtilir. "
        "SQL büyük/küçük harf duyarsızdır ama konvansiyonel olarak büyük yazılır.",
    questionTitle: "'kullanicilar' tablosundaki tüm veriyi getir.",
    correctOrder: ["SELECT", "*", "FROM", "kullanicilar;"],
    scrambledBlocks: ["FROM", "kullanicilar;", "*", "SELECT"],
    hintText: "SELECT → sütun(lar) → FROM → tablo adı → ;",
    explanationHint:
        "Temel SQL: SELECT * FROM tablo; — * tüm sütunlar anlamına gelir.",
    xpReward: 60,
  ),
  QuestionModel(
    id: 'sql_L1_type',
    topic: 'SELECT — Yazma',
    theoryText:
        "SELECT sorgusu SQL'in en temel komutudur. "
        "Belirli sütunlar seçmek için * yerine sütun adlarını kullanırsın.",
    questionTitle: "'urunler' tablosundan tüm verileri getiren sorguyu yaz.",
    correctOrder: [],
    scrambledBlocks: [],
    hintText: "SELECT * FROM urunler;",
    explanationHint: "SELECT → * → FROM → tablo adı → noktalı virgül",
    xpReward: 65,
    questionType: QuestionType.typeAnswer,
    typeAnswerCorrect: "SELECT * FROM urunler;",
  ),
  QuestionModel(
    id: 'sql_L2',
    topic: 'WHERE Koşulu',
    theoryText:
        "WHERE koşulu SELECT sorgusunu filtreler. "
        "Metin değerleri tek tırnak içine alınır. "
        "Karşılaştırma operatörleri: =, >, <, >=, <=, <> (eşit değil).",
    questionTitle: "Adı 'Ali' olan kullanıcıları getir.",
    correctOrder: [
      "SELECT", "*",
      "FROM", "kullanicilar",
      "WHERE", "ad = 'Ali';",
    ],
    scrambledBlocks: [
      "FROM",
      "WHERE",
      "SELECT",
      "ad = 'Ali';",
      "*",
      "kullanicilar",
    ],
    hintText: "SELECT → * → FROM → tablo → WHERE → koşul;",
    explanationHint:
        "SQL WHERE: SELECT * FROM kullanicilar WHERE ad = 'Ali'; — filtreleme.",
    xpReward: 80,
  ),
  QuestionModel(
    id: 'sql_L3',
    topic: 'ORDER BY Sıralama',
    theoryText:
        "ORDER BY sonuçları sıralar. "
        "ASC (ascending) küçükten büyüğe, DESC (descending) büyükten küçüğe sıralar. "
        "Varsayılan sıralama ASC'dir.",
    questionTitle: "Ürünleri fiyata göre pahalıdan ucuza sırala.",
    correctOrder: [
      "SELECT", "*",
      "FROM", "urunler",
      "ORDER BY", "fiyat", "DESC;",
    ],
    scrambledBlocks: [
      "FROM",
      "SELECT",
      "urunler",
      "ORDER BY",
      "DESC;",
      "*",
      "fiyat",
    ],
    hintText: "SELECT → FROM → tablo → ORDER BY → sütun → DESC/ASC;",
    explanationHint:
        "SQL ORDER BY: SELECT * FROM urunler ORDER BY fiyat DESC; — pahalıdan ucuza.",
    xpReward: 100,
  ),
  QuestionModel(
    id: 'sql_L4',
    topic: 'COUNT Fonksiyonu',
    theoryText:
        "COUNT() bir sorgunun kaç satır döndürdüğünü sayar. "
        "COUNT(*) tüm satırları sayar. "
        "AS ile sonuca takma ad (alias) verilebilir.",
    questionTitle: "Tablodaki toplam kullanıcı sayısını bul.",
    correctOrder: [
      "SELECT",
      "COUNT(*)",
      "AS toplam",
      "FROM",
      "kullanicilar;",
    ],
    scrambledBlocks: [
      "FROM",
      "AS toplam",
      "kullanicilar;",
      "SELECT",
      "COUNT(*)",
    ],
    hintText: "SELECT → COUNT(*) → AS takma_ad → FROM → tablo;",
    explanationHint:
        "SQL COUNT: SELECT COUNT(*) AS toplam FROM kullanicilar;",
    xpReward: 110,
  ),
];

// ─── Chapter 2: Veri Manipülasyonu ────────────────────────────────────────

const List<QuestionModel> kSqlChapter2Lessons = [
  QuestionModel(
    id: 'sql_L5',
    topic: 'INSERT INTO',
    theoryText:
        "INSERT INTO komutu tabloya yeni satır ekler. "
        "Sütun adları parantez içinde, değerler VALUES kelimesinden sonra verilir. "
        "Metin değerleri tek tırnak içine alınır.",
    questionTitle: "kullanicilar tablosuna yeni kullanıcı ekle.",
    correctOrder: [
      "INSERT INTO",
      "kullanicilar",
      "(ad, yas)",
      "VALUES",
      "('Semih', 25);",
    ],
    scrambledBlocks: [
      "VALUES",
      "(ad, yas)",
      "kullanicilar",
      "INSERT INTO",
      "('Semih', 25);",
    ],
    hintText: "INSERT INTO → tablo → (sütunlar) → VALUES → (değerler);",
    explanationHint:
        "SQL INSERT: INSERT INTO tablo (sütun1, sütun2) VALUES (değer1, değer2);",
    xpReward: 100,
  ),
  QuestionModel(
    id: 'sql_L5_type',
    topic: 'INSERT — Yazma',
    theoryText:
        "INSERT INTO komutunu ezberlemenin en iyi yolu pratik yapmaktır. "
        "Sütun listesi opsiyoneldir ama tüm sütunlara değer vermek zorunludur.",
    questionTitle: "urunler tablosuna 'Kalem' adlı ürün ekleyen tek satır sorgu yaz.",
    correctOrder: [],
    scrambledBlocks: [],
    hintText: "INSERT INTO urunler (ad) VALUES ('Kalem');",
    explanationHint: "INSERT INTO → tablo → (sütun) → VALUES → ('değer');",
    xpReward: 90,
    questionType: QuestionType.typeAnswer,
    typeAnswerCorrect: "INSERT INTO urunler (ad) VALUES ('Kalem');",
  ),
  QuestionModel(
    id: 'sql_L6',
    topic: 'UPDATE Komutu',
    theoryText:
        "UPDATE komutu mevcut satırları günceller. "
        "SET ile hangi sütunun ne olacağı belirtilir. "
        "WHERE olmadan TÜM satırlar güncellenir — dikkatli ol!",
    questionTitle: "id'si 1 olan kullanıcının adını 'Ahmet' yap.",
    correctOrder: [
      "UPDATE", "kullanicilar",
      "SET", "ad = 'Ahmet'",
      "WHERE", "id = 1;",
    ],
    scrambledBlocks: [
      "SET",
      "WHERE",
      "UPDATE",
      "ad = 'Ahmet'",
      "id = 1;",
      "kullanicilar",
    ],
    hintText: "UPDATE → tablo → SET → sütun = değer → WHERE → koşul;",
    explanationHint:
        "SQL UPDATE: UPDATE tablo SET sütun = değer WHERE koşul;",
    xpReward: 120,
  ),
  QuestionModel(
    id: 'sql_L7',
    topic: 'DELETE Komutu',
    theoryText:
        "DELETE FROM komutu tablodaki satırları siler. "
        "WHERE olmadan TÜM satırlar silinir — büyük tehlike! "
        "Silme işlemi geri alınamaz, dikkatli kullan.",
    questionTitle: "id'si 5 olan kullanıcıyı sil.",
    correctOrder: [
      "DELETE FROM",
      "kullanicilar",
      "WHERE",
      "id = 5;",
    ],
    scrambledBlocks: [
      "WHERE",
      "DELETE FROM",
      "id = 5;",
      "kullanicilar",
    ],
    hintText: "DELETE FROM → tablo → WHERE → koşul;",
    explanationHint:
        "SQL DELETE: DELETE FROM tablo WHERE koşul; — WHERE olmadan HEPSİ silinir!",
    xpReward: 110,
  ),
];

// ─── Chapter 3 & 4 (Premium) ───────────────────────────────────────────────

const List<QuestionModel> kSqlChapter3Lessons = [];
const List<QuestionModel> kSqlChapter4Lessons = [];

// ═══════════════════════════════════════════════════════════════════════════
//  CHAPTER DEFINITIONS
// ═══════════════════════════════════════════════════════════════════════════

final List<Chapter> kDartChapters = [
  Chapter(
    id: 'dart_ch1',
    number: 1,
    title: 'DART TEMELLERİ',
    subtitle: 'Değişkenler, Koşullar, Döngüler',
    emoji: '🎯',
    lessons: kDartLessons,
  ),
  Chapter(
    id: 'dart_ch2',
    number: 2,
    title: 'FONKSİYONLAR',
    subtitle: 'Metodlar, Parametreler, Return',
    emoji: '⚙️',
    lessons: kDartChapter2Lessons,
  ),
  Chapter(
    id: 'dart_ch3',
    number: 3,
    title: 'LİSTELER & KOLEKSIYONLAR',
    subtitle: 'List, Map, Metodlar',
    emoji: '📦',
    lessons: kDartChapter3Lessons,
    requiresPremium: true,
  ),
  Chapter(
    id: 'dart_ch4',
    number: 4,
    title: 'NESNE YÖNELİMLİ',
    subtitle: 'Sınıflar, Kalıtım, Kapsülleme',
    emoji: '🏗️',
    lessons: kDartChapter4Lessons,
    requiresPremium: true,
  ),
];

final List<Chapter> kPythonChapters = [
  Chapter(
    id: 'py_ch1',
    number: 1,
    title: 'PYTHON TEMELLERİ',
    subtitle: 'Değişkenler, Koşullar, Döngüler',
    emoji: '🐍',
    lessons: kPythonLessons,
  ),
  Chapter(
    id: 'py_ch2',
    number: 2,
    title: 'FONKSİYONLAR',
    subtitle: 'def, Parametreler, return',
    emoji: '⚙️',
    lessons: kPythonChapter2Lessons,
  ),
  Chapter(
    id: 'py_ch3',
    number: 3,
    title: 'LİSTELER & KOLEKSIYONLAR',
    subtitle: 'list, append, for-each',
    emoji: '📦',
    lessons: kPythonChapter3Lessons,
    requiresPremium: true,
  ),
  Chapter(
    id: 'py_ch4',
    number: 4,
    title: 'NESNE YÖNELİMLİ',
    subtitle: 'class, __init__, Kalıtım',
    emoji: '🏗️',
    lessons: kPythonChapter4Lessons,
    requiresPremium: true,
  ),
];

final List<Chapter> kJsChapters = [
  Chapter(
    id: 'js_ch1',
    number: 1,
    title: 'JS TEMELLERİ',
    subtitle: 'let, const, Fonksiyonlar',
    emoji: '🌐',
    lessons: kJsLessons,
  ),
  Chapter(
    id: 'js_ch2',
    number: 2,
    title: 'ES6 & MODERN JS',
    subtitle: 'Arrow Functions, Template Literals',
    emoji: '⚡',
    lessons: kJsChapter2Lessons,
  ),
  Chapter(
    id: 'js_ch3',
    number: 3,
    title: 'OBJELER & PROTOTYP',
    subtitle: 'Object, Class, this',
    emoji: '📦',
    lessons: kJsChapter3Lessons,
    requiresPremium: true,
  ),
  Chapter(
    id: 'js_ch4',
    number: 4,
    title: 'ASYNC JAVASCRIPT',
    subtitle: 'Promise, async/await, fetch',
    emoji: '🔄',
    lessons: kJsChapter4Lessons,
    requiresPremium: true,
  ),
];

final List<Chapter> kKotlinChapters = [
  Chapter(
    id: 'kt_ch1',
    number: 1,
    title: 'KOTLIN TEMELLERİ',
    subtitle: 'val, var, when, Listeler',
    emoji: '🤖',
    lessons: kKotlinLessons,
  ),
  Chapter(
    id: 'kt_ch2',
    number: 2,
    title: 'FONKSİYONLAR',
    subtitle: 'fun, Parametreler, Extension',
    emoji: '⚙️',
    lessons: kKotlinChapter2Lessons,
  ),
  Chapter(
    id: 'kt_ch3',
    number: 3,
    title: 'SINIFLAR & OOP',
    subtitle: 'class, data class, inheritance',
    emoji: '🏗️',
    lessons: kKotlinChapter3Lessons,
    requiresPremium: true,
  ),
  Chapter(
    id: 'kt_ch4',
    number: 4,
    title: 'COROUTINES',
    subtitle: 'suspend, launch, async',
    emoji: '🔄',
    lessons: kKotlinChapter4Lessons,
    requiresPremium: true,
  ),
];

final List<Chapter> kSwiftChapters = [
  Chapter(
    id: 'sw_ch1',
    number: 1,
    title: 'SWIFT TEMELLERİ',
    subtitle: 'let, var, Optionals, Arrays',
    emoji: '🍎',
    lessons: kSwiftLessons,
    requiresPremium: true,
  ),
  Chapter(
    id: 'sw_ch2',
    number: 2,
    title: 'FONKSİYONLAR',
    subtitle: 'func, Closures, Labels',
    emoji: '⚙️',
    lessons: kSwiftChapter2Lessons,
    requiresPremium: true,
  ),
  Chapter(
    id: 'sw_ch3',
    number: 3,
    title: 'STRUCT & CLASS',
    subtitle: 'struct, class, protocols',
    emoji: '🏗️',
    lessons: kSwiftChapter3Lessons,
    requiresPremium: true,
  ),
  Chapter(
    id: 'sw_ch4',
    number: 4,
    title: 'SWIFTUI',
    subtitle: 'View, State, Modifiers',
    emoji: '🎨',
    lessons: kSwiftChapter4Lessons,
    requiresPremium: true,
  ),
];

final List<Chapter> kSqlChapters = [
  Chapter(
    id: 'sql_ch1',
    number: 1,
    title: 'SQL TEMELLERİ',
    subtitle: 'SELECT, WHERE, ORDER BY',
    emoji: '🗄️',
    lessons: kSqlLessons,
    requiresPremium: true,
  ),
  Chapter(
    id: 'sql_ch2',
    number: 2,
    title: 'VERİ MANİPÜLASYONU',
    subtitle: 'INSERT, UPDATE, DELETE',
    emoji: '✏️',
    lessons: kSqlChapter2Lessons,
    requiresPremium: true,
  ),
  Chapter(
    id: 'sql_ch3',
    number: 3,
    title: 'JOIN İŞLEMLERİ',
    subtitle: 'INNER, LEFT, RIGHT JOIN',
    emoji: '🔗',
    lessons: kSqlChapter3Lessons,
    requiresPremium: true,
  ),
  Chapter(
    id: 'sql_ch4',
    number: 4,
    title: 'İLERİ SQL',
    subtitle: 'Subquery, Index, Transactions',
    emoji: '🚀',
    lessons: kSqlChapter4Lessons,
    requiresPremium: true,
  ),
];

// Backwards compat aliases
const kLessons = kDartLessons;
