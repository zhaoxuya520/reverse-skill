# macOS Kurulumu

Bu rehber, Cybersecurity Skills Router'ı Claude Code, Codex CLI, Cursor, Cline, Windsurf, Kiro veya başka bir ajan istemcisiyle kullanmak isteyen macOS kullanıcıları içindir.

## Konumlandırma

Temel beceri katmanı platformdan bağımsızdır. macOS'ta başlıca farklılıklar şunlardır:

- Paket yöneticisi olarak Homebrew tercih edilir.
- Python araçlarında genel `pip` yerine `pipx` veya sanal ortam (venv) kullanılır.
- BurpSuite, IDA Pro ve Ghidra gibi grafik arayüzlü uygulamalar `/Applications` altında bulunabilir.
- Android araçları Homebrew üzerinden `android-platform-tools` paketiyle kurulabilir.
- Bazı Linux öncelikli güvenlik araçları GitHub sürümü, Go veya elle kurulum gerektirebilir.

## Hızlı kurulum için temel paketler

```bash
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

brew install \
  git curl wget jq unzip gnu-tar \
  python node openjdk \
  jadx apktool android-platform-tools \
  radare2 graphviz plantuml \
  nmap sqlmap ffuf hashcat binwalk

python3 -m pip install --user pipx
python3 -m pipx ensurepath
```

> Homebrew paket adları zaman içinde değişebilir. Bir formül bulunamazsa aşağıdaki araç matrisindeki alternatif yolu kullanın.

## Araç kurulum matrisi

| Yetenek | macOS için tercih edilen kurulum | Alternatif | Notlar |
|---|---|---|---|
| Java / JDK | `brew install openjdk` | Temurin / üretici JDK'sı | jadx, apktool, BurpSuite ve Ghidra için gerekir. |
| Node.js | `brew install node` | `nvm` | MCP köprüleri ve JS araçları için gerekir. |
| Python araçları | `pipx install <tool>` | venv | Genel Python ortamını gereksiz paketlerle doldurmayın. |
| jadx | `brew install jadx` | GitHub sürüm ZIP'i | `jadx` ve `jadx-gui` komutlarını sağlar. |
| apktool | `brew install apktool` | Resmî JAR + sarmalayıcı | Java gerekir. |
| adb | `brew install android-platform-tools` | Android Studio SDK | `adb` komutunu sağlar. |
| Frida | `pipx install frida-tools` | venv + `pip install frida-tools` | `frida`, `frida-ps` ve `frida-trace` komutlarını sağlar. |
| radare2 | `brew install radare2` | GitHub sürümü / kaynak kod | Komut satırı tersine mühendislik aracı. |
| Ghidra | `brew install ghidra` veya `brew install --cask ghidra` | GitHub sürüm ZIP'i | Homebrew formülü / cask kullanılabilirliği değişebilir. |
| IDA Pro | Elle kurulum | — | Genellikle `/Applications/IDA Professional*.app` altında bulunur. |
| BurpSuite | `brew install --cask burp-suite` | Elle JAR / yükleyici | `burp-mcp-full` uzantısını elle yükleyin. |
| jshookmcp | `npx -y @jshookmcp/jshook@0.3.4` | MCP yapılandırma komutu | Node/npm/npx ve açık MCP kaydı gerektirir. |
| anything-analyzer | Depoyu klonlama + `pnpm install` | Özel yerel hizmet | MCP uç noktasını kaydedin. |
| nuclei | `brew install nuclei` | GitHub sürümü / Go kurulumu | İsteğe bağlı güvenlik tarayıcısı. |
| SecLists | Git ile klonlama | — | Genellikle `~/tools/SecLists` konumuna klonlanır. |

## Önerilen dizin düzeni

```text
~/tools/
├── SecLists/
├── anything-analyzer/
└── custom-releases/

/Applications/
├── Burp Suite*.app
├── IDA Professional*.app
└── Ghidra*.app

/opt/homebrew/bin/        # Apple Silicon Homebrew
/usr/local/bin/           # Intel Homebrew
~/.local/bin/             # pipx / kullanıcı betikleri
```

## Yaygın araçların kurulumu

### pipx üzerinden Frida

```bash
pipx install frida-tools
frida --version
frida-ps --version
```

### SecLists

```bash
mkdir -p ~/tools
git clone https://github.com/danielmiessler/SecLists ~/tools/SecLists
```

### anything-analyzer

```bash
mkdir -p ~/tools
git clone https://github.com/Mouseww/anything-analyzer ~/tools/anything-analyzer
cd ~/tools/anything-analyzer
corepack enable
pnpm install
pnpm dev
```

Hizmet özel bir port veya belirteç kullanıyorsa ajan istemcinizin MCP yapılandırmasını buna göre güncelleyin.

## MCP kurulum notları

