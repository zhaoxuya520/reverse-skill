<p align="center">
  <img src="https://cdn.jsdelivr.net/gh/webkubor/free-imgbed@main/reverse-skill/reverse-skill.webp" alt="reverse-skill" width="140" />
</p>
<h1 align="center">reverse-skill</h1>
<h3 align="center">Siber Güvenlik Beceri Yönlendiricisi · Tersine Mühendislik Beceri Paketi</h3>

<p align="center"><em style="font-family: Georgia, serif; font-size: 1.2em; color: #777;">Karanlık sularda yol al, akıntıya karşı ilerle.</em></p>
<p align="center">
  <a href="https://github.com/zhaoxuya520/reverse-skill/releases"><img src="https://img.shields.io/badge/release-v1.0.1-blue" alt="release v1.0.1"></a>
  <a href="https://github.com/zhaoxuya520/reverse-skill/stargazers"><img src="https://img.shields.io/github/stars/zhaoxuya520/reverse-skill?style=flat&logo=github" alt="stars"></a>
  <a href="https://github.com/zhaoxuya520/reverse-skill/forks"><img src="https://img.shields.io/github/forks/zhaoxuya520/reverse-skill?style=flat&logo=github" alt="forks"></a>
  <a href="https://github.com/zhaoxuya520/reverse-skill/issues"><img src="https://img.shields.io/github/issues/zhaoxuya520/reverse-skill?style=flat&logo=github" alt="issues"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-MIT-green" alt="license"></a>
  <a href="CHANGELOG.md"><img src="https://img.shields.io/badge/changelog-Keep%20a%20Changelog-orange" alt="changelog"></a>
</p>
<p align="center">
<a href="https://trendshift.io/repositories/43969?utm_source=repository-badge&amp;utm_medium=badge&amp;utm_campaign=badge-repository-43969" target="_blank" rel="noopener noreferrer"><img src="https://trendshift.io/api/badge/repositories/43969" alt="zhaoxuya520%2Freverse-skill | Trendshift" width="250" height="55"/></a>
  <a href="https://trendshift.io/repositories/43969?utm_source=trendshift-badge&amp;utm_medium=badge&amp;utm_campaign=badge-trendshift-43969" target="_blank" rel="noopener noreferrer"><img src="https://trendshift.io/api/badge/trendshift/repositories/43969/daily" alt="zhaoxuya520%2Freverse-skill | Trendshift" width="250" height="55"/></a>
</p>
<br/>
<p align="center">
  <a href="#hakkinda">Hakkında</a> ·
  <a href="#baslangic">Başlarken</a> ·
  <a href="#kullanim">Kullanım</a> ·
  <a href="https://reverse.apivix.com/docs/">Eğitim</a> ·
  <a href="skills/MASTER-ROUTING.md">Hızlı yönlendirme</a> ·
  <a href="skills/routing.md">Yönlendirme</a> ·
  <a href="skills/ops/">Operasyon sözleşmeleri</a> ·
  <a href="README_AI.md">Yapay zekâ başlangıç rehberi</a> ·
  <a href="#sponsorlar">Sponsorlar</a> ·
  <a href="#katki">Katkıda bulunma</a>
</p>
<p align="center">
  🌐 <a href="README.md">English</a> · <a href="README_zh.md">中文</a> · <strong>Türkçe</strong> ·
  <a href="https://reverse.apivix.com/">Proje web sitesi</a> ·
  <a href="https://reverse.apivix.com/docs/">Çevrimiçi eğitim</a>
</p>

<br/>

<a id="hakkinda"></a>
## Hakkında

> **Bir yapay zekâ ajanıysanız [README_AI.md](README_AI.md) dosyasına geçin ve talimatları aynen izleyin.**

Bir yapay zekâ ajanı (Claude Code, Codex, Cursor, OpenCode veya uyumlu başka bir istemci) bir APK, ikili dosya, ön yüz JavaScript şifrelemesi, CTF görevi ya da sızma testi hedefiyle karşılaştığında bu paket, komutları tahmin etmek yerine onu uygun yönteme yönlendirir, kullanılabilir araçları denetler ve tekrarlanabilir bir iş akışı yürütür.

```
Kullanıcı görevi
  → RULES.md
  → MASTER-ROUTING / master-route.ps1|.sh (PRIMARY)
  → case-init / scope.md (yetkilendirme + network_profile; hazır olana kadar hedefte işlem YOK)
  → Senaryoya özel beceri → araçlar / MCP / betikler
  → zaman çizelgesi + Kanıt→Bulgu→Yol → rapor + saha günlüğü
```

