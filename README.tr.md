# Perde

<img src="Resources/icon.png" width="96" alt="">

**Ekranını paylaşmadan önce özel şeylerini gizle, aynı tuşla hepsini geri getir.**

[English](README.md)

![Kısayola basınca masaüstü dosyaları, duvar kâğıdı ve özel sohbet gizleniyor, sunum açık kalıyor.](demo/demo.tr.gif)

<sub>Bu bir çizimdir, ekran kaydı değildir.</sub>

Perde, macOS 14 ve üzeri için küçük bir menü çubuğu uygulaması. ⌃⌥⌘P tuşlarına basınca:

- masaüstü simgelerini, araç takımlarını ve istersen duvar kâğıdını örter
- seçtiğin uygulamaları gizler, yeniden açılırlarsa yine gizler
- bir kerelik kurulumdan sonra bildirimleri susturur

Yeniden basınca her şey geri gelir. Zaten gizlemiş olduğun uygulamalar gizli kalır.

## Kurulum

1. [Son sürümden](https://github.com/gencaykete/perde/releases/latest) zip dosyasını indir, aç ve Perde'yi Uygulamalar klasörüne taşı.
2. Perde'yi aç. Uygulama Apple tarafından onaylanmadığı için macOS onu denetleyemediğini söyler. Uyarıyı kapat.
3. Sistem Ayarları > Gizlilik ve Güvenlik bölümünde aşağı in, Perde'nin yanındaki **Yine de Aç** düğmesine bas. Bu bir kez gerekir.

İstemezsen kendin derleyebilirsin. Apple işlemcili ve Intel Mac'lerde çalışır.

## Derleme

Yalnızca Xcode Command Line Tools gerekir.

```bash
./scripts/build-app.sh
open build/Perde.app
```

## Bildirimleri susturma

macOS, Rahatsız Etme modunu yalnızca Kestirmeler uygulamasının açmasına izin verir. “Odağı Ayarla” eylemiyle iki kestirme oluştur: `Perde On` Rahatsız Etme'yi kapatılana kadar açsın, `Perde Off` kapatsın. Rahatsız Etme önceden açıksa her şeyi geri getirmek onu kapatır.

Susturma başarısız olursa menü çubuğundaki simge uyarı üçgenine dönüşür.

## Bilmende fayda var

- Perde dosyalarını, masaüstü ayarlarını ve duvar kâğıdını değiştirmez. Önlerine bir pencere koyar; uygulama kapanırsa hepsi yeniden görünür.
- Bir uygulama ekranı paylaşmaya başlayınca gizlemeyi önerebilir. macOS bunun için resmî bir yol sunmadığından yalnızca buna güvenme.
- Tek tek pencereleri veya tarayıcı sekmelerini değil, uygulamanın tamamını gizler.
- Ağa istek göndermez; ekran kaydı veya erişilebilirlik izni istemez.

## Test

```bash
./scripts/test.sh
```

## Lisans

MIT
