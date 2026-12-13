# Kurulum ve İndirme Güvenliği Rehberi

## Python ortamları için uv kullanmayı tercih edin

Komut satırı araçlarını yalıtılmış biçimde kurmak için `uv tool install <package>` kullanın. Proje bağımlılıkları için önce bir sanal ortam oluşturun:

```bash
uv venv
uv pip install -r requirements.txt
```

Her `pip` komutunu mekanik olarak değiştirmeyin. `uv pip`, mevcut bir sanal ortam içinde kullanılmak üzere tasarlanmıştır; bağımsız komut satırı araçları için genellikle `uv tool install` daha uygundur. Tekrarlanabilir ortamlar için sabitlenmiş bağımlılık sürümlerini veya bir kilit dosyasını tercih edin.

## İndirilen arşivleri güvenli biçimde işleme

Tersine mühendislik ve güvenlik araçları; ikili dosyalar, hata ayıklayıcılar, paketlenmiş dosyalar veya güvenlik testi verileri içerebildikleri için antivirüs sezgisel algılama sistemlerini tetikleyebilir. Bir uyarı, arşivin güvenli olduğunu da zararlı olduğunu da tek başına kanıtlamaz.

Antivirüs korumasını devre dışı bırakmayın veya uyarıları düşünmeden atlatmayın. Bir arşivi açmadan önce beklenen HTTPS deposundan ya da sürüm sayfasından geldiğini doğrulayın; yayımlanmışsa sağlama toplamını veya sürüm özetini karşılaştırın; içeriğini inceleyin ve güncel bir güvenlik ürünüyle tarayın. Bir arşiv başarıyla indirildi diye içindeki bilinmeyen ikili dosyaları, betikleri veya yükleyicileri çalıştırmayın.
