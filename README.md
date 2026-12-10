# Daylao (Native iOS — SwiftUI + SwiftData)

**Daylao**, tamamen Apple ekosistemine özel olarak **SwiftUI**, **SwiftData**, **Swift Charts**, **PhotosUI** ve **LocalAuthentication (Face ID)** ile geliştirilmiş modern, sakin ve yüksek performanslı bir günlük & ruh hali uygulamasıdır.

## Özellikler
- **Bugün (Home):** Kişisel karşılama, günlük seri & anı sayacı, 8 duyguluk dokunsal (`.sensoryFeedback`) seçim ızgarası, **Günün Sorusu** (`New York` serif tipografi), otomatik seviye atlayan (7 → 14 → 21 → 30 gün) günlük alışkanlık halkaları.
- **Gün Sayfası Editörü:** 14 günlük tarih şeridi, ruh hali, uyku kalitesi, hava durumu, 20 aktivite etiketi (`SF Symbols`), `stories.json` tabanlı **Otomatik Hikâye Oluşturucu**, kişisel not ve `PhotosPicker` ile 5'e kadar fotoğraf ekleme.
- **Günlük (Journal):** Native `.searchable` arama çubuğu, duygu filtresi ve dikey zaman çizelgesi.
- **Takvim (Calendar):** Aylık ruh hali haritası + **Yıllık Pikseller (Year in Pixels)** görünümü ve `ImageRenderer` ile yüksek çözünürlüklü paylaşım kartı.
- **Analiz (Insights):** Native **Swift Charts** (`AreaMark`/`LineMark` ruh hali trendi, `SectorMark` uyku dağılımı, `BarMark` en sık aktiviteler) ve 5 akıllı içgörü kartı.
- **Profil & Güvenlik:** Sistem / Açık / Koyu mod, 4 özgün renk paleti (*Terracotta, Adaçayı, Gece Mavisi, Espresso*), TR/EN dil geçişi, yerel bildirim hatırlatıcısı, **Face ID / Touch ID + kurtarma sorulu 4 haneli PIN**, A4 **PDF Anı Defteri** dışa aktarımı ve **JSON Yedekleme / Geri Yükleme**.

## Mac / Xcode'da Çalıştırma
1. Repoyu Mac'e klonla:
   ```bash
   git clone <github-repo-url>
   cd Daylao-iOS
   ```
2. `Daylao.xcodeproj` dosyasını Xcode 15+ ile aç (veya istersen `brew install xcodegen && xcodegen generate` ile yeniden üret).
3. `Signing & Capabilities` sekmesinden kendi Apple Development Team hesabını seç.
4. Bir iPhone Simülatörü (iOS 17+) seçip **Run (`Cmd + R`)** tuşuna bas.
