---
name: godot-appstore-release
description: Godot projesini Apple App Store yayını ve Review süreci için denetler, teknik eksikleri doğrudan düzeltir ve manuel yayın adımlarını listeler.
---

# Godot Apple App Store Yayın Hazırlığı

Bu skill, bir Godot projesini Apple App Store'a göndermeden önce yapılandırma, gizlilik, oyun içi kurallar ve görsel varlıklar açısından denetleyip otomatik düzeltilebilir tüm sorunları çözer.

## Adım 1: Godot & iOS Export Yapılandırması
1. `project.godot` ve `export_presets.cfg` dosyalarını oku:
   - iOS preset'inin (`platform="iOS"`) varlığını ve `architectures/arm64=true` olduğunu doğrula.
   - `application/bundle_identifier` ve `application/app_store_team_id` alanlarının dolu ve tutarlı olduğunu kontrol et.
   - `application/short_version` (örn. `"1.0.0"`) ve `application/version` (build numarası, örn. `"1"`) değerlerinin boş olmadığını doğrula; her yeni upload'da `version` değerini artır.
   - `application/min_ios_version` değerinin güncel Xcode/Godot hedefiyle uyumlu olduğunu (örn. `"15.0"`) doğrula.
   - `project.godot` içinde `display/window/stretch/mode="canvas_items"`, `stretch/aspect="expand"` ve `window/handheld/orientation` ayarlarının iPhone ve iPad ekran oranlarında taşma/kırpılma yapmadığını kontrol et.

## Adım 2: Eklentiler, İzinler ve Gizlilik (`PrivacyInfo.xcprivacy` & `Info.plist`)
1. `ios/plugins/` dizinini ve `export_presets.cfg` içindeki aktif eklentileri (`entitlements/game_center`, `modules/camera`, vb.) tara.
2. Kullanılmayan donanım izinlerinin (`modules/camera=false`, `capabilities/access_wifi=false`) kapalı olduğunu ve boşuna `*_usage_description` eklenmediğini doğrula; kullanılanlar için net açıklama metni yaz.
3. `export_presets.cfg` içindeki `privacy/*` Required Reason API beyanlarını (`file_timestamp_access_reasons`, `system_boot_time_access_reasons`, `disk_space_access_reasons`, `user_defaults_access_reasons`) ve `privacy/collected_data/*` alanlarını kontrol et.
4. Standart şifreleme dışında özel kripto kullanılmıyorsa `application/additional_plist_content` içine `<key>ITSAppUsesNonExemptEncryption</key>\n<false/>` ekle.
5. Reklam/izleme SDK'sı varsa App Tracking Transparency (ATT) akışını ve `privacy/tracking_enabled` ayarını doğrula.

## Adım 3: Oyun İçi Özellikler ve App Store Kuralları
Tüm `.gd` / `.cs` dosyalarını tara:
- **IAP:** `InAppStore` / StoreKit varsa `restore_purchases()` fonksiyonunun ve UI butonunun çalıştığını doğrula.
- **Game Center:** Oturum açma hatalarının oyunu kilitlemediğini (offline fallback) doğrula.
- **Safe Area:** UI scriptlerinde `DisplayServer.get_display_safe_area()` veya güvenli alan marjinlerinin uygulandığını kontrol et.
- **Temizlik:** Açık kalmış `print()`, debug hileleri, test reklam ID'leri ve kırık URL'leri temizle.

## Adım 4: İkon ve Başlangıç Ekranı (Assets)
1. `export_presets.cfg` içindeki tüm `icons/*` (özellikle `icon_1024x1024`, `app_store_1024x1024`, `iphone_180x180`, `ipad_167x167`, `ipad_152x152`) ve `storyboard/custom_image@2x`, `@3x` yollarının mevcut dosyalara işaret ettiğini doğrula.
2. İkon PNG'lerinin `sips -g hasAlpha <dosya>` ile **alfa kanalı içermediğini (`hasAlpha: no`)** doğrula; şeffaflık varsa opak arka plan (`#020617` vb.) üzerine yeniden üret.

## Adım 5: Çıktı ve Raporlama
1. Doğrudan düzeltilen tüm dosya ve ayarları özetle.
2. Kullanıcının Xcode ve App Store Connect üzerinde manuel yapması gereken adımları (iOS export alma, Xcode Archive & Distribute, App Store Connect ekran görüntüleri, yaş derecelendirmesi ve gizlilik beyanı) öncelik sırasıyla listele.
