# Genel Linux Kurulumu

Bu rehber Ubuntu, Debian, Linux Mint, Pop!_OS ve Debian ailesindeki diğer sıradan Linux dağıtımlarını kapsar. Kali Linux için ayrı bir yol vardır: [`../../kali/README-kali.md`](../../kali/README-kali.md).

## Konumlandırma

Temel bilgi katmanı platformdan bağımsızdır. Linux'ta değişen kısım yürütme katmanıdır:

- Paket yöneticisi: genellikle `apt`, bazen dağıtıma özel paket yöneticileri.
- Python yalıtımı: modern sistemler PEP 668'i uygulayabildiğinden `pipx` veya bir sanal ortam (venv) tercih edilmelidir.
- Grafik arayüzlü uygulamalar: BurpSuite, IDA Pro ve Ghidra'nın yolları kurulum yöntemine göre değişir.
- Güvenlik araçları: Dağıtım paketleri eski olabilir veya hiç bulunmayabilir; bu nedenle çoğu zaman GitHub sürümleri tercih edilir.

## Hızlı kurulum için temel paketler

```bash
sudo apt update
sudo apt install -y \
  git curl wget ca-certificates unzip tar jq \
  python3 python3-venv python3-pip pipx \
  openjdk-17-jdk nodejs npm \
  graphviz plantuml nmap sqlmap ffuf hashcat binwalk

python3 -m pipx ensurepath
```

> Ubuntu depolarındaki sürümler eski olabilir. Node.js, radare2, jadx, nuclei ve Ghidra için dağıtım paketi bulunmuyorsa veya eskiyse aşağıdaki alternatifleri tercih edin.

## Araç kurulum matrisi

| Yetenek | Linux için tercih edilen kurulum | Alternatif | Notlar |
|---|---|---|---|
| Java / JDK | `sudo apt install openjdk-17-jdk` | SDKMAN / üretici JDK'sı | jadx, apktool, BurpSuite ve Ghidra tarafından gereklidir. |
| Node.js | NodeSource veya `nvm` | Dağıtımın `nodejs npm` paketleri | Dağıtımın Node sürümü eski olabilir; MCP sunucuları genellikle daha yeni bir sürüm ister. |
| Python araçları | `pipx install <tool>` | Proje sanal ortamı | PEP 668 kullanan sistemlerde genel `pip install` kullanımından kaçının. |
| jadx | GitHub sürüm ZIP'i | `~/tools/jadx` altında özel kurulum | Ubuntu `apt` deposunda `jadx` bulunmayabilir. |
| apktool | `sudo apt install apktool` | Resmî `apktool.jar` + sarmalayıcı | Dağıtım paketi eski olabilir. |
| adb | `sudo apt install adb` | Resmî Android platform-tools | En yeni cihazlar için resmî platform-tools kullanın. |
| Frida | `pipx install frida-tools` | venv + `pip install frida-tools` | `frida`, `frida-ps` ve `frida-trace` komutlarını sağlar. |
| radare2 | GitHub sürümü / kaynaktan derleme | Varsa dağıtım paketi | Ubuntu 22.04 için paket adayı bulunmayabilir. |
| Ghidra | GitHub sürüm ZIP'i | Flatpak / dağıtım paketi | Java gerektirir. |
| IDA Pro | Linux yükleyicisiyle elle kurulum | — | Ticari araçtır; `IDADIR` değişkenini ayarlayın veya yerel yolu belgeleyin. |
| BurpSuite | Elle yükleyici / JAR | Varsa dağıtım paketi | `burp-mcp-full` uzantısını elle yükleyin. |
| jshookmcp | `npx -y @jshookmcp/jshook@0.3.4` | MCP yapılandırma komutu | Node/npm/npx ve açık MCP kaydı gerektirir. |
| anything-analyzer | Depoyu klonlama + `pnpm install` | Özel yerel hizmet | MCP uç noktasını ajan istemcisinde kaydedin. |
| nuclei | GitHub sürümü / `go install` | Varsa dağıtım paketi | Ubuntu `apt` deposunda çoğunlukla bulunmaz. |
| SecLists | `git clone https://github.com/danielmiessler/SecLists ~/tools/SecLists` | Varsa dağıtım paketi | Yolu araç dizininde tutun. |

## Önerilen dizin düzeni

