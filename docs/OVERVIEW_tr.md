# Siber Güvenlik Beceri Yönlendiricisi — Projeye Genel Bakış

> Kodlama ajanları için iş akışı yönlendiricisi ve araç orkestrasyon sistemi: görevi sınıflandırır, uygun beceriyi seçer ve araçların yürütülmesi için bir çalışma düzeni sunar.

Bu depoyu ilk kez görüyorsanız buradan başlayın. Yapay zekâ ajanlarının başlatma ve yürütme talimatları İngilizce `README_AI.md` dosyasında bulunur; bu dosya ajan talimatlarının Türkçe karşılığı değildir.

## Bu proje nedir?

Cybersecurity Skills Router; Claude Code, Codex CLI, Cursor, Cline, Windsurf ve Kiro gibi kodlama odaklı yapay zekâ ajanları için geliştirilmiş bir **Beceri Yönlendiricisi + Araç Orkestrasyonu** sistemidir.

APK'ler, ikili dosyalar, ön yüz JavaScript'i, HTTP trafiği, CTF görevleri, ürün yazılımları ve güvenlik testi işleri gibi konuların tekrarlanabilir bir iş akışıyla ele alınmasına yardımcı olur. Temel yaklaşım; görev türünü ve kullanıcı amacını belirlemek, uygun beceri/yöntemi seçmek, araçların kullanılabilirliğini kontrol etmek ve sonuçları raporlamaktır.

Kısacası:

> Bu, tek bir araç yükleyicisi değildir. Yapay zekâ ajanlarının güvenlik ve tersine mühendislik görevlerini daha az tahminle ve daha düzenli bir yapıda ele almasını amaçlayan bir iş akışı sistemidir.

## Neden geliştirildi?

Genel amaçlı kodlama ajanları, güvenlik ve tersine mühendislik iş akışlarında sıklıkla zorlanır:

- Belirli bir görev için jadx, apktool, Frida, IDA, radare2 veya BurpSuite araçlarından hangisinin uygun olduğunu bilemeyebilirler.
- APK, ELF, JS, PCAP ve CTF görevlerinin her biri farklı yöntemler gerektirir.
- Araçlar, MCP sunucuları ve yerel betikler farklı bilgisayarlara dağılmış olabilir.
- Önceki deneyimler yeniden kullanılmadığında aynı hatalar tekrarlanır.
- Ajan, gerçek çalışma akışına geçmeden uzun açıklamalar üretebilir.

Proje, bu karmaşayı daha belirgin bir çalışma zinciri altında toplamayı hedefler:

```text
Kullanıcı görevi
  ↓
RULES.md
  ↓
Beceri yönlendiricisi
  ↓
Senaryoya özel beceri
  ↓
Araçlar / MCP / betikler
  ↓
Rapor + saha günlüğü
```

## Temel yetenekler

| Yetenek | Açıklama |
|---|---|
| Beceri yönlendiricisi | Görevleri hedef türüne, kullanıcı amacına ve araç zinciri gereksinimlerine göre yönlendirir. |
| Araç orkestrasyonu | jadx, apktool, Frida, radare2, IDA, BurpSuite, tarayıcılar ve betiklerle bağlantı kurar. |
| MCP entegrasyonu | BurpSuite, IDA, tarayıcı analizi ve diğer yürütme ortamlarını ajanların kullanımına sunar. |
| Başlatma betikleri | Yerel araçların durumunu algılar, otomatik veya elle kurulum konusunda yol gösterir. |
| Saha günlüğü | Görevlerden sonra yeniden kullanılabilecek dersleri, komutları, tuzakları ve örüntüleri saklar. |
| Rapor oluşturma | Analiz raporları, diyagramlar, saldırı yolları ve CTF çözüm raporları üretir. |

## Platform desteği

| Platform | Destek durumu | Giriş noktası |
|---|---|---|
| Windows | Tam ana yol | `README.md`, PowerShell betikleri |
| Kali Linux | Özelleştirilmiş destek | `kali/README-kali.md` |
| Ubuntu / Debian Linux | Genel destek | `platforms/linux_tr.md`, `skills/scripts/bootstrap-reverse.sh`, `skills/scripts/refresh-tool-index.sh` |
| macOS | Genel destek | `platforms/macos_tr.md`, `skills/scripts/bootstrap-reverse.sh`, `skills/scripts/refresh-tool-index.sh` |

