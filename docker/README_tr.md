# reverse-skill — Hepsi Bir Arada Docker Ortamı

Bu ortam, Issue **#129** kapsamındaki ihtiyacı karşılar: ajanların ve insanların ana bilgisayara her komut satırı aracını tek tek kurmadan reverse-skill'i kullanabilmesi için hazır bir kapsayıcı sağlar.

Bu imaj ikinci bir yönlendirme çekirdeği değil, **yürütme kabuğu + paket bağlama** ortamıdır. Yönlendirme, `case-init` ve yetkilendirme sözleşmeleri `skills/` ve `kali/` dizinlerinde kalır.

## Güvenlik / yetkilendirme (önce okuyun)

- Yalnızca **yasal** tersine mühendislik, CTF ve size ait olan ya da test etmek için **açıkça yetkilendirildiğiniz** sistemlerde kullanın.
- Kapsayıcı, `auth.status=granted` yetkisini kendiliğinden vermez. Vakaları her zamanki gibi kapsayıcı içinde `case-init` ile başlatın.
- Ana makinenin Docker soketini bu imaja bağlamayın.
- Ticari araçlar (IDA Pro, JEB, Burp Pro) imaja önceden eklenmez; gerekirse bunları ana makineye kurun ve `tool-index` dosyasını lisanslı kurulum yollarına yönlendirin.

## Hızlı başlangıç

Depo kök dizininden:

```bash
# Derle

docker compose -f docker/docker-compose.yml build

# Depo /opt/reverse-skill konumuna bağlanmış etkileşimli kabuk

docker compose -f docker/docker-compose.yml run --rm reverse-skill
# Kapsayıcının içinde
bash skills/scripts/refresh-tool-index.sh   # genel Linux yolu
# veya Kali yetenek kümesini hedeflerken:
# bash kali/scripts/refresh-tool-index.sh
bash skills/scripts/master-route.sh --hint "apk reverse with jadx"
```

Yalnızca Docker kullanımı (Compose olmadan):

```bash
docker build -t reverse-skill:local -f docker/Dockerfile .
docker run --rm -it \
  -v "$PWD":/opt/reverse-skill \
  -v reverse-skill-work:/home/analyst/work \
  -w /opt/reverse-skill \
  reverse-skill:local
```

## İlk kurulumda neler gelir?

| Katman | İçerik |
|---|---|
| Temel işletim sistemi | `kalilinux/kali-rolling` |
| Çalışma ortamları | Python 3 + pipx, Node.js/npm, OpenJDK 17, git, jq |
| Apt analiz komut satırı araçları | binwalk, apktool, adb, radare2, seclists, nmap, sqlmap, hashcat, hydra, gobuster, ffuf |
| pipx araçları | `frida-tools==14.10.4` (manifestoda sabitlenmiş sürüm) |
| Paket kaynağı | Bu depo, `/opt/reverse-skill` konumuna bağlanır (güncel kod; eski bir imaj kopyası değildir). |
| Vakalar | `work/<case>/` çıktıları için `work/` adlandırılmış birimi |
| Başlatma | İsteğe bağlı `BOOTSTRAP=true` derleme argümanı, imaj derlenirken Kali araç dizinini yeniler. |

**İmajın içine önceden eklenmeyenler** (lisans gerektiren veya yalnızca GitHub sürümüyle dağıtılan araçlar) — depo içindeki başlatıcıyı veya elle kurulumu kullanın:

| Yetenek | Yol |
|---|---|
| jadx | `kali/scripts/bootstrap-reverse.sh jadx` (GitHub sürüm sabitlemesi) |
| IDA Pro / idalib-mcp | Elle lisanslı kurulum; `skills/ida-reverse/LOCAL-SETUP.md` dosyasına bakın. |
| JEB Pro / Binary Ninja | Elle lisanslı kurulum |
| nuclei / agent-browser / MCP sunucuları | Başlatma manifestosu veya istemci kaydı |

```bash
bash kali/scripts/bootstrap-reverse.sh --list
bash kali/scripts/bootstrap-reverse.sh <capability>
```

## Dizin düzeni

```text
/opt/reverse-skill/     # bağlanmış depo
/home/analyst/work/     # vaka çalışma dizinleri (Compose birimi: reverse-skill-work)
```

## Yapay zekâ istemcileri

İmaj **istemciden bağımsızdır**. Claude Code / Codex / Cursor / OpenCode'u kapsayıcının içinde veya dışında bağlanmış depoya yönlendirin. İstemci genelindeki kural enjeksiyonunu imaja gömmeyin; ana makinedeki istemcide `README_AI.md` dosyasının onay kurallarını izleyin. Bu Türkçe dosya, ajan talimatlarının yerine geçmez.

## Derleme seçenekleri

| Derleme argümanı | Varsayılan | Etkisi |
|---|---|---|
| `BOOTSTRAP` | `false` | `true` değeri, derleme sırasında `kali/scripts/refresh-tool-index.sh` komutunu çalıştırır (uzun sürer; ağ bağlantısı gerekir). |

```bash
docker build -f docker/Dockerfile --build-arg BOOTSTRAP=true -t reverse-skill:local .
```

## Doğrulama

```bash
# Depo kökünden sözdizimi / bağlantı denetimleri (bunlar için Docker gerekmez)
bash skills/scripts/test-bash-workflow.sh
bash skills/scripts/test-routing.sh
python3 skills/scripts/verify-doc-links.py
# Kapsayıcı hızlı testi
docker compose -f docker/docker-compose.yml config
docker compose -f docker/docker-compose.yml run --rm reverse-skill \
  bash -lc 'test -d /opt/reverse-skill/skills && test -d /opt/reverse-skill/kali && echo DOCKER_LAYOUT_OK'
```

## Hedeflenmeyen kullanım alanları

- Birkaç gigabaytlık, her ikili dosyayı kaynaktan derleyen bir sistem imajı değildir.
- `skills/scripts/bootstrap-manifest.json` içindeki tedarik zinciri sürüm sabitlemelerini atlatmak için tasarlanmamıştır.
- Barındırılan bir C2 / saldırı platformu değildir. Kapsamı reverse-skill yönlendirici sözleşmesiyle sınırlıdır.

İlgili belgeler: [kali/README-kali.md](../kali/README-kali.md) · [Linux platform rehberi](../docs/platforms/linux_tr.md) · [AGENTS.md](../AGENTS.md)
