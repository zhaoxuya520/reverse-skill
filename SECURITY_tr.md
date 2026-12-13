# Güvenlik Politikası ve Güven Sınırları

## Güvenlik açığı bildirme

Çalıştırılabilir betiklerde, başlatma/kurulum yollarında, CI iş akışlarında, MCP köprülerinde veya kimlik bilgisi işleme süreçlerinde bir güvenlik açığı bulursanız [özel GitHub güvenlik bildirimi](https://github.com/zhaoxuya520/reverse-skill/security/advisories/new) kullanın. Herkese açık bir issue içine geçerli kimlik bilgileri veya üçüncü taraf hedeflere ait veriler eklemeyin.

## Depo güven modeli

Depoda iki farklı bileşen yüzeyi bulunur:

- **Çalıştırılabilir yüzey:** Betikler, CI iş akışları, Burp köprüsü ve derleme araçları. Bunlar dosya oluşturabilir, açıkça seçilmiş araçları kurabilir, yerel hizmetleri başlatabilir veya açıkça seçilmiş bir MCP istemcisinin yapılandırmasını güncelleyebilir.
- **Pasif araştırma yüzeyi:** Markdown/JSON çalışma kılavuzları ve payload koleksiyonları. Bu dosyalar başlatma veya yönlendirme betikleri tarafından çağrılmaz; ancak içerdikleri exploit imzaları antivirüs ürünlerini tetikleyebilir.

Depodaki talimatlar, bir kullanıcının veya harici yapay zekâ istemcisinin sağlanan giriş betiklerini atlayıp bir aracı doğrudan çağırmasını teknik olarak engelleyemez. Uygulanan sınır, deponun kendi yönlendirme/vaka/başlatma yollarını kapsar; harici istemciler ve MCP sunucuları kendi izin ve politika denetimlerine sahiptir.

## Payload koleksiyonu ve antivirüs tespitleri

`skills/pentest-tools/src-hunter/references/payloader/` dizini, çalıştırılabilir olmayan, güvenlik araştırmasında kullanılan metin dizelerini içerir. Özellikle `waf-bypass.md`, kötü amaçlı yazılım imzalarıyla eşleşebilecek PHP/görsel-poliglot ve kodlanmış web-shell örnekleri barındırır. Depoyu klonlayabilmek amacıyla antivirüs korumasını devre dışı bırakmayın.

Çalışma ağacındaki bir dosya karantinaya alınırsa Git nesnelerini inceleyin; payload koleksiyonuna erişimi açıkça yetkilendirin ve kapsam denetimine tabi tutun; yayımdan önce veri kümesi karmasındaki her değişikliği gözden geçirin. Mevcut inceleme [2026-09-03 tarihli güvenlik değerlendirmesinde](docs/SECURITY-REVIEW-2026-09-03.md) belgelenmiştir.

## Gerekli kontroller

```text
python3 skills/scripts/verify-repository-security.py
python3 skills/scripts/verify-doc-links.py
powershell -File skills/scripts/verify-routing-coherence.ps1
powershell -File skills/scripts/smoke.ps1
```

CI ayrıca Gradle Wrapper'ı resmî Gradle eylemiyle doğrular. Otomatik kurulum yetenekleri `bootstrap-manifest.json` ile sınırlıdır; ticari araçlar hiçbir zaman otomatik olarak indirilmez.