Tam platform matrisi için [PLATFORMS_tr.md](PLATFORMS_tr.md) dosyasına bakın. Genel Linux ve macOS kullanıcıları, desteklenen başlatma yeteneklerini aşağıdaki komutla listeleyebilir:

```bash
bash skills/scripts/bootstrap-reverse.sh --list
```

Yalnızca araç dizinini yenilemek için:

```bash
bash skills/scripts/refresh-tool-index.sh
```

## Desteklenen yapay zekâ istemcileri

- Claude Code
- Codex CLI
- Cursor
- Cline
- Windsurf
- Kiro
- Proje kurallarını, sistem istemlerini, MCP'yi veya harici araçları yükleyebilen diğer kodlama ajanları

Depo tek bir istemciye bağlı değildir. Temel bileşenleri `RULES.md`, `skills/SKILL.md`, `skills/routing.md`, araç dizinleri, alt beceriler ve MCP/betik giriş noktalarıdır.

## Desteklenen senaryolar

| Senaryo | Ana giriş noktası |
|---|---|
| APK / Android analizi | `skills/apk-reverse/`, `skills/mobile-reverse/` |
| İkili dosya tersine mühendisliği | `skills/ida-reverse/`, `skills/binary-ninja-reverse/`, `skills/radare2/`, `skills/reverse-engineering/` |
| Ön yüz JS imzalama / parametre analizi | `skills/js-reverse/` |
| HTTP trafiği / isteği yeniden oynatma | BurpSuite MCP, anything-analyzer, tarayıcı otomasyonu |
| CTF / güvenlik yarışmaları | `CTF-Sandbox-Orchestrator/` |
| Ürün yazılımı / IoT analizi | `skills/firmware-pentest/` |
| Yama farkı / N-day analizi | `skills/patch-diff-exploit/` |
| Güvenlik testi araç zinciri | `skills/pentest-tools/` |
| LLM / ajan güvenliği | `skills/llm-security/` |
| Raporlar ve diyagramlar | `skills/docs-generator/`, `skills/diagram-generator/` |

## Depo düzeni

```text
.
├── README.md                    # Ana giriş (İngilizce)
├── README_zh.md                 # Ana giriş (Çince)
├── README_tr.md                 # Ana giriş (Türkçe)
├── README_AI.md                 # Yapay zekâ ajanı başlangıç dosyası (İngilizce)
├── RULES.md                     # Genel yönlendirme ve yürütme kuralları
├── docs/OVERVIEW.md              # Ayrıntılı genel bakış (İngilizce)
├── docs/OVERVIEW_zh.md           # Ayrıntılı genel bakış (Çince)
├── docs/ARCHITECTURE.md          # Mimari notları
├── docs/PLATFORMS.md             # Platform destek matrisi
├── skills/                      # Ana beceri dizini
│   ├── SKILL.md                 # Denetleyici giriş noktası
│   ├── routing.md               # Yönlendirme matrisi
│   ├── field-journal/           # Deneyim günlüğü
│   ├── apk-reverse/
│   ├── js-reverse/
│   ├── reverse-engineering/
│   ├── ida-reverse/
│   ├── radare2/
│   └── ...
├── CTF-Sandbox-Orchestrator/    # CTF senaryosu alt becerileri
├── burp-mcp-full/               # BurpSuite MCP denetim modülü
└── kali/                        # Kali yardımcı betikleri
```

## Hızlı başlangıç

### İnsan kullanıcılar için

1. Projeyi anlamak için bu genel bakış belgesini okuyun.
2. `README.md` dosyasını okuyun; ardından kullandığınız yapay zekâ istemcisi için resmi başlangıç/kurulum belgelerini izleyin.
3. İstemciniz için MCP, proje kuralları veya sistem talimatlarını yapılandırın.
4. Yönlendirme davranışını uygun ve yetkilendirilmiş bir örnek görevle doğrulayın.

