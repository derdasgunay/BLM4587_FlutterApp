# BLM4587 Dönem Projesi

## Proje Hakkında

Bu proje, BLM4587 iOS ile Mobil Uygulama Geliştirme I dersi için geliştirilen **Rutin Ağı** alışkanlık takip asistanıdır. Flutter mobil uygulaması (`mobile`) ve Python FastAPI servisi (`api`) aynı depoda durur. Hedef platform Android’dir.

Şu an 7. hafta tamamlanmıştır.

- **API (`api`)**: PostgreSQL bağlantısı, SQLAlchemy modelleri (`User`, `Category`, `Habit`, `DailyLog`, `Reminder`) ve iki Alembic migration'ı kuruludur. Alışkanlıklar ve kategoriler için tam CRUD, günlük kayıt ve zincir (streak) uçları Swagger'da denenebilir. Kullanıcı kaydı ve girişi JWT ile yapılır.
- **Mobil (`mobile`)**: Flutter arayüz iskeleti, sayfa yönlendirmeleri (navigation) ve UI/UX şablonu hazırdır. Kayıt, giriş ve profil ekranları API'ye bağlıdır, token telefonda saklanır. Alışkanlık listesi, detayı, ekleme/düzenleme formu, silme ve bugün yaptım işaretlemesi API'ye bağlıdır. Kategori yönetimi ekranı hâlâ örnek verilerle çalışır.

### Dönem projesi videoları ve proje planı için [tıklayınız](https://drive.google.com/drive/folders/1Ut3m9OrrErO2O-cysbl3OEHaiOzV2-6A?usp=sharing)

## Özellikler

### API

- **API kök adresi** (`GET /`): servisin çalıştığını doğrular.
- **Sağlık ucu** (`GET /health`): servisin ayakta olduğunu bildirir.
- Oluşturulan tablolar: Users, Categories, Habits, DailyLogs, Reminders. Roller: Admin ve Member.
- **Kategoriler** (`GET /categories`, `POST /categories`, `GET /categories/tree`, `PUT /categories/{id}`, `DELETE /categories/{id}`): listeleme, ekleme, ağaç görünümü, güncelleme ve silme.
- **Alışkanlıklar** (`GET /habits`, `GET /habits/{id}`, `POST /habits`, `PUT /habits/{id}`, `DELETE /habits/{id}`): tam CRUD. Alışkanlık döngüsü alanları: işaret (`cue`), çekici kılma (`attraction`), kolaylaştırma (`easy_step`), ödül (`reward`).
- **Günlük kayıt ve zincir** (`POST /habits/{id}/logs`, `GET /habits/{id}/logs`, `DELETE /habits/{id}/logs/{log_date}`, `GET /habits/{id}/streak`): aynı güne tek kayıt, o günün kaydını silme (yoksa 404), ardışık tamamlanan gün sayısı. Alışkanlık silinince günlük kayıtları da veritabanında silinir (`ON DELETE CASCADE`).
- **Kullanıcı oluşturma** (`POST /users`): şifre Argon2 ile özetlenerek saklanır.
- **Kimlik doğrulama** (`POST /auth/register`, `POST /auth/login`, `GET /auth/me`): kayıt olan kullanıcı her zaman Member olur. Giriş başarılıysa JWT (HS256, 60 dakika geçerli) döner. `/auth/me`, `Authorization: Bearer <token>` başlığıyla giriş yapan kullanıcının bilgisini verir, token yoksa ya da geçersizse 401 döner.

### Mobil

