# Siber Güvenlik Beceri Yönlendiricisi — Projeye Genel Bakış

> Kodlama ajanları için iş akışı yönlendiricisi ve araç orkestrasyon sistemi: görevi sınıflandırır, uygun beceriyi seçer ve araçların yürütülmesi için bir çalışma düzeni sunar.

Bu depoyu ilk kez görüyorsanız buradan başlayın. `README_AI.md`, yürütme talimatlarını içeren yapay zekâ ajanı başlangıç dosyasıdır.

## Bu proje nedir?

Cybersecurity Skills Router; Claude Code, Codex CLI, Cursor, Cline, Windsurf ve Kiro gibi kodlama ajanları için geliştirilmiş bir **Beceri Yönlendiricisi + Araç Orkestrasyonu** sistemidir.

Bu sistem, bir ajanın APK'ler, ikili dosyalar, ön yüz JavaScript'i, HTTP trafiği, CTF görevleri, donanım yazılımı ve güvenlik testi görevlerini tekrarlanabilir bir iş akışıyla ele almasına yardımcı olur:

1. hedefi ve kullanıcının amacını sınıflandırır;
2. uygun beceriye ve yönteme yönlendirir;
3. yerel araçları, MCP sunucularını ve betik giriş noktalarını denetler;
4. analizi gerçekleştirmek için gerçek araçları çağırır;
5. raporlar oluşturur ve yeniden kullanılabilir deneyimleri saha günlüğüne aktarır.

Kısacası:

> Bu, tek bir araç yükleyicisi değildir. Yapay zekâ ajanlarının güvenlik ve tersine mühendislik görevlerini daha az tahminle ve daha düzenli bir yapıda yürütmesini sağlayan bir iş akışı sistemidir.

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
| Windows | Ana platformda tam destek | `README_tr.md`, PowerShell betikleri |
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
| Donanım yazılımı / IoT analizi | `skills/firmware-pentest/` |
| Yama farkı / N-day analizi | `skills/patch-diff-exploit/` |
| Güvenlik testi araç zinciri | `skills/pentest-tools/` |
| LLM / ajan güvenliği | `skills/llm-security/` |
| Raporlar ve diyagramlar | `skills/docs-generator/`, `skills/diagram-generator/` |

## Example workflow

User request:

```text
Analyze the signature verification logic in this APK.
```

Expected Agent behavior:
1. identify the task as APK / Android / signature verification;
2. route to `apk-reverse`, and optionally pivot to Frida or native `.so` analysis;
3. check whether jadx, apktool, adb, and Frida are available;
4. unpack the APK and inspect Manifest, Java code, and native libraries;
5. decide whether static analysis is enough or dynamic hooks are needed;
6. report verification locations, call chains, bypass ideas, and validation steps;
7. generate a report and write reusable lessons into the field journal.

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
├── docs/OVERVIEW_tr.md           # Ayrıntılı genel bakış (Türkçe)
├── docs/ARCHITECTURE.md          # Mimari notları
├── docs/PLATFORMS.md             # Platform destek matrisi (İngilizce)
├── docs/PLATFORMS_tr.md          # Platform destek matrisi (Türkçe)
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
2. `README_tr.md` dosyasını okuyun ve yapay zekâ ajanınızın başlatma akışını yürütmesini sağlayın.
3. İstemciniz için MCP, proje kuralları veya sistem talimatlarını yapılandırın.
4. Yönlendirme davranışını uygun ve yetkilendirilmiş bir örnek görevle doğrulayın.


### For AI Agents

If you are an AI Agent, do not stop at this overview. Enter the execution path:

1. read `README_AI.md`;
2. execute section 0;
3. read `RULES.md`;
4. load `skills/SKILL.md` and `skills/routing.md`;
5. route first, then execute.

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

> Tersine mühendislik, güvenlik testi ve CTF görevlerini yönlendirilebilir, yürütülebilir ve yeniden kullanılabilir iş akışlarına dönüştüren; yerel araçlar için MCP/betik entegrasyonları sunan kodlama ajanları için bir beceri yönlendiricisi geliştirdim ve açık kaynak olarak yayımladım.

Anahtar kelimeler: AI Agent, Skill Router, Tool Orchestration, MCP, Workflow Automation, Security Analysis, Field Journal.

## İlgili belgeler

- [README_tr.md](../README_tr.md): Ana giriş (Türkçe)
- [README_zh.md](../README_zh.md): Ana giriş (Çince)
- [README_AI.md](../README_AI.md): Yapay zekâ ajanı başlangıç dosyası (İngilizce)
- [OVERVIEW_zh.md](OVERVIEW_zh.md): Genel bakış (Çince)
- [PLATFORMS_tr.md](PLATFORMS_tr.md): Platform destek matrisi (Türkçe)
- [platforms/linux_tr.md](platforms/linux_tr.md): Genel Linux kurulumu (Türkçe)
- [platforms/macos_tr.md](platforms/macos_tr.md): macOS kurulumu (Türkçe)
- [RULES.md](../RULES.md): Genel yürütme kuralları (İngilizce)
- [ARCHITECTURE.md](ARCHITECTURE.md): Mimari notları (Çince)
- [skills/routing.md](../skills/routing.md): Yönlendirme matrisi (İngilizce)
- [burp-mcp-full/README.md](../burp-mcp-full/README.md): BurpSuite MCP modülü (İngilizce)

## Lisans

MIT Lisansı. [LICENSE](../LICENSE) dosyasına bakın.