> Kaynak belgedeki **“For AI Agents”** ve ayrıntılı örnek ajan iş akışı bölümleri doğrudan ajan talimatı içerdiği için bu Türkçe insan rehberine aktarılmamıştır. Ajan davranışını belirleyen metinler için İngilizce kaynak dosyaları kullanın.

## Bir istem paketiyle farkı nedir?

Bir istem paketi genellikle modele öneriler sunar. Bu proje ise yürütülebilir bir yapıyı öne çıkarır:

- Belirgin giriş noktaları: `RULES.md`, `SKILL.md`, `routing.md`.
- Senaryo yönlendirmesi: farklı hedefler farklı becerilere yönlendirilir.
- Yürütme ortamları: MCP, betikler ve yerel araç zincirleri.
- Deneyim geri bildirimi: tamamlanan görevler yeniden kullanılabilir bilgiyi günceller.
- Taşıma desteği: başka bir bilgisayarda araç dizinlerini yeniden tarama ve iş akışını geri yükleme.

Amaç, ajanın daha az tahmin yapması, adımları daha az atlaması ve görevleri daha güvenilir biçimde yürütmesidir.

## Güvenlik ve sorumlu kullanım

Bu proje; yetkili güvenlik araştırmaları, tersine mühendislik, CTF'ler, eğitim laboratuvarları, kurum içi güvenlik testleri ve savunma amaçlı doğrulamalar içindir. Bir hedef sistemi analiz etmeden veya test etmeden önce gerekli izne sahip olduğunuzdan emin olun.

Başlangıç README'sindeki kurallar, yetkili ortamlarda yinelenen onay döngülerini ve iş akışının takılmasını azaltmayı amaçlar. Yetkisiz erişimi, yıkıcı işlemleri veya gerçek hedeflere saldırıları teşvik etmez.

## Projenin konumlandırması

Projeyi kısa biçimde şöyle tanımlayabiliriz:

> Tersine mühendislik, güvenlik testi ve CTF görevlerini yönlendirilebilir, yürütülebilir ve yeniden kullanılabilir iş akışlarına dönüştüren; yerel araçlar için MCP/betik entegrasyonları sunan bir kodlama ajanı Beceri Yönlendiricisi tasarladım ve açık kaynak olarak yayımladım.

Anahtar kelimeler: AI Agent, Skill Router, Tool Orchestration, MCP, Workflow Automation, Security Analysis, Field Journal.

## İlgili belgeler

- [README_tr.md](../README_tr.md): Ana giriş (Türkçe)
- [README.md](../README.md): Ana giriş (İngilizce)
- [README_zh.md](../README_zh.md): Ana giriş (Çince)
- [README_AI.md](../README_AI.md): Yapay zekâ ajanı başlangıç dosyası
- [OVERVIEW.md](OVERVIEW.md): Genel bakış (İngilizce)
- [OVERVIEW_zh.md](OVERVIEW_zh.md): Genel bakış (Çince)
- [PLATFORMS_tr.md](PLATFORMS_tr.md): Platform destek matrisi (Türkçe)
- [PLATFORMS.md](PLATFORMS.md): Platform destek matrisi (İngilizce)
- [platforms/linux_tr.md](platforms/linux_tr.md): Genel Linux kurulumu (Türkçe)
- [platforms/linux.md](platforms/linux.md): Genel Linux kurulumu (İngilizce)
- [platforms/macos_tr.md](platforms/macos_tr.md): macOS kurulumu (Türkçe)
- [platforms/macos.md](platforms/macos.md): macOS kurulumu (İngilizce)
- [RULES.md](../RULES.md): Genel yürütme kuralları
- [ARCHITECTURE.md](ARCHITECTURE.md): Mimari notları
- [skills/routing.md](../skills/routing.md): Yönlendirme matrisi
- [burp-mcp-full/README.md](../burp-mcp-full/README.md): BurpSuite MCP modülü

## Lisans

MIT Lisansı. [LICENSE](../LICENSE) dosyasına bakın.
