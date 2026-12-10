# Daylao (Native iOS — SwiftUI + SwiftData + WidgetKit)

**Daylao**, tamamen Apple ekosistemine özel olarak **SwiftUI**, **SwiftData**, **WidgetKit (İnteraktif iOS 17+ Widget)**, **Swift Charts**, **PhotosUI** ve **LocalAuthentication (Face ID)** ile geliştirilmiş modern, sakin ve yüksek performanslı bir günlük, alışkanlık & yapılacaklar uygulamasıdır.

## Özellikler
- **Bugünün Odağı (Günlük Yapılacaklar):** Ana ekrandan tek satırda görev ekleme, Taptic titreşimli tamamlama ve dün bitmeyenleri tek dokunuşla bugüne taşıma.
- **Özel Alışkanlıklar (`CustomHabit`):** İsim, 20 SF Symbol ikonu ve 8 renk paletiyle kendi alışkanlıklarını ekle, düzenle, seri hedeflerini (7 → 14 → 21 → 30 gün) takip et.
- **İnteraktif Ana Ekran & Kilit Ekranı Widget'ları (`DaylaoWidget`):**
  - *Orta Widget:* Uygulamayı açmadan doğrudan ana ekrandan alışkanlıklarını işaretle (`AppIntent`).
  - *Küçük & Kilit Ekranı Widget:* Seri alevi, alışkanlık halkası ve kalan görev sayısı.
- **Günlük & Gün Editörü:** Kişisel not odaklı sade editör, 14 günlük tarih şeridi, isteğe bağlı ✨ **Günü Hikâyeye Dönüştür**, 8 temiz bağlam etiketi, uyku/hava seçici ve `PhotosPicker` ile 5'e kadar fotoğraf.
- **Takvim & Analiz:** Aylık + **Yıllık Pikseller (Year in Pixels)**, `ImageRenderer` paylaşım kartı, **Swift Charts** grafikleri ve 5 akıllı içgörü.
- **Güvenlik & Veri:** **Face ID / Touch ID** + kurtarma sorulu PIN, A4 **PDF Anı Defteri** ve iOS **Dosyalar** uygulamasıyla native `.fileExporter` / `.fileImporter` JSON yedekleme.

## Mac / Xcode'da Çalıştırma
1. `git clone https://github.com/yadeliya7/daylao.git`
2. `Daylao.xcodeproj` dosyasını **Xcode 15+** ile aç.
3. Hem `Daylao` hem `DaylaoWidget` target'larında **Signing & Capabilities** sekmesinden kendi Apple Team hesabını seç (widget ile canlı veri paylaşımı için `App Groups` → `group.com.daylao.ios` ekleyebilirsin).
4. Bir iPhone Simülatörü (iOS 17+) seçip **Cmd + R** ile çalıştır.
