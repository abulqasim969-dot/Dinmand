# ہنرمند پاکستان — مکمل Flutter پروجیکٹ

یہ ایک مکمل ابتدائی/قابلِ توسیع Flutter ایپ پروجیکٹ ہے۔ اس میں دو رنگ استعمال کیے گئے ہیں:

- فیروزی سبز: `#176B68`
- سفید: `#FFFFFF`

## شامل فیچرز

1. اردو اور RTL انٹرفیس۔
2. منظور شدہ کاریگروں کی فہرست۔
3. نام، ہنر، شہر، ضلع اور صوبے سے تلاش۔
4. ہنر کیٹیگری فلٹر۔
5. کاریگر رجسٹریشن؛ نئی رجسٹریشن پہلے `pending` حالت میں جاتی ہے۔
6. کاریگر کی تفصیل اور کام کی درخواست (booking)۔
7. ایڈمن لاگ اِن بذریعہ Firebase Authentication۔
8. اسی ایپ کے اندر ایڈمن پینل۔
9. کاریگر منظور، مسترد، معطل، بحال یا حذف کرنے کی سہولت۔
10. ہنر/کیٹیگری شامل، نام تبدیل، فعال/غیر فعال یا حذف کرنے کی سہولت۔
11. صارفین کی بھیجی ہوئی کام کی درخواستیں دیکھنے اور ان کی حالت بدلنے کی سہولت۔
12. Firestore کے لیے ابتدائی سکیورٹی رولز۔

## اہم وضاحت

یہ سورس کوڈ پروجیکٹ ہے، پہلے سے تیار شدہ APK نہیں۔ اس کو آپ کے Firebase پروجیکٹ سے جوڑنا ضروری ہے۔ اس پیکج کو یہاں Android/Flutter SDK کے ساتھ build اور حقیقی Firebase پر test نہیں کیا گیا؛ اس لیے اسے فوراً Play Store پر شائع کرنے کے لیے تیار قرار نہیں دیا جا رہا۔ اشاعت سے پہلے build، rules، privacy policy، abuse protection اور مکمل testing ضروری ہے۔

## 1) ضروری چیزیں

- Flutter SDK اور Android SDK والا کمپیوٹر، یا GitHub Actions کے ذریعے build۔
- Google اکاؤنٹ۔
- Firebase Console میں نیا Firebase project۔
- Android application ID آپ اپنی مرضی سے مقرر کریں، مثال: `pk.hunarmand.app`۔

## 2) Firebase بنائیں

1. https://console.firebase.google.com کھولیں۔
2. Add project دبائیں اور نام `Hunarmand Pakistan` رکھیں۔
3. Android app شامل کریں۔
4. Android package name وہی دیں جو آپ Flutter project میں استعمال کریں گے۔
5. Firebase Authentication میں Email/Password فعال کریں۔
6. Firestore Database بنائیں۔
7. `firebase/firestore.rules` کی rules کو Firestore Rules میں paste کرکے Publish کریں۔

## 3) FlutterFire configuration

پروجیکٹ کے فولڈر میں terminal کھول کر چلائیں:

```bash
flutter pub get
dart pub global activate flutterfire_cli
flutterfire configure
```

اپنا Firebase project منتخب کریں اور Android platform منتخب کریں۔ اس سے `lib/firebase_options.dart` بنے گی۔ پھر `lib/main.dart` میں:

```dart
await Firebase.initializeApp();
```

کو FlutterFire CLI کے بنائے ہوئے options کے ساتھ initialize کریں:

```dart
await Firebase.initializeApp(
  options: DefaultFirebaseOptions.currentPlatform,
);
```

اور `main.dart` کے اوپر یہ import شامل کریں:

```dart
import 'firebase_options.dart';
```

## 4) ایڈمن اکاؤنٹ بنائیں

1. Firebase Console > Authentication > Users میں ایڈمن کے لیے Email/Password user بنائیں۔
2. اس user کا UID کاپی کریں۔
3. Firestore Database میں `admins` نام کا collection بنائیں۔
4. Document ID بالکل وہی UID رکھیں۔
5. اس document میں یہ field شامل کریں:

```json
{
  "active": true
}
```

اب یہی ای میل اور پاس ورڈ ایپ کے Admin Login میں استعمال ہوں گے۔ عام صارف کو admins collection میں write کی اجازت نہیں ہے۔

## 5) ابتدائی ہنر شامل کریں

Firestore میں `categories` collection بنائیں اور `starter_categories.json` میں دی گئی ہر category کو الگ document کے طور پر شامل کریں۔ ہر document میں `name` اور `active: true` ہوں۔

## 6) چلائیں اور APK بنائیں

```bash
flutter pub get
flutter analyze
flutter run
```

APK:

```bash
flutter build apk --release
```

APK عموماً یہاں بنے گی:

`build/app/outputs/flutter-apk/app-release.apk`

## 7) اہم ڈیٹا اسٹرکچر

### workers
- name, phone, whatsapp
- province, district, city
- skill, experience, fee, description
- status: pending / approved / rejected / suspended
- verified: true / false
- createdAt, updatedAt

### categories
- name
- active
- createdAt

### bookings
- workerId, workerName
- customerName, customerPhone
- address, note
- status: new / contacted / completed / cancelled
- createdAt

### admins
- document ID = Firebase Auth UID
- active = true

## 8) ابھی شامل نہ کیے گئے اگلے درجے کے فیچرز

- موبائل OTP / فون نمبر کی تصدیق۔
- پروفائل تصویر اور کام کی تصاویر اپ لوڈ کرنے کے لیے Firebase Storage۔
- اصل کال اور WhatsApp بٹن۔
- نقشے اور GPS کے ذریعے قریبی کاریگر۔
- ریٹنگ، تبصرے اور شکایات۔
- متعدد ایڈمن رولز اور audit log۔
- مکمل production-grade anti-spam، rate limiting اور data validation۔

ان فیچرز کے لیے اضافی development اور security review درکار ہے۔

## 9) سکیورٹی نوٹ

Firestore rules بنیادی سطح کی حفاظت فراہم کرتے ہیں، لیکن عوامی رجسٹریشن/booking کو production میں کھولنے سے پہلے App Check، abuse controls، سخت field validation، rate limiting اور privacy policy نافذ کریں۔ عوامی فارم میں کسی صارف کو دوسرے صارف کا حساس ڈیٹا پڑھنے کی اجازت نہ دیں۔
