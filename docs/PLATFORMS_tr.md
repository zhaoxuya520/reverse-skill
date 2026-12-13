# Platform Desteği

Bu proje katmanlı bir platform modeli kullanır:

1. **Temel bilgi katmanı:** `skills/`, `RULES.md`, `routing.md` ve `CTF-Sandbox-Orchestrator/`. Bu katman platformdan bağımsızdır.
2. **Yürütme katmanı:** Betikler, yerel araçlar, MCP sunucuları ve dosya yolu kuralları. Bu katman platforma özeldir.
3. **İstemci katmanı:** Claude Code, Codex CLI, Cursor, Cline, Windsurf, Kiro veya kuralları yükleyip araç çağırabilen herhangi bir ajan istemcisi.

## Destek matrisi

| Platform | Durum | Birincil giriş | Notlar |
|---|---|---|---|
| Windows | Ana platformda tam destek | `README_tr.md`, PowerShell betikleri | Özgün ana platformdur. `.ps1`, Windows yolları, `winget` / GitHub Releases ZIP paketlerini kullanır. |
| Kali Linux | Kali'ye özgü destek | `kali/README-kali.md` | `apt`, Bash betikleri ve Kali'ye özgü güvenlik araçlarını içeren özel Kali katmanı. |
| Ubuntu / Debian Linux | Desteklenen genel yol | `docs/platforms/linux_tr.md`, `skills/scripts/bootstrap-reverse.sh`, `skills/scripts/refresh-tool-index.sh` | `apt`, `pipx` / venv, `npm`, GitHub sürümleri ve isteğe bağlı olarak referans amaçlı Kali betikleri kullanılır. |
| macOS | Desteklenen genel yol | `docs/platforms/macos_tr.md`, `skills/scripts/bootstrap-reverse.sh`, `skills/scripts/refresh-tool-index.sh` | Homebrew, `pipx` / venv, `npm`, uygulama paketi yolları ve elle IDA / Burp kurulumu kullanılır. |
| Hepsi bir arada Docker | İsteğe bağlı kapsayıcı ortamı | `docker/README_tr.md`, `docker/docker-compose.yml`, `docker/Dockerfile` | Kali rolling tabanı + depo bağlama; vaka dosyaları adlandırılmış bir birimde tutulur. Yetkilendirme/kapsam kontrollerini atlatmaz. |

## Platformlar arasında ortak olanlar

Aşağıdakiler belirli bir platforma bağlı değildir:

- `RULES.md`
- `skills/SKILL.md`
- `skills/routing.md`
- Çoğu `SKILL.md` yöntem dosyası
- `CTF-Sandbox-Orchestrator/`
- MCP kavramları ve JSON yapılandırma biçimi
- `burp-mcp-full/mcp-bridge.js`
- `burp-mcp-full/` altındaki Java kaynak kodu

## Platforma göre uyarlanması gerekenler

Aşağıdakiler işletim sistemine göre uyarlanmalıdır:

- Araç kurulum komutları.
- Çalıştırılabilir dosyaların adları ve yolları.
- Betik dili (`.ps1` veya `.sh`).
- Paket yöneticileri (`winget`, `apt`, `brew`, `pipx`, `npm`).
- IDA Pro ve BurpSuite gibi masaüstü uygulamalarının konumları.
- Android SDK / platform-tools yolları.
- Her yapay zekâ istemcisi için MCP yapılandırma dosyalarının konumları.

## Platformlara göre araç kapsamı

> **Yetenek adları konusunda doğruluk:** `skills/scripts/bootstrap-manifest.json`, genel (Kali dışı) yetenekler için tek doğruluk kaynağıdır (26 yetenek). `sqlmap`, `nuclei`, `ffuf`, `hashcat`, `msfconsole` ve `gobuster` gibi adlar yalnızca `kali/scripts/bootstrap-manifest.json` içinde bulunur; Ubuntu/macOS üzerinde `skills/scripts/bootstrap-reverse.sh --list` komutunun bunları sunmasını beklemeyin.