**Bu proje neden var?**
- Yapay zekâ ajanları belirli bir görev için jadx, apktool, Frida, IDA veya BurpSuite araçlarından hangisini kullanacağını her zaman bilemez.
- APK, ELF, JS, PCAP ve CTF görevlerinin her biri farklı çalışma kılavuzları gerektirir.
- Araçlar, MCP sunucuları ve betikler farklı bilgisayarlara dağılmış durumdadır.
- Deneyimler yeniden kullanılmadığı için aynı hatalar tekrarlanır.

### Mevcut durum

| Yönlendirme kuralları | Regresyon kıyaslama kümesi | Temel beceri modülleri | CI platformları | İstemci modeli |
|---:|---:|---:|---|---|
| 44 (R0–R45) | 221 test senaryosu | Takip edilen 45 modül | Windows + Ubuntu | İstemciden bağımsız |

Yönlendirme çekirdeği tek bir yapılandırma tanımı üzerinden çalışır, platformlar arası CI ile doğrulanır ve isteğe bağlı istemci bağdaştırıcılarından ayrı tutulur.

PRIMARY yönlendirme zinciri: [skills/MASTER-ROUTING.md](skills/MASTER-ROUTING.md) · Tam matris: [skills/routing.md](skills/routing.md) · Operasyonlar: [skills/ops/](skills/ops/)

<br/>

<div align="center">
  <a href="https://www.star-history.com/?repos=zhaoxuya520%2Freverse-skill&amp;type=date&amp;legend=top-left">
    <img src="https://history.apivix.com/star-history.svg?v=hourly-v1" alt="zhaoxuya520/reverse-skill yıldız geçmişi grafiği" width="650" />
  </a>
</div>

<br/>
<p align="right">(<a href="#hakkinda">başa dön</a>)</p>

<a id="sponsorlar"></a>
## Sponsorlar
<table>
  <tr>
    <td align="center" width="220">
      <a href="https://www.ucloud.cn/site/active/astraflow?ytag=geo_waituo_reverse">
        <img src="https://cdn.jsdelivr.net/gh/webkubor/free-imgbed@main/reverse-skill/ucloud-astraflow.png" alt="UCloud AstraFlow" width="110" />
      </a>
      <br />
      <strong>AstraFlow</strong>
    </td>
    <td>
      <strong><a href="https://www.ucloud.cn/site/active/astraflow?ytag=geo_waituo_reverse">UCloud AstraFlow</a></strong>, Kimi K3, DeepSeek V4/V3, Qwen 3, GLM 5.2 ve HappyHorse dâhil 200'den fazla önde gelen açık kaynak modele tek tıkla erişim sağlar. Model eğitimi gerekmez; kutudan çıktığı gibi kullanıma hazırdır.
    </td>
  </tr>
  <tr>
    <td align="center" width="220">
      <a href="https://www.atlascloud.ai/?ref=W3Q77C">
        <img src="https://cdn.jsdelivr.net/gh/webkubor/free-imgbed@main/reverse-skill/atlas-cloud.svg" alt="Atlas Cloud" width="190" />
      </a>
      <br />
      <a href="https://www.atlascloud.ai/oss-program">
        <img src="https://www.atlascloud.ai/oss-program/powered-by-atlas-cloud.svg" alt="Powered by Atlas Cloud" height="24" />
      </a>
    </td>
    <td>
      <strong><a href="https://www.atlascloud.ai/?ref=W3Q77C">Atlas Cloud</a></strong>, 400'den fazla seçilmiş görüntü, video, ses, 3B ve dil modeline birleşik API erişimi sağlayan çok modlu bir yapay zekâ çıkarım platformudur. Atlas Cloud; platformlar arası yönlendirme doğrulaması, belgelendirme ve açık güvenlik iş akışları için reverse-skill projesine model hizmetleriyle destek verir.
    </td>
  </tr>
  <tr>
    <td align="center" width="220">
      <a href="https://gokite.ai/">
        <img src="https://gokite.ai/images/Kite_Logo.svg" alt="Kite AI" width="150" />
      </a>
    </td>
    <td>
      <strong><a href="https://gokite.ai/">Kite AI</a></strong>, ajan ekonomisi için kimlik ve ödeme altyapısı geliştirir. Desteği, reverse-skill'in açık kaynak bakımının, yönlendirme kıyaslamalarının ve platformdan bağımsız güvenlik iş akışlarının sürdürülmesine yardımcı olur.
    </td>
  </tr>
</table>
### Kullanılan teknolojiler

