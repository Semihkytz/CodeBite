# 📚 CodeBite — Her Gün Bir Adım Kodlama Öğren

Kısa, günlük derslerle kodlama öğreten **Flutter** mobil uygulaması. Dart, Python, JavaScript, Kotlin, Swift ve SQL için ders yolları; seri (streak), görevler, düellolar ve liderlik tablosuyla oyunlaştırılmış bir öğrenme deneyimi.

![CodeBite](docs/ekranlar/tanitim.png)

<img src="docs/ekranlar/giris.png" width="260" alt="Giriş ekranı">

## Özellikler
- **Ders yolu:** dil seçimi, bölümler ve adım adım ilerleyen ders düğümleri
- **Pratik:** bulmacalar, sonuç ekranı ve istatistikler
- **Düello:** başka bir oyuncuyla soru yarışı
- **Görevler ve seri:** günlük hedefler, hatırlatma bildirimleri
- **Liderlik tablosu ve profil**
- **Kod Bahçesi (Playground):** hazır şablonlarla kod yazıp çıktıyı görme
- **Hesap:** e-posta, Google, Apple ile giriş veya misafir modu
- **Premium:** uygulama içi satın alma

## Teknolojiler
| Alan | Kullanılan |
|---|---|
| Uygulama | Flutter, Dart |
| Durum yönetimi | BLoC (`flutter_bloc`), Equatable |
| Backend | Firebase Auth, Cloud Firestore |
| Diğer | Yerel bildirimler, `in_app_purchase`, Google Sign-In, SharedPreferences |

## Mimari
Özellik tabanlı (feature-first) klasör yapısı; her özellik kendi `bloc/`, `screens/` ve `widgets/` klasörlerine sahiptir.

```
lib/
├── core/        → modeller, servisler (auth, firestore, bildirim, satın alma), tema
└── features/    → auth, home, lesson, puzzle, duel, quest, leaderboard, profile, playground, premium
```

## Çalıştırma
```bash
flutter pub get
flutter run
```
Firebase özellikleri için kendi Firebase projenizi bağlamanız gerekir (`flutterfire configure`).

Tanıtım sayfası ve gizlilik politikası: https://semihkytz.github.io/CodeBite/
