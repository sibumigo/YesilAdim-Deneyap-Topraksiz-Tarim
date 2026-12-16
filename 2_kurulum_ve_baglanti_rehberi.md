# Deneyap Kart Tabanlı Topraksız Tarım Sistemi - Kurulum ve Pin Bağlantı Rehberi

## 1. Gerekli Malzemeler (Meslek Lisesi Atölye Listesi)
1. **Deneyap Kart** (1 adet)
2. **DHT11 veya DHT22 Sıcaklık ve Nem Sensörü** (1 adet)
3. **Işık (LDR / UV) Sensör Modülü** (1 adet)
4. **Su Seviye Sensörü** (1 adet)
5. **2 Kanallı 5V Röle Modülü** (1 adet)
6. **Mini Dalgıç Su Pompası (5V veya 12V)** (1 adet)
7. **Bitki Yetiştirme LED Şeridi (Full Spectrum)** (1 adet)
8. **Topraksız Tarım Haznesi (Kapaklı Plastik Kutu, File Saksılar, Kaya Yünü/Kokopit ve Besin Çözeltisi)**
9. **Jumper Kablolar, Breadboard ve Uygun Adaptör (5V 2A / 12V 2A)**

---

## 2. Pin Bağlantı Tablosu (Deneyap Kart)
| Modül / Sensör | Modül Pini | Deneyap Kart Pini | Açıklama |
| :--- | :--- | :--- | :--- |
| **DHT11 (Sıcaklık/Nem)** | VCC / GND / DATA | 3.3V / GND / **D0** | Ortam sıcaklığı ve nemini okur |
| **Işık Sensörü** | VCC / GND / AO | 3.3V / GND / **A0** | Ortam ışık şiddetini analog okur |
| **Su Seviye Sensörü** | VCC / GND / S | 3.3V / GND / **A1** | Haznedeki su miktarını ölçer |
| **2 Kanal Röle (Pompa)** | IN1 | **D1** | Su sirkülasyon pompasını açıp kapatır |
| **2 Kanal Röle (LED)** | IN2 | **D2** | Bitki yetiştirme ışığını kontrol eder |
| **Röle Besleme** | VCC / GND | 5V / GND | Röle bobin beslemesi |

---

## 3. Adım Adım Fiziksel Kurulum (6 Adımda)
1. **Hazne Hazırlığı:** Işık geçirmeyen (yosun önleyici) kapaklı bir plastik kutunun kapağına file saksı çapında 4–6 adet delik açın.
2. **Su Pompası Yerleşimi:** Mini dalgıç pompayı haznenin tabanına sabitleyin. Hortumu üstteki bitki kök hizasına veya sirkülasyon hattına yönlendirin.
3. **Su Seviye Sensörü Montajı:** Sensörü hazne iç duvarına, su minimum seviyenin altına düştüğünde uyaracak yükseklikte sabitleyin (elektronik üst kısmı suya değmemelidir).
4. **Aydınlatma Montajı:** Bitki yetiştirme LED'ini fidelerin 20–25 cm üzerine gelecek şekilde çerçeveye sabitleyin.
5. **Elektronik Bağlantılar:** Deneyap Kart'ı suya uzak, korumalı bir proje kutusuna yerleştirin ve yukarıdaki pin tablosuna göre bağlantıları tamamlayın.
6. **Yazılım ve Masaüstü/Web Uygulaması:** Arduino IDE üzerinden `DHT sensor library` kütüphanesini kurup `3_deneyap_kart_kodu/3_deneyap_kart_kodu.ino` kodunu karta yükleyin; ardından Windows için `YesilAdim.exe` uygulamasını (veya `4_mobil_uygulama.html` dosyasını) açarak kullanmaya başlayın.

---

## 4. Windows Masaüstü Uygulaması ve Kurulum Paketi
- **Kurulum Sihirbazı (`YesilAdim_Setup_v1.0.0.exe`):** Uygulamayı Başlat Menüsü ve Masaüstü kısayollarıyla birlikte kurar, rehber ve Deneyap Kart kodunu da kurulum klasörüne kopyalar.
- **Taşınabilir Sürüm (`YesilAdim.exe`):** Kurulum gerektirmeden doğrudan çalıştırılabilir. Tüm görev, bitki seçimi, hatırlatıcı ve IP ayarları `%APPDATA%\YesilAdim\state.json` dosyasında kalıcı olarak saklanır.

---

## 5. Deneyap Kart HTTP API Uç Noktaları
Deneyap Kart aynı Wi-Fi ağı üzerinde aşağıdaki uç noktaları sunar:
- `GET /durum`: Anlık sensör ve röle durumunu JSON olarak döner (`temp`, `hum`, `light`, `water`, `pump`, `led`, `auto`, `sensorOk`, `uptime`).
- `GET /kontrol?auto=1` veya `GET /kontrol?pump=1&led=0`: Otomatik modu veya pompa/LED rölelerini uzaktan kontrol eder ve güncel durumu JSON olarak döner.