<p align="left">
  <img src="https://skillicons.dev/icons?i=py,nodejs,powershell,bash,java,docker,git&theme=light" /><br/>
  <code>IDA Pro</code> · <code>radare2</code> · <code>Ghidra</code> · <code>Binary Ninja</code>
</p>

<p align="right">(<a href="#hakkinda">başa dön</a>)</p>

<a id="baslangic"></a>
## Başlarken
### Ön koşullar

- **Java / JDK** — jadx ve apktool için
- **Node.js 22.12+** — JS araç zinciri ve MCP sunucuları için
- **Python 3.x** — Frida ve yardımcı betikler için
- **Bir kodlama yapay zekâ istemcisi** — Claude Code, Codex, Cursor, OpenCode veya uyumlu başka bir istemci

### Kurulum

```
git clone https://github.com/zhaoxuya520/reverse-skill.git
```

Ardından platformuna uygun araç dizinini yenile:

| Platform | Komut |
|----------|---------|
| Windows | `powershell -File skills/scripts/refresh-tool-index.ps1` |
| Linux / macOS | `bash skills/scripts/refresh-tool-index.sh` |
| Kali Linux | `bash kali/scripts/refresh-tool-index.sh` |

Algılanan araçları görmek için [skills/tool-index.md](skills/tool-index.md) dosyasını kontrol et.

Platforma özel belgeler:
- **Kali Linux** → [kali/README-kali.md](kali/README-kali.md)
- **Ubuntu/Debian** → [docs/platforms/linux_tr.md](docs/platforms/linux_tr.md)
- **macOS** → [docs/platforms/macos_tr.md](docs/platforms/macos_tr.md)
- **Hepsi bir arada Docker** → [docker/README_tr.md](docker/README_tr.md) (`docker compose -f docker/docker-compose.yml run --rm reverse-skill`)

<p align="right">(<a href="#baslangic">başa dön</a>)</p>

<a id="kullanim"></a>
## Kullanım
### Desteklenen senaryolar

| Senaryo | Giriş noktası |
|----------|-------|
| APK / Android analizi | `skills/apk-reverse/` |
| iOS / mobil | `skills/mobile-reverse/` |
| İkili dosya tersine mühendisliği (exe/dll/so/elf) | `skills/ida-reverse/` / `skills/radare2/` |
| Binary Ninja / HLIL / MLIL / MCP | `skills/binary-ninja-reverse/` |
| .NET / C# | `skills/dotnet-reverse/` |
| Ön yüz JS / şifrelenmiş parametreler | `skills/js-reverse/` |
| DSL VM / özel JS opcode VM | `skills/reverse-engineering/dsl-vm-reverse/` |
| HTTP yakalama / istek yeniden oynatma | anything-analyzer, Reqable MCP + `js-reverse/` |
| Zararlı yazılım / YARA | `skills/malware-analysis/` |
| Sızma testi / tarama | `skills/pentest-tools/` |
| Saldırı zinciri / kırmızı takım orkestrasyonu | `skills/attack-chain/` |
| Vaka kanıtlarının incelenmesi / rapor devri | `skills/case-review/` |
| CTF yarışması | `CTF-Sandbox-Orchestrator/` (42 alt beceri) |
| Donanım yazılımı / IoT | `skills/firmware-pentest/` |
| Yama farkı / N-day | `skills/patch-diff-exploit/` |
| Pwn / exploit geliştirme | `skills/pwn-chain/` |
| EDR atlatma | `skills/edr-bypass-re/` |
| API / GraphQL | `skills/api-security/` |
| Tedarik zinciri / SBOM | `skills/supply-chain-security/` |
| LLM / yapay zekâ güvenliği | `skills/llm-security/` |
| OLLVM gizleme çözümleme | `skills/reverse-engineering/references/ollvm-deobfuscation.md` |
| Diyagramlar / raporlar | `skills/diagram-generator/` / `skills/docs-generator/` |

### Önemli dosyalar

