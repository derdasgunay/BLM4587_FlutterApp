# Rutin Ağı (BLM4587) — Claude Code kuralları

Bireysel ders projesi. Öğrenci kodu videoda anlatacak: en sade çalışan kodu yaz, mimari süsleme yapma.

## Yapı
- api/: FastAPI + PostgreSQL + SQLAlchemy + Alembic. Habits uçları token istemez, user_id parametre/gövde ile gelir.
- mobile/: Flutter (Android), sadece `http` ve `shared_preferences`. Özellikler `lib/features/<özellik>/`.
- API adresi: `baseUrl` sabiti, `lib/features/auth/auth_service.dart` (10.0.2.2:8000). Örnek stil bu dosyadır.

## Kod kuralları
- Sadece istenen haftanın işi. Yeni paket, state management, code-gen, soyut katman yok.
- Kısa fonksiyonlar, açık isimler, zincir yerine ara değişken. Ana akışı gizleyen savunma kodu yok; hata = try/catch + sabit Türkçe mesaj.
- Yorum az. Gizli bilgi repoya girmez.

## Token tasarrufu
- Sadece görevde adı geçen dosyaları oku; repo taraması yapma. PDF okuma.
- Plan ve özetler kısa olsun. Değişikliği anlatmak için dosyayı tekrar yazdırma.

## Çalışma
- Her hafta sonunda `cd mobile && flutter analyze`; uyarı bırakma.
- Küçük commit, Türkçe mesaj ("mobile: ...", "api: ...", "docs: ..."). Push etme.
- Anlatım metni: kökte `basliklar_haftaNN.md` (gitignore'da). Önce 5-6 maddelik hatırlatıcı, sonra birinci tekil sade konuşma metni; her bölümde dosya + satır aralığı. Satırı okuma, mantığı anlat. Sonda gelecek haftanın planı.
