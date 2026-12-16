# YeşilAdım — Deneyap Kart Tabanlı Topraksız Tarım Sistemi ve Masaüstü Uygulaması

Deneyap Kart (ESP32 tabanlı) ile çalışan, hiç bilmeyenler için sıfırdan adım adım **Topraksız Tarım (Hidroponik)** kurulum rehberi, Arduino kontrol yazılımı ve Windows masaüstü/web takip asistanı.

![Sistem Şeması](1_sistem_semasi.png)

## Özellikler

- **Bitki Bazlı Günlük Takip:** Kıvırcık Marul (35 gün), Fesleğen (28 gün) ve Taze Nane (30 gün) için evre bazlı ilerleme çubuğu ve günlük yapılacaklar listesi.
- **Canlı Sensör İzleme & Röle Kontrolü:** Ortam sıcaklığı, nemi, ışık şiddeti ve hazne su seviyesini anlık takip etme; pompa ve yetiştirme LED'ini otomatik veya manuel yönetme.
- **Kalıcı Yerel Kayıt:** Masaüstü uygulamasında (`YesilAdım.exe`) tüm ayarlar, görev tikleri, IP adresi ve özel hatırlatıcılar `%APPDATA%\YesilAdim\state.json` dosyasında saklanır.
- **0'dan Kurulum Rehberi & Pin Tablosu:** Fiziksel kurulum adımları, Deneyap Kart pin tablosu ve sistem şeması uygulama içinde yerleşiktir.
- **Akıllı Hatırlatıcılar:** Su seviyesi <%25 olduğunda veya sıcaklık/ışık sınır dışına çıktığında anlık uyarı verir; özel hatırlatıcı eklemeye izin verir.

## İndirme ve Kurulum (Windows & Android)

Hazır derlenmiş dosyaları [GitHub Releases](https://github.com/sibumigo/YesilAdim-Deneyap-Topraksiz-Tarim/releases/latest) sayfasından indirebilirsiniz:

1. **Android Uygulaması (`YesilAdim.apk`)** — Android 7.0+ telefonlara doğrudan kurulur; aynı Wi-Fi ağındaki Deneyap Kart'a bağlanır ve ayarları yerel olarak saklar.
2. **Windows Kurulum Sihirbazı (`YesilAdim_Setup_v1.0.0.exe`)** — Başlat Menüsü ve Masaüstü kısayollarıyla birlikte tam kurulum yapar (Deneyap Kart kodu ve rehber dahil).
3. **Windows Taşınabilir Sürüm (`YesilAdim.exe`)** — Kurulum gerektirmeden doğrudan çalışır.

## Donanım ve Pin Bağlantıları

| Modül / Sensör | Modül Pini | Deneyap Kart Pini | Açıklama |
| :--- | :--- | :--- | :--- |
| **DHT11 (Sıcaklık/Nem)** | VCC / GND / DATA | 3.3V / GND / **D0** | Ortam sıcaklığı ve nemini okur |
| **Işık Sensörü** | VCC / GND / AO | 3.3V / GND / **A0** | Ortam ışık şiddetini analog okur |
| **Su Seviye Sensörü** | VCC / GND / S | 3.3V / GND / **A1** | Haznedeki su miktarını ölçer |
| **2 Kanal Röle (Pompa)** | IN1 | **D1** | Su sirkülasyon pompasını açıp kapatır |
| **2 Kanal Röle (LED)** | IN2 | **D2** | Bitki yetiştirme ışığını kontrol eder |
| **Röle Besleme** | VCC / GND | 5V / GND | Röle bobin beslemesi |

Detaylı montaj adımları için [2_kurulum_ve_baglanti_rehberi.md](2_kurulum_ve_baglanti_rehberi.md) dosyasına bakın.

## Deneyap Kart Kodu Kurulumu

1. Arduino IDE içerisinden **`DHT sensor library`** kütüphanesini yükleyin.
2. [3_deneyap_kart_kodu/3_deneyap_kart_kodu.ino](3_deneyap_kart_kodu/3_deneyap_kart_kodu.ino) dosyasını açın.
3. `ssid` ve `password` alanlarına kendi Wi-Fi bilgilerinizi yazıp Deneyap Kart'a yükleyin.
4. Seri Port ekranında görünen IP adresini YeşilAdım uygulamasındaki **Sensörler > Deneyap Kart IP Bağlantısı** alanına girin.

### Kart HTTP API Uç Noktaları
- `GET /durum` → `{ temp, hum, light, water, pump, led, auto, sensorOk, uptime }`
- `GET /kontrol?auto=1` veya `GET /kontrol?pump=1&led=0` → Röleleri veya otomatik modu günceller.

## Kaynaktan Derleme (Geliştiriciler İçin)

### Windows EXE ve Setup
Gereksinimler: Python 3.12+, Edge WebView2 Runtime, Inno Setup 6.

```powershell
python -m venv .venv
.\.venv\Scripts\python.exe -m pip install -r requirements.txt
.\build.ps1
```

### Android APK
Gereksinimler: OpenJDK 17, Android SDK (`platforms;android-34`, `build-tools;34.0.0`).

```powershell
.\build_apk.ps1
```

Derleme çıktıları:
- `dist\YesilAdim.exe`
- `installer\YesilAdim_Setup_v1.0.0.exe`
- `dist\YesilAdim.apk`