| Dosya | Açıklama |
|------|---------|
| [README_AI.md](README_AI.md) | Yapay zekâ ajanı başlangıcı ve yapılandırması |
| [RULES.md](RULES.md) | Genel yönlendirme kuralları (İŞLEM öncesi kapsam denetimi) |
| [skills/MASTER-ROUTING.md](skills/MASTER-ROUTING.md) | PRIMARY hızlı yönlendirme basamakları |
| [skills/routing.md](skills/routing.md) | Görev → beceri yönlendirme matrisi |
| [skills/SKILL.md](skills/SKILL.md) | Ana giriş noktası |
| [skills/INDEX.md](skills/INDEX.md) | Otomatik oluşturulan, istemciden bağımsız beceri gezinme dizini |
| [skills/config/routing.json](skills/config/routing.json) | **Yönlendirme için tek doğruluk kaynağı** (44 rota; R0–R45, R42/R43 kullanılmıyor) |
| [skills/tool-index.md](skills/tool-index.md) | Yerel araç durumu (otomatik oluşturulur) |
| [skills/scripts/master-route.ps1](skills/scripts/master-route.ps1) | Windows PRIMARY ön değerlendirmesi (`routing.json` dosyasını okur) |
| [skills/scripts/master-route.sh](skills/scripts/master-route.sh) | Linux/macOS/Kali PRIMARY ön değerlendirmesi (aynı `routing.json` dosyasını kullanır) |
| [skills/scripts/case-init.ps1](skills/scripts/case-init.ps1) | Vaka dizini: kapsam / zaman çizelgesi / iş öğeleri (Windows) |
| [skills/scripts/case-init.sh](skills/scripts/case-init.sh) | Vaka dizini: kapsam / zaman çizelgesi / iş öğeleri (Linux/macOS/Kali) |
| [skills/case-review/](skills/case-review/) | Salt okunur kanıt grafiği incelemesi ve dosya bütünlüğü kontrolleri |
| [skills/scripts/test-routing.ps1](skills/scripts/test-routing.ps1) | Yönlendirme regresyon çalıştırıcısı (221 kıyaslama durumu) |
| [skills/scripts/verify-routing-coherence.ps1](skills/scripts/verify-routing-coherence.ps1) | Yapı ve tedarik zinciri sabitleme kontrolleri |
| [skills/scripts/extract-summaries.ps1](skills/scripts/extract-summaries.ps1) | Beceri ön verilerinden INDEX.md dosyasını yeniden oluşturur |
| [AGENTS.md](AGENTS.md) | Platformdan bağımsız depo talimatları |
| [skills/ops/](skills/ops/) | Kapsam, kanıt zinciri, roller ve zaman çizelgesi (beceri yönlendirici biçimi) |

### Testler (her yönlendirme/yapılandırma değişikliğinden sonra çalıştırın)

```powershell
# 1. Yönlendirme regresyonu — 221 (ipucu → beklenen PRIMARY) durumu; uyuşmazlıkta CI başarısız olur
powershell -NoProfile -ExecutionPolicy Bypass -File skills/scripts/test-routing.ps1
# 2. Yapı tutarlılığı + tedarik zinciri sabitleme denetimi (sabitlenmemiş otomatik kurulum başarısız olur)
powershell -NoProfile -ExecutionPolicy Bypass -File skills/scripts/verify-routing-coherence.ps1
# 3. Hızlı kontrol: doğrulama + betik ayrıştırma + hızlı rota matrisi
powershell -NoProfile -ExecutionPolicy Bypass -File skills/scripts/smoke.ps1
# 4. INDEX.md sapma kontrolü (değişmişse extract-summaries.ps1 ile yeniden oluşturun)
powershell -NoProfile -ExecutionPolicy Bypass -File skills/scripts/extract-summaries.ps1 -Check
```

GitHub Actions CI, her push/PR için yukarıdaki kontrollerin tümünü **Windows + Ubuntu** üzerinde çalıştırır.

### İstemciden bağımsız entegrasyon

Yönlendirme çekirdeği, regresyon paketi, manifestolar ve vaka iş akışı belirli bir yapay zekâ istemcisine bağlı değildir. Claude Code, Codex, Cursor, OpenCode ve diğer istemciler depoyu kendi bağdaştırıcıları veya proje talimatı mekanizmaları üzerinden yüklemelidir. İstemciye özel yapılandırma isteğe bağlı kalmalı ve temel yönlendirme sözleşmesinin dışında tutulmalıdır.

Codex için depo ayrıca [`plugins/reverse-skill/`](plugins/reverse-skill/) konumunda isteğe bağlı bir bağdaştırıcı eklentisi sunar. Bu eklenti, deponun mevcut yönlendirme çekirdeğini devreder ve harici MCP sunucularını otomatik olarak kaydetmez.

### Depo düzeni

```
.
├── README.md / README_zh.md / README_tr.md / README_AI.md
├── RULES.md / RULES_zh.md
├── skills/
│   ├── MASTER-ROUTING.md / SKILL.md / routing.md
│   ├── ops/                   # operasyon sözleşmeleri
│   ├── scripts/               # master-route, case-init, bootstrap, verify
│   ├── field-journal/
│   ├── apk-reverse/ mobile-reverse/ js-reverse/ dotnet-reverse/
│   ├── ida-reverse/ radare2/ reverse-engineering/ malware-analysis/
│   ├── pentest-tools/ attack-chain/ pwn-chain/ firmware-pentest/
│   ├── api-security/ supply-chain-security/ llm-security/
│   └── ...
├── CTF-Sandbox-Orchestrator/
├── docs/
├── kali/                      # bkz. kali/README-kali.md
└── work/                      # yerel vakalar (gitignore kapsamındadır)
```