| Yetenek | Windows | Kali Linux | Ubuntu / Debian | macOS | Notlar |
|---|---|---|---|---|---|
| Java / JDK | Yükleyici / winget | `apt` | `apt` | `brew` | jadx, apktool ve Burp için gerekir. |
| Node.js / npm / npx | Yükleyici / winget | `apt` / `nvm` | `apt` / NodeSource / `nvm` | `brew` / `nvm` | MCP köprüleri ve JS araçları için gerekir. |
| Python | Yükleyici | Sistem Python'u + venv | Sistem Python'u + venv | Homebrew Python + venv | PEP 668 etkin olduğunda genel `pip` kullanımından kaçının. |
| jadx | GitHub sürümü | `apt` veya GitHub sürümü | GitHub sürümü tercih edilir | `brew install jadx` | Ubuntu `apt` deposunda bulunmayabilir. |
| apktool | Sürüm paketi | `apt` | `apt` veya sürüm JAR'ı | `brew install apktool` | `apt` sürümü eski olabilir. |
| adb | Android SDK | `apt` / platform-tools | `apt install adb` veya platform-tools | `brew install android-platform-tools` | Dağıtım paketleri eskiyse resmî platform-tools kullanın. |
| Frida | `pipx` / venv | `pipx` / venv | `pipx` / venv | `pipx` / venv | Paket adı genellikle `frida-tools` olur. |
| radare2 | Sürüm / yükleyici | `apt` / GitHub sürümü | GitHub sürümü tercih edilir | `brew install radare2` | Ubuntu 22.04 `apt` deposunda bulunmayabilir. |
| Ghidra | Elle / sürüm | `apt` veya sürüm | GitHub sürümü / Flatpak | `brew install --cask ghidra` veya Homebrew formülü | Java gerekir. |
| IDA Pro | Elle kurulum | Elle Linux uygulaması | Elle Linux uygulaması | Elle uygulama paketi | Ticari araçtır; betikler yalnızca yerel kurulumları sarmalar. |
| BurpSuite | Elle kurulum | Elle uygulama / paket | Elle uygulama | `brew install --cask burp-suite` | MCP uzantısının yine de Burp içine yüklenmesi gerekir. |
| Graphviz | Yükleyici | `apt` | `apt` | `brew` | Diyagram oluşturmak için kullanılır. |
| PlantUML | JAR / paket | `apt` | `apt` | `brew` | İsteğe bağlı diyagram aracı. |
| Nmap | Yükleyici | `apt` | `apt` | `brew` | Güvenlik testi. |
| sqlmap | Python / paket | `apt` | `apt` / pipx | `brew` / pipx | Güvenlik testi. |
| ffuf | Sürüm | `apt` / sürüm | `apt` / sürüm | `brew` | Fuzzing. |
| hashcat | Sürüm | `apt` | `apt` | `brew` | GPU desteği işletim sistemine göre değişir. |
| nuclei | Sürüm / Go | Paket / sürüm | GitHub sürümü / Go | `brew install nuclei` | Ubuntu `apt` deposunda çoğunlukla bulunmaz. |
| SecLists | Git ile klonlama | Paket / Git ile klonlama | Git ile klonlama | Git ile klonlama | Yol kuralı işletim sistemine göre değişir. |

## Kurulum belgeleri için önerilen yönlendirme

- Windows kullanıcıları `README_tr.md` dosyasından başlamalıdır.
- Kali kullanıcıları `kali/README-kali.md` dosyasından başlamalıdır.
- Ubuntu / Debian kullanıcıları `docs/platforms/linux_tr.md` dosyasından başlamalıdır.
- macOS kullanıcıları `docs/platforms/macos_tr.md` dosyasından başlamalıdır.
- Docker kullanıcıları `docker/README_tr.md` dosyasından başlamalıdır.
- Kali kullanıcıları `kali/scripts/bootstrap-reverse.sh` ve `kali/scripts/refresh-tool-index.sh` betiklerini kullanmalıdır. Genel Linux/macOS kullanıcıları `skills/scripts/bootstrap-reverse.sh` ve `skills/scripts/refresh-tool-index.sh` betiklerini kullanmalıdır.

## Linux/macOS başlatma ve araç dizini

Genel Linux/macOS ortamlarında desteklenen başlatma yeteneklerini listelemek için:

```bash
bash skills/scripts/bootstrap-reverse.sh --list
```

Yetenekleri Windows PowerShell sürümündeki adlarla kurmak veya yapılandırmak için:

```bash
bash skills/scripts/bootstrap-reverse.sh jadx apktool frida
bash skills/scripts/bootstrap-reverse.sh jshookmcp anything-analyzer
bash skills/scripts/bootstrap-reverse.sh idapro --start-services
```

Yalnızca yerel araç dizinini yenilemek için:

```bash
bash skills/scripts/refresh-tool-index.sh
```

Bu işlem şunları yazar:

```text
skills/tool-index.md
skills/tool-index.json
```

Genel Bash başlatıcısı, Windows PowerShell sürümüyle aynı temel yetenek adlarını kullanır. Kali'nin ayrı bir Bash başlatıcısı vardır; bu başlatıcı temel adlara ek olarak Kali'ye özgü seçenekleri de kapsar. Yenileme betikleri yalnızca araçları algılar ve platforma uygun kurulum komutları önerir. Kurulum ve elle yapılandırma gerektiren araçlar için platform rehberlerini kullanın.
