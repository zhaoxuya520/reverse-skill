# reverse-skill — Hızlı Başlangıç ve Topluluk Sorunları Rehberi

## Projenin amacı

`reverse-skill`, yapay zekâ istemcilerinin okuyabildiği tersine mühendislik ve güvenlik araştırması becerileri, kuralları ve araç belgelerinden oluşan bir koleksiyondur; tek başına çalışan bir uygulama değildir. Kullanmadan önce analiz edeceğiniz hedef üzerinde açık yetkiniz bulunduğundan veya yasal bir CTF, eğitim ya da test ortamında çalıştığınızdan emin olun.

## Temel kullanım

Önce projeyi indirin:

```bash
git clone https://github.com/zhaoxuya520/reverse-skill.git
cd reverse-skill
```

Ardından proje dizinini, çalışma alanı veya belge kaynağı olarak kullandığınız yapay zekâ istemcisine tanıtın. Temel dosyalar şunlardır:

- `RULES.md`: Genel kurallar ve güvenlik sınırları.
- `skills/MASTER-ROUTING.md`: Beceri yönlendirmesi ve görev dağıtımı.
- `skills/*/SKILL.md`: Farklı uzmanlık alanlarına ait beceri açıklamaları.
- `docs/platforms/`: Farklı işletim sistemleri için araç kurulum açıklamaları.

Bu proje istemciden bağımsızdır. Bu nedenle OpenCode, Codex, Cursor, Claude Code ve diğer istemcilerin gerçek yükleme yöntemleri için ilgili istemcinin resmî belgelerini esas alın; bir istemcinin eklenti veya eşitleme biçiminin diğerlerine de uygulanacağını varsaymayın.

Genel olarak en güvenilir yöntem, yalnızca `skills/` alt dizinini istemciye kopyalamak yerine deponun tamamını çalışma alanı olarak açmaktır. İstemcinin depo kökündeki `AGENTS.md` / `RULES.md` dosyalarını okuyabildiğini doğrulayın. İstemci proje kurallarını otomatik yüklemiyorsa konuşma içinde ilgili kural ve beceri dosyalarına açıkça başvurun. Ajan talimatlarının kendisi bu Türkçe rehberin kapsamı dışındadır; özgün dosyalar İngilizce olarak bırakılmıştır.

## OpenCode, Codex ve eşitleme sorunları

İstemci `Not Synchronizable` gösteriyorsa veya eşitleme başarısız oluyorsa önce çalışma alanının deponun tamamının kök dizinine işaret ettiğini, dosya izinlerinin okumaya elverişli olduğunu ve istemcinin bu dizin biçimini desteklediğini kontrol edin. En güvenilir alternatif, depoyu yerel çalışma alanında doğrudan açmak ve konuşmada gereken kural veya beceri dosyalarını açıkça belirtmektir.

Sorun tekrarlanabiliyorsa bildirimde istemci sürümünü, işletim sistemini, tam hata iletisini ve en küçük yeniden üretim adımlarını ekleyin.

## Yapay zekânın analiz isteğini reddetmesi

Bir isteme “yetkim var” ifadesini eklemek, yapay zekânın güvenlik politikalarının her işleme izin vereceği anlamına gelmez. Yalnızca yasal olarak yetkilendirildiğiniz hedeflerle çalışın; yetkisiz erişim, kimlik bilgisi hırsızlığı, kalıcılık sağlama veya yıkıcı işlemler istemeyin. İsteği kodu anlama, örnek analizi, güvenlik açığını giderme, CTF veya savunma amaçlı doğrulama gibi çerçevelerle sınırlandırabilirsiniz. Belirli bir APK, web sitesi veya hesap için doğrulanabilir yetki kapsamını ve test ortamını önceden hazırlayın.

## Python araçları ve uv

Bağımsız komut satırı araçları için:

```bash
uv tool install PACKAGE_NAME
```

Proje bağımlılıkları için yalıtılmış bir ortam kullanın:

```bash
uv venv
uv pip install -r requirements.txt
```

Her `pip` ifadesini gelişigüzel `uv pip` ile değiştirmeyin. `python -m pip`, `pipx` başlatma işlemleri ve mevcut sanal ortamlar farklı amaçlara sahiptir. `uv` kurulu değilse işletim sisteminin paket yöneticisini veya açıkça oluşturulmuş bir sanal ortamı kullanın; güvenlik araçlarını sistem genelindeki Python ortamına kurmayın.

Daha kapsamlı kurulum ve arşiv güvenliği bilgileri için [Kurulum ve İndirme Güvenliği Rehberi](UV-AND-DOWNLOAD-SECURITY_tr.md) dosyasına bakın.

## ZIP dosyalarında antivirüs uyarıları ve indirme güvenliği

Tersine mühendislik araçları; ikili dosyalar, hata ayıklayıcılar, paketlenmiş dosyalar veya test verileri içerebildikleri için antivirüsün sezgisel algılama sistemlerini tetikleyebilir. Antivirüs uyarısı, dosyanın güvenli olduğunu da zararlı olduğunu da kanıtlamaz. Antivirüsü devre dışı bırakmayın ve uyarıları düşünmeden atlamayın.

Bir arşivi açmadan önce beklenen HTTPS deposundan veya sürüm sayfasından indirin; varsa sağlama toplamını ya da sürüm özetini doğrulayın; arşivin içeriğini inceleyin ve güncel güvenlik yazılımıyla tarayın. Bir dosya başarıyla indirildi diye içindeki bilinmeyen ikili dosyaları, betikleri veya yükleyicileri çalıştırmayın.

## Hesaplar, katkılar ve yeterince açıklanmamış bildirimler

Yapay zekâ istemcisinin, GitHub'ın, araç sağlayıcılarının ve hedef ortamın hizmet koşullarına uyun. Depo, üçüncü taraf platformların hesapları kısıtlamayacağını garanti edemez ve platformların hesap politikalarını belirleyemez.

radare2 veya başka becerilere katkı sunmak istiyorsanız önce `skills/CONTRIBUTING.md` dosyasını okuyun ve küçük, doğrulanabilir bir Pull Request gönderin.

Yalnızca tam hata iletisi, ortam bilgileri ve yeniden üretim adımları içeren bildirimler etkili biçimde çözümlenebilir. Yalnızca “virüs”, “gaha” veya “test” gibi ifadeler içeren bildirimlerde dosya adını, indirme URL'sini, tarama ürününü ve sürümünü, ayrıca sorunun nasıl yeniden üretildiğini belirtin.

## Harici modeller ve API'ler

Bu depo Grok/xAI API'sini içermez, proxy olarak sunmaz veya yeniden satmaz; Grok API anahtarlarını toplamaz ya da dağıtmaz. Model ve API uç noktaları, kullanıcı tarafından seçilen yapay zekâ istemcisinde veya sağlayıcıda yapılandırılır. Üçüncü taraf bir aktarma hizmeti kullanıyorsanız sağlayıcıyı, veri işleme koşullarını ve anahtar güvenliği risklerini kendiniz doğrulayın.