<p align="right">(<a href="#kullanim">başa dön</a>)</p>

<a id="katki"></a>
## Katkıda bulunma

Katkılar memnuniyetle karşılanır! Depoyu fork edin, bir özellik dalı oluşturun ve Pull Request açın.

1. Projeyi fork edin.
2. `git checkout -b feature/AmazingFeature`
3. `git commit -m 'Add some AmazingFeature'`
4. `git push origin feature/AmazingFeature`
5. Bir Pull Request açın.

### Katkıda bulunanlar

<a href="https://github.com/zhaoxuya520/reverse-skill/graphs/contributors">
  <img src="https://contrib.rocks/image?repo=zhaoxuya520/reverse-skill" alt="contributors" />
</a>

<p align="right">(<a href="#katki">başa dön</a>)</p>

<a id="license"></a>
## Lisans

Bu proje (`reverse-skill`) esas olarak **MIT Lisansı** kapsamında lisanslanmıştır ([LICENSE](LICENSE) dosyasına bakın).

**Alt modüller ve üçüncü taraf bağımlılıkları:**
- **CTF-Sandbox-Orchestrator/**: **GNU GPLv3**
- **Pentest Swarm AI**: Özgün proje **AGPL-3.0** lisanslıdır. Bu depo, kaynak kodunu içermez; projeyi yalnızca CLI veya MCP üzerinden çağırır.
- Diğer araçlar (jadx, Frida, nmap, burpsuite-mcp vb.) kendi resmî lisanslarına tabidir.

<p align="right">(<a href="#license">başa dön</a>)</p>
<a id="acknowledgments"></a>
## Teşekkürler

Açık kaynak araçların tüm geliştiricilerine teşekkürler. Bu proje tersine mühendislik, sızma testi, CTF ve güvenlik analizi alanlarındaki araçları bir araya getirir; her araç topluluk emeğinin ürünüdür.

OLLVM gizleme çözümleme ekosistemine katkıda bulunanlara ve test örnekleri, issue'lar ve PR'lar gönderen herkese ayrıca teşekkür ederiz.

<p align="right">(<a href="#acknowledgments">başa dön</a>)</p>
## İletişim

- **E-posta:** [ww7517437@gmail.com](mailto:ww7517437@gmail.com)
- **Sorun bildirimleri:** [GitHub Issues](https://github.com/zhaoxuya520/reverse-skill/issues)

## Sorumluluk reddi

Bu proje yalnızca yasal güvenlik araştırmaları, eğitim, CTF yarışmaları ve size ait olan ya da değerlendirilmesi için açıkça yetkilendirildiğiniz sistemlerin test edilmesi amacıyla tasarlanmıştır.

**Önceden izin alınmadan sistemlere karşı yetkisiz erişim, tarama, istismar, hizmeti aksatma, veri toplama veya başka herhangi bir kullanım kesinlikle yasaktır.** Kullanıcılar geçerli yasalara, düzenlemelere ve izin verilen test kapsamına uymaktan tek başına sorumludur. Geliştiriciler, projenin kötüye kullanılmasından veya bundan kaynaklanabilecek hasar ya da yasal sonuçlardan sorumluluk kabul etmez.

## Kurulum ve indirme güvenliği

[Türkçe Güvenlik Politikası](SECURITY_tr.md), [Kurulum ve İndirme Güvenliği Rehberi](docs/UV-AND-DOWNLOAD-SECURITY_tr.md) ve [2026-09-03 tarihli depo güvenlik incelemesi (İngilizce)](docs/SECURITY-REVIEW-2026-09-03.md) belgelerine bakın.

## Topluluk hızlı başlangıç rehberi ve sorun ayıklama

Kurulum, istemci entegrasyonu ve topluluk sorunlarının nasıl sınıflandırıldığı için [Hızlı Başlangıç (Çince)](docs/QUICKSTART_zh.md) ve [Topluluk Sorunlarının İlk Değerlendirmesi (İngilizce)](docs/COMMUNITY-ISSUE-TRIAGE.md) belgelerine bakın. Kurulum/arşiv güvenliği ayrıntıları için [Kurulum ve İndirme Güvenliği Rehberi](docs/UV-AND-DOWNLOAD-SECURITY_tr.md) belgesi geçerlidir.
