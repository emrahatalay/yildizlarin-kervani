<div align="center">

<img src="assets/sprites/ui/ui_logo.png" alt="Yıldızların Kervanı logosu" width="420">

# Yıldızların Kervanı

Godot 4 ile yapılmış, açık kaynak, sakin ve sıcak, yan kaydırmalı bir mobil kervan oyunu

*“Yıldızlara bak, yolunu bul.”*

[**▶ Tarayıcıda oyna**](https://emrahatalay.github.io/yildizlarin-kervani/) · [itch.io](https://emrahatalay.itch.io/yildizlarin-kervani) · [Proje sayfası](https://eatalay.dev/projects/yildizlarin-kervani) · [English](README.md)

![Godot 4.8](https://img.shields.io/badge/Godot-4.8-478cbf?logo=godotengine&logoColor=white)
![GDScript](https://img.shields.io/badge/GDScript-only-355570)
![Platformlar](https://img.shields.io/badge/platform-Android%20%C2%B7%20Web-3ddc84)
![Lisans: MIT](https://img.shields.io/badge/kod-MIT-blue)
![Görseller: CC BY 4.0](https://img.shields.io/badge/g%C3%B6rseller-CC%20BY%204.0-lightgrey)
![Durum](https://img.shields.io/badge/durum-geli%C5%9Ftiriliyor-f2c94c)

<img src="docs/media/title.webp" alt="Başlık ekranı: yıldızlı çölün üstünde logo, uzakta bir şehir ve kervan" width="820">

</div>

## Oyun hakkında

Yıldızların Kervanı, telefon için ücretsiz ve açık kaynak, kısa oturumlu, yan kaydırmalı bir kervan oyunu. **Şam'dan Mekke'ye** uzanan eski yolda bir kervanı çölün içinden geçirirsin: baş deveyi parmağınla yönlendirirsin, yük develeri onun izinden yürür. Su, hurma ve yıldız toplarsın; kum fırtınasından, yılandan ve haramilerden kaçarsın. İlk iki şehir güneşin altında, son üçü hilalin ve kervan fenerlerinin ışığında geçilir.

Oyun yumuşak ve sıcak olsun diye tasarlandı: 90 saniyelik kısa yolculuklar, reklam yok, uygulama içi satın alma yok; çocuklar ve aileler rahatça oynayabilir. İslami hassasiyetlere uygun olarak **peygamber, melek ya da kutsal şahsiyet tasvir edilmez**.

## Ekran görüntüleri

| | |
|:-:|:-:|
| <img src="docs/media/map.webp" alt="Beş şehir kartlı Yolculuk Haritası" width="400"><br>Yolculuk Haritası: şehirler yıldızla açılır | <img src="docs/media/day.webp" alt="Şam yakınlarında gündüz bölümü" width="400"><br>Gündüz, Şam yolu |
| <img src="docs/media/night.webp" alt="Fenerler ve ayla aydınlanan gece bölümü" width="400"><br>Gece, Buhara | <img src="docs/media/mecca.webp" alt="Gece Mekke yolunun son bölümü" width="400"><br>Mekke yolu |

## Nasıl oynanır

- **Yönlendir:** parmağını (ya da fareyi) yukarı aşağı sürükle; baş deve oraya yönelir, kervanın geri kalanı onun izini takip eder.
- **Topla:** su ve hurma 10, yıldız 25 puan.
- **Kaçın:** kum fırtınası, yılan ve haramiler **üç fenerinden** birini söndürür. Üçü de sönerse kervan yolda kalır.
- **Yıldız kazan:** her şehrin üç puan eşiği var. Geçtiğin her eşik bir yıldız, yıldızlar da sıradaki şehri açar.

| Şehir | Zaman | Kervan hızı | Engel oranı |
|---|---|---|---|
| Şam | Gündüz | 450 px/sn | %25 |
| Bağdat | Gündüz | 520 px/sn | %30 |
| Buhara | Gece | 590 px/sn | %35 |
| Semerkant | Gece | 660 px/sn | %40 |
| Mekke yolu | Gece | 740 px/sn | %45 |

Her yolculuk 90 saniye sürer. Toplam beş şehir, on beş yıldız.

## Özellikler

- İz süren kervan: her deve baş devenin yakın geçmişteki yolunu tekrarlar, kervan gerçeği gibi kıvrılır.
- Gündüz ve gece atmosferi: paralaks çöl katmanları, ilerledikçe hareket eden güneş ya da ay, parıldayan yıldızlar.
- Canlı geri bildirim: puan baloncukları, parçacıklar, kamera sarsıntısı, hareketli düğmeler.
- Hicaz makamında, ney benzeri flüt ve demle özgün, sakin müzik; çöl ve kervan ortam sesleri.
- İlerleme ve en iyi yıldızlar cihazda saklanır (tarayıcıda, tarayıcının yerel deposunda).
- Android'de (arm64, imzalı APK) ve güncel tarayıcılarda çalışır.

## Kullanılan teknolojiler

| | |
|---|---|
| Motor | [Godot 4.8](https://godotengine.org/), Mobile renderer, 1920×1080 yatay |
| Dil | Yalnızca GDScript (`scripts/` altında yaklaşık 1.200 satır) |
| Sahneler | 21 `.tscn` sahnesi; hepsi Godot editöründe kurulu ve düzenlenebilir, hiçbiri kodla üretilmez |
| Görseller | `tools/generate_sprites.py` ile Nano Banana 3'te üretilip Python'la temizlendi ve dilimlendi |
| Müzik | Kodla bestelendi: `tools/compose_music.py` dikişsiz döngüler yazar |
| Ses efektleri | ElevenLabs ile üretilip WAV'a çevrildi |
| Web sürümü | Godot web çıktısı (tek iş parçacıklı), GitHub Pages'te |

Oyun, Godot editörünün içinde çalışan yapay zekâ ajanlarıyla (`godot_ai` MCP eklentisi üzerinden) geliştirildi. Her sahne, kural ve görsel bir insan tarafından gözden geçirildi; emülatörde ve gerçek telefonda denendi.

## Proje yapısı

```text
scenes/        Editörde görünen sahneler: game/, ui/, audio/
scripts/
  core/        Sahneye bağlı olmayan saf kurallar: bölümler, puan, nesne üretimi, yönlendirme, can, kayıt
  game/        Kervan, arka plan, nesne üretici, kamera, HUD
  ui/          Ana menü, harita kartları, ayarlar, bölüm sonu
  autoload/    GameState ve sahne geçişleri
assets/        Sprite'lar, paralaks katmanları, efektler, sesler, uygulama simgesi
tools/         Görsel/müzik üreticileri, derleme ve yayın betikleri
tests/         Kural ve kayıt testleri (godot_ai test çalıştırıcısıyla)
```

Oyun dengesi tek bir tabloda durur: [`scripts/core/levels.gd`](scripts/core/levels.gd).

## Yerelde çalıştırma

1. [Godot 4.8](https://godotengine.org/download) kur (standart sürüm yeterli).
2. Depoyu klonla ve `project.godot` dosyasını Godot'da aç.
3. **F5**'e bas. Ana sahne `scenes/ui/main_menu.tscn`.

### Derleme

- **Web:** `tools/publish_web.sh --no-push` çıktıyı `build/web/` klasörüne alır. Bayraksız çalıştırılırsa GitHub Pages'e de yayımlar.
- **Android:** Android dışa aktarma şablonlarını kur, `Android` preset'ini kullan. `tools/export_release.sh` kendi keystore'unla imzalı sürüm APK'sı üretir (parolayı sorar; depoda hiçbir şey saklanmaz).

## Yol haritası

- İngilizce arayüz
- Yeni şehirler ve gece olayları
- Google Play'de yayın
- iOS sürümü

## Katkıda bulunma

Bu açık kaynak bir proje; katkılara açık:

- **Hata buldun ya da bir fikrin mi var?** Bir [issue](https://github.com/emrahatalay/yildizlarin-kervani/issues) aç.
- **Oyunu çevirmek mi istiyorsun?** İngilizce ve başka diller çok iyi olur; metinler [`scripts/core/menu_text.gd`](scripts/core/menu_text.gd), [`scripts/core/levels.gd`](scripts/core/levels.gd) ve `scenes/ui/` altındaki arayüz sahnelerinde.
- **Pull request:** sahneler Godot editöründe düzenlenebilir kalsın (kodla sahne kurulmasın), kurallar `scripts/core/` altında dursun, telefon boyutunda yatay ekranda denensin.

Oyunu beğendiysen depoya bir ⭐ vermen başkalarının da bulmasına yardım eder.

## Lisans

Açık kaynak:

- **Kod:** [MIT](LICENSE)
- **Görseller, müzik ve ses efektleri:** [CC BY 4.0](LICENSE-ASSETS.md), kaynak gösterilerek serbestçe kullanılabilir
- **`addons/` içindeki editör eklentileri:** kendi MIT lisanslarıyla

## Geliştirici

**Emrah Atalay** · [eatalay.dev](https://eatalay.dev)
