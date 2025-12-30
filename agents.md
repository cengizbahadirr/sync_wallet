# Sync Wallet - AI Agent Rules & Standards

## Proje Kimliği
- [cite_start]**Proje Adı:** Sync Wallet 
- [cite_start]**Sahibi:** Cengiz Bahadır KAYA (Öğrenci No: 2221032035) 
- [cite_start]**Teknoloji:** Flutter, Firebase, Cloud Firestore [cite: 4, 8]

## Temel Çalışma Prensipleri
1. **Önce Planla:** Herhangi bir kod yazmadan önce `PLAN.md` dosyasını oluştur veya güncelle. Yapılacak işin mimarisini dokümante etmeden koda başlama.
2. **Kısa ve Temiz Kod (Refactor):** Her zaman en küçük "attack surface" (hata yüzeyi) ve en düşük token maliyeti için kodu küçük, modüler ve temiz tut. Industry-standard (SOLID) dışına çıkma.
3. **Dokümantasyon:** Yeni bir pattern veya sistem kararı alındığında burayı (`agents.md`) güncelle.
Dokümantasyon Kuralı: Proje kapsamı ve iş mantığı için REQUIREMENTS.md dosyasını ana kaynak (Single Source of Truth) olarak kullan. PDF'teki tüm direktifler bu dosyaya aktarılmıştır. Kod yazarken her fonksiyonun bu dokümandaki hangi maddeyi karşıladığını kontrol et.
4. **Hata Analizi:** Belirli aralıklarla "non-industry standard" analizleri yap ve `ANALYSIS.md` dosyasına potansiyel sorunları yaz.

## Test Standartları
1. **Unit Test:** Her yeni fonksiyon veya model için `test/` klasöründe karşılık gelen bir unit test dosyası OLMALIDIR.
2. **E2E Test:** Önemli akışlar (harcama ekleme, borç sıfırlama) için test scriptleri hazırla.
3. **Otomatik Çalıştırma:** Kod değişikliğinden sonra tüm testleri otomatik olarak çalıştır ve raporla.

## Sistem Spesifikasyonları
- **OS:** macOS
- **Text Processing:** Varsayılan `awk` yerine `brew` ile kurulan `gawk` kullanılacaktır. Komutlarda `gawk` ismini kullan.
- **Git:** Her başarılı ve stabil adımdan sonra açıklayıcı bir commit atılacaktır.

## [cite_start]Veri Yapısı (PDF Referansları) [cite: 9-58]
- [cite_start]Modül 1: Kişisel Finans (İşlem Ekleme, Dashboard, Pasta Grafik). [cite: 9-27]
- [cite_start]Modül 2: Sosyal Harcama (Arkadaş Yönetimi, Ortak Harcama, Borç/Alacak Dengesi, Sıfırlama). [cite: 28-58]