- **Giriş ve kayıt**: formlarda doğrulama vardır (e-posta biçimi, en az 8 karakterlik şifre). Kayıt sonrası otomatik giriş yapılır. Token `shared_preferences` ile saklanır, profil ekranı bilgileri `GET /auth/me` ile alır ve çıkış yapınca token silinir. Bu işlerin hepsi `lib/features/auth/auth_service.dart` içindedir.
- **Alışkanlık listesi**: `lib/features/habits/habit_service.dart` içindeki `fetchHabits()`, giriş yapan kullanıcının alışkanlıklarını (`GET /habits?user_id=`), kategorileri, her alışkanlığın zincirini ve günlük kayıtlarını çeker. Kartta kategori ve sıklık ("Sağlık · Günde 1 kez", kategori yoksa "Kategorisiz"), zincir, bugün tamamlandı işareti ve pasif etiketi görünür. Liste boşsa ya da istek başarısızsa sabit bir mesaj gösterilir.
- **Alışkanlık formu**: `lib/features/habits/habit_form_screen.dart` kategorileri `GET /categories` ile çeker ("Kategorisiz" seçeneği de vardır). Ad boş olamaz ve en fazla 100 karakterdir, hedef 1-100 arası tam sayıdır. Form id ile açılırsa düzenleme modundadır: alanlar `GET /habits/{id}` ile dolar, kaydedince `PUT /habits/{id}` gider; id yoksa `POST /habits` ile yeni alışkanlık eklenir. Düzenlemeye detay ekranındaki "Düzenle" butonuyla girilir. Eklemeden sonra liste, düzenlemeden sonra detay yenilenir. Yükleme hatasında mesaj ve "Tekrar dene" butonu gösterilir.
- **Alışkanlık detayı**: `lib/features/habits/habit_detail_screen.dart`, `fetchHabitDetail()` ile alışkanlığı, kategori ve sıklık bilgisini, zinciri ve günlük kayıtları gösterir. "Bugün yaptım" / "Geri al" butonu `markToday()` / `unmarkToday()` ile bugünün kaydını ekler ya da siler ve zincir güncellenir. "Sil" butonu onay penceresinden sonra `DELETE /habits/{id}` gönderir ve listeye döner. Listedeki kartta tik dairesine dokunmak da bugünü işaretler ya da geri alır; detaydan her dönüşte liste yenilenir.
- **Ekranlar**: açılış, giriş, kayıt, alışkanlık listesi, alışkanlık detayı, alışkanlık formu (ekleme ve düzenleme), profil ve kategori yönetimi (Admin).
- **Yönlendirme**: sayfa adresleri `lib/core/routes.dart` içinde, rota tablosu `lib/app.dart` içindedir. Ana sayfada Alışkanlıklar ve Profil sekmeli alt menü bulunur.
- **UI/UX şablonu**: ortak renkler ve tema `lib/core/theme` altındadır, tekrar kullanılan parçalar `lib/widgets` altındadır.
- Ekranlar `lib/features` altında özelliğe göre gruplanmıştır: `splash`, `auth`, `shell`, `habits`, `profile`, `admin`.

## Çalıştırma Talimatları

Python 3.12, `uv`, PostgreSQL ve Flutter SDK kurulu olmalıdır. Flutter sürümü Dart 3.11.5 veya üstünü içermelidir (`mobile/pubspec.yaml`).

API’yi başlatmak için (ilk kurulumda PostgreSQL'de veritabanı ve kullanıcı oluşturun, `api/.env.example` dosyasını `api/.env` olarak kopyalayıp `DATABASE_URL` bağlantı bilgisini ve `JWT_SECRET_KEY` gizli anahtarını yazın; anahtar için `python -c "import secrets; print(secrets.token_hex(32))"` komutuyla rastgele bir değer üretebilirsiniz):

```bash
cd api
uv sync
uv run alembic upgrade head
uv run uvicorn app.main:app --reload
```

Tarayıcıda şu adreslere gidin:

- API: http://127.0.0.1:8000
- Swagger: http://127.0.0.1:8000/docs

Mobil uygulamayı başlatmak için:

```bash
cd mobile
flutter pub get
flutter run
```

Mobil uygulama API adresini `mobile/lib/features/auth/auth_service.dart` dosyasındaki `baseUrl` sabitinden alır, tüm istekler bu sabiti kullanır. Varsayılan değer `http://10.0.2.2:8000`'dir, bu adres Android emülatöründen bilgisayardaki `localhost`'a ulaşır. Gerçek cihazda çalıştırırsanız `baseUrl`'i bilgisayarınızın yerel ağdaki IP adresiyle değiştirin (örneğin `http://192.168.1.20:8000`) ve API'yi `--host 0.0.0.0` ile başlatın. Android'in `http` adreslerine izin vermesi için `AndroidManifest.xml` içinde `INTERNET` izni ve `usesCleartextTraffic` ayarı tanımlıdır.