Temel başlatıcı varsayılan olarak istemciden bağımsızdır. Bir MCP ana bilgisayarı açıkça seçilmediği sürece `~/.claude/mcp.json` veya `~/.codex/config.toml` dosyalarına **yazmaz**. MCP yetenekleri için aşağıdakilerden birini kullanın:

```bash
--mcp-host=claude
--mcp-host=codex
--mcp-host=both
```

Açık bir ana bilgisayar seçilmezse başlatıcı çalışma ortamını hazırlayabilir ancak MCP yeteneğini `registration-required` olarak bildirir. Gerektiğinde `CLAUDE_MCP_CONFIG` veya `CODEX_CONFIG_PATH` değişkenleriyle bağdaştırıcı yollarını geçersiz kılabilirsiniz.

### BurpSuite MCP

Uzantıyı derleyin:

```bash
cd burp-mcp-full
chmod +x build.sh
./build.sh
```

Oluşturulan JAR dosyasını BurpSuite'e yükleyin:

```text
Burp Suite → Extensions → Add → Java → build/libs/burp-mcp-full.jar
```

MCP stdio köprüsü:

```json
{
  "mcpServers": {
    "burpsuite": {
      "command": "node",
      "args": ["/absolute/path/to/reverse-skill/burp-mcp-full/mcp-bridge.js"]
    }
  }
}
```

### IDA Pro

IDA Pro ticari bir yazılımdır ve elle kurulmalıdır. Yaygın konumlar:

```text
/Applications/IDA Professional.app
/Applications/IDA Free.app
/Applications/IDA Pro *.app
```

IDA MCP kullanıyorsanız gerçek uygulama yolunu istemci kurallarınızda veya yerel ortamınızda belgeleyin. Başka bir kullanıcının yolunu sabit olarak yazmayın.

### jshookmcp

```json
{
  "mcpServers": {
    "jshook": {
      "command": "npx",
      "args": ["-y", "@jshookmcp/jshook@0.3.4"],
      "env": {
        "JSHOOK_BASE_PROFILE": "search"
      }
    }
  }
}
```

## Başlatma yetenekleri ve araç dizinini yenileme

Depo kök dizininden Windows PowerShell başlatıcısıyla aynı temel yetenek adlarını listeleyin:

```bash
/bin/bash skills/scripts/bootstrap-reverse.sh --list
```

Genel başlatıcı, macOS ile gelen sistem `/bin/bash` sürümüyle (Bash 3.2) uyumludur; Homebrew Bash gerekli değildir.

Bir ajan istemcisi seçmeden genel yetenekleri kurun:

```bash
/bin/bash skills/scripts/bootstrap-reverse.sh jadx apktool frida
```

MCP kaydı için hedef istemciyi açıkça seçin:

```bash
/bin/bash skills/scripts/bootstrap-reverse.sh jshookmcp --mcp-host=codex
/bin/bash skills/scripts/bootstrap-reverse.sh anything-analyzer --mcp-host=claude
/bin/bash skills/scripts/bootstrap-reverse.sh burpsuite-mcp --mcp-host=both
```

Yalnızca yerel araç dizinini yenilemek için:

```bash
/bin/bash skills/scripts/refresh-tool-index.sh
```

Bu işlem şu dosyaları yazar:

```text
skills/tool-index.md
skills/tool-index.json
```

`bootstrap-reverse.sh`, Homebrew, `pipx`, `npm` ve GitHub sürümlerini kullanarak desteklenen yetenekleri macOS üzerinde mümkün olduğunda kurar veya hazırlar. MCP istemci kaydı yalnızca `--mcp-host=...` açıkça belirtildiğinde yapılır. `refresh-tool-index.sh` yalnızca algılama yapar ve varsayılan bir ajan istemcisi seçmeden desteklenen MCP kayıtlarını keşfeder. IDA Pro ve BurpSuite gibi yalnızca elle kurulabilen araçlar için yerel uygulama kurulumu ve uygulamaya özel yapılandırma gerekir.

## Doğrulama kontrol listesi

```bash
java -version
python3 --version
node -v
npm -v
npx -v
jadx --version || true
apktool --version || true
adb version || true
frida --version || true
r2 -v || true
brew list --formula | grep -E 'jadx|apktool|radare2|graphviz|plantuml' || true
bash skills/scripts/refresh-tool-index.sh
```

## macOS ile ilgili uyarılar

- Grafik arayüzlü uygulamaların yolları sürüme ve edisyona göre değişir. Yerel olarak doğrulamadan IDA veya Burp yollarını sabit yazmayın.
- Bazı güvenlik araçları öncelikle Linux için geliştirilmiştir. Önce Homebrew formüllerini, ardından GitHub sürümlerini, son olarak kaynak koddan derlemeyi tercih edin.
- iOS analizi ek imzalama, cihaz ve jailbreak'e özgü kurulum gerektirebilir. Bu adımları genel platform sayfası yerine ayrı bir mobil tersine mühendislik becerisinde tutun.
