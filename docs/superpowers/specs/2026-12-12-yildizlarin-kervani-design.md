# Yıldızların Kervanı: Tasarım

## Amaç ve neden
Godot'u pratikte hızlıca öğrenmek (kullanıcı terimleri arka planda öğrenir, işin büyük kısmı AI ile yapılır) ve sonunda mobilde oynanabilir, cilalı bir 2D İslami oyun çıkarmak. Bu oyun hem öğrenme aracı hem de ilk yayınlanabilir indie oyun adayıdır.

## Hikâye
Yıl 1100, İpek Yolu. Genç kervancı, yaşlı ustasından pusula ve yıldız haritası devralır. Kervanı gece çölünde yıldızlara bakarak şehirlere ulaştırır: Mekke yolu, Şam, Buhara, Semerkant, vb. Yol arkadaşları kurgusal karakterlerdir (örn. Endülüslü astronom Zeynep). Değerler: yardımlaşma, tevekkül, ilim.

## Hedefler
- Dikey, tek parmakla oynanan, Android'de çalışan oyun.
- 5 bölüm (şehir), her biri yaklaşık 90 saniye.
- Cila: sprite'lar, ses efektleri, hafif enstrümantal müzik, partikül efektleri (kum fırtınası, yıldız parıltısı, toplama kıvılcımı).
- Kullanıcı Godot temellerini (sahne/node, input, çarpışma, spawn, partikül, ses, export) bu projeyle öğrenir.

## Hedef dışı
- Kaynak yönetimi, ekonomi, derin hikâye dalları (B seçeneği).
- Çok oyunculu, online özellikler, reklam/satın alma (ilk sürümde).
- iOS export (ilk sürümde).

## Anti-hedef
- Peygamber, melek veya kutsal figür çizimi, yüksek tempolu veya sazlı müzik, oyunu İslami hassasiyetle çelişen hale getirecek içerik.
- Öğrenmeyi yavaşlatacak aşırı kapsam.

## Kısıtlar
- Sprite üretimi Nano Banana ile yapılacak (stil tutarlılığı için sabit stil tarifi ve ortak palet gerekir).
- Mobil dikey ekran, referans çözünürlük 1080x1920.
- Tek dokunuş/kaydırma kontrolü.

## Yaklaşımlar
- **A) Sonsuz akış (seçildi):** Kervan otomatik ilerler, oyuncu sağa-sola yönlendirir; su, hurma ve yıldız toplar; kum fırtınası, yılan ve haydut kampından kaçar; bölüm sonunda 1-3 yıldız alır. Artı: en hızlı öğrenme, az içerik. Eksi: derinlik düşük.
- **B) Kaynak yönetimi:** Su/yem/moral dengesi ve yol kararları. Artı: derin. Eksi: öğrenme yükü ve içerik çok.
- Seçim: A (kullanıcı seçti). Sonradan B'nin öğeleri güncelleme olarak eklenebilir.

## Teknik kararlar
- Godot 4.8, GDScript.
- Sahneler: Ana Menü, Oyun, Bölüm Sonu, Ayarlar.
- Engeller ve toplanabilirler için basit spawner; çarpışma için Area2D.
- Zorluk, bölüm başına hız ve engel sıklığıyla artar.
- Kayıt: bölüm başına en yüksek yıldız sayısı, basit yerel dosya.
- Android export önce, debug APK ile test.

## Sıralama
1. Proje kurulumu, dikey ekran ayarları.
2. Gri kutularla oynanabilir prototip (hareket, spawn, çarpışma, skor).
3. Menü ve bölüm akışı.
4. Nano Banana sprite listesi ve entegrasyon.
5. Ses ve müzik.
6. Partikül efektleri ve cila.
7. Android export ve cihazda test.

## Builder'a bırakılanlar
Tam sprite ölçüleri, ses dosyası kaynakları, bölüm içerik detayları, denge ayarları.
