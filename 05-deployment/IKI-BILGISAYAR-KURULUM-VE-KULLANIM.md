# İki Bilgisayarda AI Engineering System Kurulumu ve Kullanımı

Bu rehber, AI Engineering System'i iki farklı Windows bilgisayarına kurmak ve iki geliştiricinin aynı yazılım projesinde sırayla çalışması için hazırlanmıştır.

## 1. Aklında kalması gereken üç cümle

1. `AI-Engineering-System`, sistemi geliştirdiğimiz ve ana dosyalarını sakladığımız klasördür.
2. `%USERPROFILE%\.claude`, Claude Code'un o bilgisayarda kullandığı kurulu dosyaların bulunduğu klasördür.
3. `update.ps1`, ana klasörde yaptığımız sistem güncellemelerini kurulu `.claude` klasörüne aktarır.

Ana klasördeki dosyaları düzenle. `.claude` altındaki dağıtılmış dosyaları elle düzenleme.

## 2. Arkadaşının bilgisayarına kurulum

1. `AI-Engineering-System` klasörünün tamamını USB belleğe kopyala. `.git` klasörünü de kopyalarsan Git geçmişi korunur.
2. Arkadaşın klasörü kendi bilgisayarında örneğin `Documents` içine kopyalasın.
3. Arkadaşın bu klasörü VS Code ile açsın.
4. VS Code içinden **Terminal → New Terminal** seçsin.
5. Önce kurulum ön izlemesini çalıştırsın:

   ```powershell
   .\05-deployment\install.ps1 -WhatIf
   ```

6. Ön izleme beklenen kaynak ve hedefleri gösteriyorsa gerçek kurulumu çalıştırsın:

   ```powershell
   .\05-deployment\install.ps1
   ```

7. Claude Code'u yeniden başlatsın. Arkadaşın kendi Claude Code hesabını kullanır; senin hesabına ihtiyaç yoktur.

> Not: Windows PowerShell betik çalıştırma ilkesi nedeniyle betik engellenirse, kurum veya bilgisayar güvenlik politikasını aşmaya çalışma. Ekrandaki hata mesajını inceleyip güvenli şekilde çöz.

## 3. İki GitHub deposunu birbirinden ayır

İki ayrı depo kullanılır:

- **AI-Engineering-System deposu:** Agent, Skill, workflow, şablon ve kurulum dosyalarını tutar. Yazılım projelerinin kaynak kodu burada tutulmaz.
- **Geliştirilecek projenin deposu:** Uygulamanın kodu, gereksinimleri, mimari belgeleri, testleri ve proje `CLAUDE.md` dosyası burada tutulur. İki geliştirici bu depoyu paylaşır.

Her bilgisayarda AI Engineering System ayrı kurulur. Proje kodu ise iki bilgisayarda da aynı proje GitHub deposundan alınır. Claude Code hesaplarının farklı olması ortak Git deposunu kullanmaya engel değildir.

## 4. Yeni projeye nasıl başlanır?

1. Proje için ayrı bir klasör ve ayrı GitHub deposu oluştur.
2. Proje klasörünü VS Code ile aç ve Claude Code'u bu klasörde başlat.
3. Uzun bir açıklama yazmak yerine şu kısa talimatı ver:

   ```text
   Kurulu AI Engineering System'i kullanarak bu projeyi başlat. Mevcut dosyaları ve gereksinimleri incele, project-lifecycle iş akışını uygula. Geliştirme planını oluşturmadan önce bu projeyi kaç kişinin geliştireceğini sor. Onayım olmadan uygulamaya başlama.
   ```

4. Orchestrator önce **tek kişi mi, takım mı** diye sorar.
5. Tek kişi seçilirse standart proje yaşam döngüsü uygulanır.
6. Takım seçilirse geliştirici sayısı, isimleri/kimlikleri, sorumlulukları ve çalışma biçimi kaydedilir. Kullanıcı eş zamanlı çalışmayı özellikle istemedikçe sıralı çalışma varsayılandır.

Seçim proje kökündeki `CLAUDE.md` dosyasına kaydedilir. Böylece her oturumda tekrar sorulmaz.

## 5. İki kişi sırayla nasıl çalışır?

Varsayılan kural: **Aynı anda yalnızca bir kişi proje dosyalarını değiştirir.**

### Sen çalışmayı bitirirken

1. Claude Code'a `Ara verelim, projeyi diğer geliştiriciye devretmeye hazırla.` de.
2. Orchestrator mevcut işi güvenli noktada durdurur, test sonuçlarını ve `git status`/diff durumunu kontrol eder.
3. Proje `CLAUDE.md` içindeki Resume Point'i günceller: ne bitti, ne kaldı, hangi dosyalar değişti ve sıradaki iş nedir?
4. Değişiklikleri gözden geçir. Proje için kararlaştırılan Git teslim kuralına göre commit ve push yap. Push işlemi için gerekli yetki/onay yoksa bunu yapma; teslimi tamamlanmış gibi bildirme.
5. Arkadaşına hangi branch/commit üzerinden devam edeceğini bildir.

### Arkadaşın çalışmaya başlarken

1. Önceki geliştiricinin çalışmayı bıraktığını teyit eder.
2. Proje klasöründe `git status` kontrolü yapar; kendi yerel değişikliklerini korur.
3. Anlaşılan branch'i GitHub'dan günceller (`fetch`/`pull`) ve teslim commit'ini doğrular.
4. Claude Code'a `CLAUDE.md Resume Point'i oku, sıradaki işi ve gerekli sağlık kontrolünü özetle; henüz değişiklik yapma.` der.
5. Sağlık kontrolünden sonra onaylanan sıradaki işe başlar.

Arkadaşın ara verdiğinde aynı adımları uygularsınız ve sen devralırsın.

## 6. İki önemli kural

- **Resume Point ne yapılacağını söyler; Git kodu ve dosyaları diğer bilgisayara taşır. İkisi de gereklidir.** Sadece Resume Point güncellemek kodu paylaşmaz.
- **AI Engineering System deposu ile proje deposunu karıştırma.** Sistem kurallarını güncellemek için ilk depoda çalışılır; uygulama geliştirmek için proje deposunda çalışılır.

Ayrıntılı teknik kurallar: `02-ai-team/workflows/project-lifecycle.md` Bölüm 9 ve `02-ai-team/workflows/agent-coordination.md` Bölüm 13.