```text
~/tools/
├── jadx/
├── ghidra/
├── SecLists/
├── android-platform-tools/
└── anything-analyzer/

~/.local/bin/              # pipx / kullanıcı betikleri
/opt/idapro/               # isteğe bağlı IDA Pro kurulumu
/usr/bin/                  # dağıtım paketleri
```

## Yaygın araçların kurulumu

### GitHub sürümünden jadx

```bash
mkdir -p ~/tools/jadx
curl -L https://github.com/skylot/jadx/releases/latest/download/jadx-1.5.5.zip -o /tmp/jadx.zip
unzip -q /tmp/jadx.zip -d ~/tools/jadx
export PATH="$HOME/tools/jadx/bin:$PATH"
jadx --version
```

Sürüm dosyasının adı değişirse <https://github.com/skylot/jadx/releases> adresinden en son Linux/ZIP paketini indirin.

### pipx üzerinden Frida

```bash
pipx install frida-tools
frida --version
frida-ps --version
```

### radare2

Dağıtım paketi yoksa resmî sürümü veya kaynak koddan kurulumu tercih edin:

```bash
git clone https://github.com/radareorg/radare2 ~/tools/radare2-src
cd ~/tools/radare2-src
sys/install.sh
r2 -v
```

### Ghidra

```bash
mkdir -p ~/tools/ghidra
# En son sürümü https://github.com/NationalSecurityAgency/ghidra/releases adresinden indirin.
# ghidra_*.zip dosyasını ~/tools/ghidra dizinine çıkarın.
```

### Alternatif Android platform-tools kurulumu

```bash
mkdir -p ~/tools/android-platform-tools
# Android Developers sitesinden platform-tools-latest-linux.zip dosyasını indirin.
# Dosyayı ~/tools/android-platform-tools dizinine çıkarın.
export PATH="$HOME/tools/android-platform-tools/platform-tools:$PATH"
adb version
```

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

Ardından oluşturulan JAR dosyasını BurpSuite'e yükleyin:

```text
Burp Suite → Extensions → Add → Java → build/libs/burp-mcp-full.jar
```

MCP stdio köprüsü örneği:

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

Depo kök dizininden tüm başlatma yeteneklerini listeleyin:

```bash
bash skills/scripts/bootstrap-reverse.sh --list
```

Bir ajan istemcisi seçmeden genel yetenekleri kurun:

```bash
bash skills/scripts/bootstrap-reverse.sh jadx apktool frida
```

MCP kaydı için hedef istemciyi açıkça seçin:

```bash
bash skills/scripts/bootstrap-reverse.sh jshookmcp --mcp-host=codex
bash skills/scripts/bootstrap-reverse.sh anything-analyzer --mcp-host=claude
bash skills/scripts/bootstrap-reverse.sh idapro --start-services --mcp-host=both
```

Yalnızca araç dizinini yenilemek için:

```bash
bash skills/scripts/bootstrap-reverse.sh --list
bash skills/scripts/refresh-tool-index.sh
```

Bu işlem şu dosyaları oluşturur:

```text
skills/tool-index.md
skills/tool-index.json
```

Başlatma betiği, desteklenen yetenekleri mümkün olduğunda Windows ile aynı temel yetenek adlarını kullanarak kurar veya hazırlar. MCP istemci kaydı yalnızca `--mcp-host=...` açıkça belirtildiğinde yapılır. Yenileme betiği yaygın Linux/macOS araçlarını algılar ve varsayılan bir ajan istemcisi seçmeden desteklenen MCP kayıtlarını keşfeder. IDA Pro ve BurpSuite gibi yalnızca elle kurulabilen araçlar için yerel kurulum ve uygulamaya özel yapılandırma gerekir.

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
ghidraRun 2>/dev/null || true
bash skills/scripts/refresh-tool-index.sh
```

## Ne zaman Kali belgelerini kullanmalısınız?

Aşağıdaki durumlarda [`../../kali/README-kali.md`](../../kali/README-kali.md) belgesini kullanın:

- Ana sistem gerçekten Kali Linux ise.
- Kali'ye özgü güvenlik araçlarını ve MCP entegrasyonlarını istiyorsanız.
- Metasploit, NetExec, responder, BloodHound, Certipy, HexStrike veya önceden yapılandırılmış başka saldırı güvenliği araç dağıtımlarına ihtiyacınız varsa.

Ubuntu / Debian için varsayılan olarak bu genel Linux rehberini kullanın; Kali betiklerinden yalnızca sisteminizde bulunduğunu bildiğiniz araçlar için yararlanın.
