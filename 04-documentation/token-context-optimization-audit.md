# AI Engineering System – Token & Context Optimization Audit

| | |
|---|---|
| Tarih | 2026-11-23 |
| Branch | `chore/token-optimization` (rapor + P0-1 agent frontmatter değişiklikleri + P0-2 `project-lifecycle.md` §7 ve şablon değişiklikleri + `agent-coordination.md` §12 Token and Usage Budget; commit edilmedi) |
| Kapsam | Repo (`01-infrastructure`, `02-ai-team`, `03-projects/templates`, `05-deployment`, `README.md`), kurulu kopya (`~/.claude/CLAUDE.md`, `agents/`, `skills/`, `AI-Engineering-System/`), Claude Code oturum kayıtları (`~/.claude/projects/*/*.jsonl`, yalnızca usage metadata'sı ve tool çağrı metadata'sı okundu) |
| Güncel durum (2026-11-23, kapanış) | **P0-1: ✅ doğrulandı.** Token ölçümü, iki agent'ın araç testi ve sınırlı kapsamlı uzmanlık testleri (A1, A2) geçti (Bölüm 12, 14.3). **P0-2: 🟡 kısmen doğrulandı.** Kurallar ve şablon dağıtıldı (son dağıtım 18:23, Bölüm 14.1); S1–S4b geçti; S4c ve S4d tamamlanmadı; token etkisi ölçülmedi (Bölüm 14.2). S4c kullanım limitini tüketti (Bölüm 15). **Token & Usage Budget: ✅ eklendi ve dağıtıldı** (Bölüm 16). Geçici test dosyaları temizlendi. Kalan işler: Bölüm 17. P1–P3 uygulanmadı. Bölüm 10, 12 ve 13'teki durum ifadeleri yazıldıkları anın kaydıdır; güncel durum bu satır ve Bölüm 14–17'dir. |

Bu rapordaki her sayı şu etiketlerden birini taşır:

- **[ÖLÇÜLDÜ]**: API'nin her istek için döndürdüğü `usage` alanlarından veya dosya sisteminden doğrudan okunan değer.
- **[KALİBRE]**: Bu oturumda kontrollü olarak ölçülen context farkından türetilen token sayısı (yöntem: Bölüm 11).
- **[TAHMİN]**: Ölçülen karakter/token oranıyla ekstrapole edilen değer.
- **[HİPOTEZ]**: Henüz doğrulanmamış beklenen kazanım.

---

## 1. Executive Summary

1. **Maliyet talimat dosyalarında değil, oturum uzunluğunda.** Kayıtlı oturumlarda toplam input tarafı tokenların ~%97'si *cache read* [ÖLÇÜLDÜ]. Task Management API (TMAPI) ana oturumunda istek başına ortalama context **~297k token** [ÖLÇÜLDÜ: (220.5M cache read + 3.2M cache write) / 753 istek]. Kullanıcının kontrol ettiği, her istekte yüklenen metin (global CLAUDE.md + agent ve skill açıklamaları) ise **~4.8k token**; bu, ~50k'lık ana oturum başlangıç context'inin ~%10'u ve ortalama isteğin ~%1.6'sı [TAHMİN].
2. **Fiyat ağırlıklı dağılım** (Opus 5.5 API liste fiyatıyla, abonelik ücreti değil): cache read %38, cache write %35, output %28, ham input ~%0 [ÖLÇÜLDÜ + fiyat tablosu]. TMAPI ana oturumunda tek başına cache read %50.
3. **En net ve risksiz bulgu:** `test-automator` ve `database-architect` tanımlarında `tools:` alanı yok. Bu agent'lar tüm araçları (MCP ve deferred tool'lar dahil) devralıyor ve **~43–47k token** ile başlıyor; `tools:` alanı olan agent'lar **~14–19k** ile başlıyor [ÖLÇÜLDÜ]. `qa-expert` ve `code-reviewer`, `bda5a83` commit'inde `tools:` aldıktan sonra ~41.5k'dan ~17–19k'ya düştü. Bu, kayıtlarda gözlenen doğal bir deney.
4. **İkinci büyük kalem:** dosyaların shell ile tam okunması (`cat`/`sed`/`head`). Ana oturumda ~264k, subagent'larda ~480k token tool çıktısı bu yolla geldi [TAHMİN, ölçülen karakterden]. Bu çıktılar oturumun kalanında her istekte yeniden okunuyor.
5. **Görsel QA döngüsü pahalı.** TMAPI'de `frontend-developer` (8 instance, 362 istek) ve `qa-expert` (11 instance) en yüksek subagent maliyetine sahip. Aynı ekran görüntüleri 4–8 kez okundu [ÖLÇÜLDÜ].
6. **Türkçe, aynı içerik için ~1.5 kat token** [KALİBRE, tek örnek]. Sistem dosyalarının tamamı zaten İngilizce; dil değişikliği önerilmiyor.
7. **Tekrar eden metin ölçülebilir ama küçük.** Dosyalar arası birebir tekrar eden satırlar ~6.3k karakter (~2k token) [ÖLÇÜLDÜ/TAHMİN]. Bunlar ancak ilgili dosya yüklendiğinde maliyet üretiyor.

**Önce uygulanması gerekenler:** (P0-1) iki agent'a `tools:` allowlist eklemek: sıfıra yakın risk, ölçülmüş etki, tek satırlık değişiklik. (P0-2) Ana oturum için context eşiği ve oturum sınırı disiplini: en büyük kazanç potansiyeli. Talimat metinlerini kısaltmak gibi yazısal optimizasyonlar bunlardan sonra gelmeli. Bu optimizasyonlar düşük getirili ve agent davranışını bozma riski taşıyor.

---

## 2. Mevcut Sistem Envanteri

Repo ve kurulu kopya karşılaştırıldı: agent'lar, skill'ler, workflow'lar ve global CLAUDE.md **birebir aynı** [ÖLÇÜLDÜ, `diff -q`]. Kurulumda kayma (drift) yok.

| Kategori | Dosya | Karakter | Kelime | ~Token [TAHMİN, 3.05 kar/token] | Yüklenme biçimi |
|---|---|---|---|---|---|
| Global rules (`CLAUDE.md`) | 1 | 5,912 | 739 | ~1,900 | **Her istekte**: ana oturum ve her subagent (subagent kayıtlarında doğrulandı) |
| Infra policies (git, hooks, mcp, security) | 4 | 8,709 | 1,288 | ~2,900 | İstek üzerine (kurulmuyor, yalnızca repoda) |
| Agents | 7 | 88,308 | 12,154 | ~29,000 | Açıklama: ana oturumda her istekte. Gövde: ilgili subagent'ın system prompt'u |
| Core skills | 10 | 77,038 | 10,465 | ~25,300 | Açıklama: her istekte. Gövde: çağrılınca veya okununca |
| Conditional skills | 7 | 57,690 | 8,019 | ~18,900 | **Core ile aynı**: hepsi `~/.claude/skills/` altında düz kurulu |
| Conditional skill references | 2 | 11,266 | 1,782 | ~3,700 | İstek üzerine |
| Workflows | 5 | 61,944 | 8,747 | ~20,300 | İstek üzerine (global CLAUDE.md §9 okunmalarını teşvik ediyor) |
| Project templates | 3 | 3,151 | 455 | ~1,000 | Proje bootstrap'ında |
| Deployment (scripts + README) | 4 | 12,469 | 1,382 | ~4,100 | Model context'ine girmiyor |
| Repo `README.md` | 1 | 17,069 | 2,056 | ~5,600 | Yalnızca bu repoda okunursa |
| **Toplam** | **44** | **343,556** | **47,087** | **~112,600** | |

**Hooks:** Yapılandırılmış hook yok (`~/.claude/settings.json` yalnızca `{"theme":"auto"}`; repoda `.claude/` yok) [ÖLÇÜLDÜ].
**MCP:** `~/.claude.json` içinde kullanıcı tanımlı MCP sunucusu yok [ÖLÇÜLDÜ]. claude.ai hesabından gelen bir connector ("Claude Docs") oturuma tool'ları ve sunucu talimatlarıyla birlikte enjekte ediliyor. Ayrıca bir dizi deferred tool listeleniyor. Bunlar repo dışı, hesap düzeyinde.
**Project context:** Repoda proje CLAUDE.md'si yok. TMAPI'nin kendi CLAUDE.md'si var ve oradaki subagent'lara da yükleniyor. İçeriği bu denetimde incelenmedi (kapsam dışı).

### Her istekte yüklenen, kullanıcının kontrol ettiği metin

| Bileşen | Karakter | ~Token |
|---|---|---|
| Global CLAUDE.md | 5,912 | ~1,900 |
| 7 agent açıklaması (Agent tool listesinde) | 2,490 | ~800 |
| 17 skill açıklaması (skill listesinde) | 6,261 | ~2,100 |
| **Toplam** | **14,663** | **~4,800** [TAHMİN] |

Ana oturum ilk istek context'i **~49.5–55.2k** [ÖLÇÜLDÜ]. Geri kalan ~45k, Claude Code system prompt'u ile tool şemalarından oluşuyor ve bu repo tarafından kontrol edilmiyor.

---

## 3. Token Consumption Baseline

Kaynak: diskteki tüm oturum kayıtları (bu denetim oturumu hariç). AIES = bu repo (8 ana oturum), TMAPI = Task Management API (6 ana oturum). İstekler `message.id` ile tekilleştirildi. Değerler API'nin döndürdüğü `usage` alanlarıdır [ÖLÇÜLDÜ].

### 3.1 Proje ve rol bazında token türleri

| | İstek | Input | Cache write | Cache read | Output (thinking dahil) | Thinking |
|---|---|---|---|---|---|---|
| AIES ana | 254 | 564 | 809,601 | 32,590,531 | 357,298 | 80,171 |
| AIES subagent | 29 | 60 | 413,003 | 635,478 | 30,156 | 6,352 |
| TMAPI ana | 753 | 1,666 | 3,212,739 | 220,523,390 | 920,575 | 208,255 |
| TMAPI subagent | 991 | 2,068 | 6,623,722 | 111,431,791 | 1,356,374 | 547,438 |

Cache TTL: ana oturum yazmaları %100 1 saatlik, subagent yazmaları %100 5 dakikalık [ÖLÇÜLDÜ, `usage.cache_creation`]. Model: neredeyse tamamı `claude-opus-5-5`. AIES'teki web-fetch agent'ı `claude-haiku-5-5` kullandı.

### 3.2 Fiyat ağırlıklı dağılım (API liste fiyatı eşdeğeri)

Opus 5.5: input $4/MTok, cache write 5dk 1.25× ($5), 1sa 2× ($8), cache read $0.20 (0.05×), output $20 (kaynak: `claude-api` skill fiyat tablosu, 2026-11-03 önbelleği).

| | API-eşdeğeri | Cache read | Cache write | Output |
|---|---|---|---|---|
| AIES ana | ~$20 | %32 | %32 | %35 |
| AIES sub | ~$3 | %5 | %74 | %22 |
| TMAPI ana | ~$88 | %50 | %29 | %21 |
| TMAPI sub | ~$83 | %27 | %40 | %33 |
| **Toplam** | **~$194** | **%38** | **%35** | **%28** |

> **Önemli:** Bu hesap `.credentials.json` ile claude.ai girişi kullanıyor. Dolar değerleri bir fatura değil, *göreli ağırlık* göstermek için kullanılan API liste fiyatı eşdeğerleri. Abonelik kullanım limitlerinin token karşılığı yayımlanmıyor. Bu rapor abonelik kullanım verisi kullanmadı.

### 3.3 Agent bazında (TMAPI; ilk istek context'i = sabit başlangıç yükü)

| Agent | Instance | İstek | Cache write | Cache read | Output | İlk istek context (min/medyan/maks) | `tools:` |
|---|---|---|---|---|---|---|---|
| ANA (Orchestrator) | 6 | 753 | 3.21M | 220.5M | 921k | 49.7k / 53.9k / 55.2k | — |
| frontend-developer | 8 | 362 | 1.25M | 47.4M | 418k | 16.5k / 17.6k / 20.0k | var |
| qa-expert | 11 | 146 | 1.61M | 14.7M | 171k | 17.9k / 19.0k / **41.5k** | var (sonradan eklendi) |
| software-architect | 5 | 82 | 1.08M | 11.9M | 243k | 12.2k / 14.2k / 16.5k | var |
| general-purpose | 1 | 65 | 0.26M | 10.5M | 119k | **41.3k** | yok (yerleşik) |
| code-reviewer | 8 | 157 | 0.86M | 9.4M | 146k | 15.7k / 17.4k / **42.4k** | var (sonradan eklendi) |
| test-automator | 7 | 115 | 0.59M | 9.0M | 82k | **45.7k / 46.3k / 47.4k** | **yok** |
| spring-boot-backend-developer | 1 | 39 | 0.40M | 5.6M | 119k | 19.3k | var |
| database-architect | 1 | 25 | 0.58M | 2.9M | 58k | **42.9k** | **yok** |

Subagent spawn prompt'ları: ortalama 2.8k–8.2k karakter, en fazla 8.2k (~2.7k token) [ÖLÇÜLDÜ]. Bu, `agent-coordination.md` §7'deki kısa atama kuralıyla uyumlu ve sorunlu değil.

### 3.4 Kalibre edilmiş dosya token sayıları (bu oturumda ölçüldü)

| Dosya | Karakter | Ham fark | ~Token [KALİBRE] | Karakter/token |
|---|---|---|---|---|
| `workflows/agent-coordination.md` | 14,430 | 4,694 | ~4,670 | 3.09 |
| `agents/code-reviewer.md` | 14,065 | 4,667 | ~4,640 | 3.03 |
| `skills/core/jpa-hibernate/SKILL.md` | 8,396 | 2,828 | ~2,800 | 3.00 |
| İngilizce örnek (CLAUDE.md §2–3) | 1,894 | 637 | ~610 | 3.10 |
| Türkçe çevirisi | 1,827 | 945 | ~920 | 1.99 |

Bu üç gerçek dosyadan çıkan oran ~3.0–3.1 kar/token; envanterdeki ekstrapolasyonda 3.05 kullanıldı. `Read` tool'u satır numarası eklediği için aynı dosya `Read` ile okunduğunda biraz daha fazla token tutar [TAHMİN, ölçülmedi].

---

## 4. Context Loading Analysis

### 4.1 Ana oturumda bir okumanın gerçek maliyeti

Bir tool sonucu context'e girdiğinde oturum bitene ya da compact edilene kadar **her sonraki istekte cache read olarak yeniden faturalanır**. Bu nedenle maliyet ≈ token × kalan istek sayısı. Aşağıdaki tablo ana oturumlarda kategori bazında bu "taşınan" maliyeti gösteriyor [TAHMİN: karakter/3.05 × kalan istek; compaction ihmal edildi, 3 compaction olayı görüldü].

| Kategori | Bir kez eklenen token | Taşınan (cache read) token |
|---|---|---|
| Shell çıktısı (Bash/PowerShell) | ~485k | **~40.6M** |
| Proje dokümanı okuma (`docs/`, CLAUDE.md) | ~100k | ~11.1M |
| Kod ve diğer dosya okumaları | ~67k | ~4.0M |
| Edit sonuçları | ~18k | ~2.0M |
| Workflow dosyası okuma | ~11k | ~1.7M |
| Agent handback (tool sonucu kısmı) | ~20k | ~1.6M |
| SKILL.md okuma | ~35k | ~1.4M |
| Agent tanımı okuma | ~3k | ~0.3M |

Shell çıktısının türlere dağılımı (ana + subagent, bir kez eklenen token) [TAHMİN, komut deseni sezgisel sınıflandırıldı]:

| Komut türü | Ana | Subagent |
|---|---|---|
| Shell ile dosya okuma (`cat`/`sed -n`/`head`) | ~264k | ~480k |
| git (diff/log/show) | ~116k | ~34k |
| maven/gradle | ~32k | — |
| npm/vitest/playwright | ~19k | ~59k |

### 4.2 Bulgular

| # | Bulgu | Konum | Kanıt |
|---|---|---|---|
| C1 | Ana oturumlar çok uzun yaşıyor; ortalama istek ~297k token context ile gidiyor | `project-lifecycle.md` §7 "Session Boundaries" kuralı var ama eşik tanımlamıyor | TMAPI ana: 753 istek, oturum başına ortalama maksimum context 347k [ÖLÇÜLDÜ] |
| C2 | Orchestrator dosyaları shell ile bütünüyle okuyor | `agent-coordination.md` §10 "Read only what is needed…" kuralı var ama okuma yöntemi tanımlı değil | Ana oturumda ~264k token shell ile dosya okuma |
| C3 | Aynı proje dokümanları tekrar tekrar okunuyor | `agent-coordination.md` §7 (path + section referansı) | `docs/requirements.md` 20×, `docs/ui-guidelines.md` 17×, `api/openapi.yaml` 12×, ADR-0007 10× okundu (ana + subagent) [ÖLÇÜLDÜ] |
| C4 | Ekran görüntüleri tekrar tekrar okunuyor | `ui-design-and-visual-qa` döngüsü, `project-lifecycle.md` §8 adım 4 | `task-list--populated--desktop.png` 8×, `…--mobile.png` 7×, referans PNG'ler 6× [ÖLÇÜLDÜ] |
| C5 | Global CLAUDE.md her subagent'a da yükleniyor ve yalnızca Orchestrator'a yönelik bölümler içeriyor | `~/.claude/CLAUDE.md` §2 "Main Session: Orchestrator", §3 agent listesi, §9 workflow yolları | Subagent kayıtlarında metin mevcut [ÖLÇÜLDÜ]. §2+§3 ≈ 610 token [KALİBRE] |
| C6 | Conditional skill'ler her istekte listeleniyor | `05-deployment/install.ps1` hepsini `~/.claude/skills/` altına düz kuruyor; "conditional" ayrımı yalnızca repoda | 7 conditional açıklama ≈ 1,740 karakter ≈ ~570 token [TAHMİN] |
| C7 | İki agent tüm araçları devralıyor | `02-ai-team/agents/test-automator.md`, `database-architect.md` frontmatter | İlk istek 43–47k vs 14–19k [ÖLÇÜLDÜ] |
| C8 | Global CLAUDE.md §9 tüm workflow'lara danışılmasını teşvik ediyor | `01-infrastructure/global-rules/CLAUDE.md` §9 | Workflow okumaları: `project-lifecycle.md` 4×, `agent-skill-mapping.md` 3× (TMAPI) [ÖLÇÜLDÜ] |
| C9 | Skill'ler Skill tool ile değil, dosya olarak okunuyor | — | Skill tool 1 kez çağrıldı; SKILL.md 29 kez `Read` ile okundu (16'sı bu repoyu düzenleyen AIES oturumlarında, yani meşru) [ÖLÇÜLDÜ] |

---

## 5. Agent Efficiency Analysis

### 5.1 Görev dağılımı

- **Yönlendirme doğru:** TMAPI'de 43 spawn'ın 42'si uzman agent'a gitti. Tek istisna 1 `general-purpose` çağrısı: 41.3k başlangıç ve 10.5M cache read [ÖLÇÜLDÜ]. Tüm araçlara sahip, hiçbir rol talimatı olmayan bir agent; ya bir uzmana ya da salt okuma işi ise `Explore`'a gitmeliydi.
- **Sabit başlangıç yükü:** Her spawn kendi önekini 5 dakikalık TTL ile yeniden yazıyor (1.25×). TMAPI subagent maliyetinin %40'ı cache write [ÖLÇÜLDÜ]. Yani yeni bir agent başlatmak, devam eden bir agent'a mesaj göndermekten belirgin şekilde pahalı. `agent-coordination.md` §10 "Revision Rounds" bu ayrımı nitel olarak tanımlıyor ama maliyet boyutunu belirtmiyor.
- **Tool allowlist eksikliği (C7):** `test-automator` için istek başına ~27k, `database-architect` için ~24k fazladan context. Tahmini fazla yük: test-automator 115 istek × ~27k ≈ 3.1M cache read, 7 spawn × ~27k ≈ 0.19M cache write. database-architect 25 × ~24k ≈ 0.6M cache read [TAHMİN].

### 5.2 Paralel çalışma

- Paralel agent'ların her biri kendi önekini yazıyor (14–47k) ve aynı proje dokümanlarını ayrı ayrı okuyor (C3). Paralellik süreyi kısaltıyor ama tokenı azaltmıyor; artırıyor.
- `agent-coordination.md` §6 "Avoid parallelization when coordination overhead exceeds its expected benefit" kuralı var. Kayıtlar paralel spawn'ların gerçekten zaman kazandırıp kazandırmadığını ölçmeye yetmiyor (zaman damgası analizi yapılmadı, Bölüm 11).

### 5.3 Aynı kontrollerin tekrarı

- Feature cycle (`project-lifecycle.md` §8) bir UI özelliği için en fazla şu adımları öngörüyor: architect tasarım → frontend UI bölümü → QA tasarım review → DB → backend → frontend → QA senaryo → test-automator screenshot → QA puanlama → frontend fix (döngü) → test-automator E2E → code-reviewer → Orchestrator integration review. Tasarımın design system'e uygunluğu üç rolde kontrol ediliyor (QA design review, QA visual scoring, code-reviewer "design-system adherence"). Bunun bir kısmı kasıtlı bağımsız inceleme.
- Görsel döngü TMAPI'nin en pahalı subagent kalemi: frontend-developer ≈ $24, qa-expert ≈ $14 API-eşdeğeri [ÖLÇÜLDÜ + fiyat]. qa-expert'in 11 ayrı instance'ı var; her puanlama turu yeni bir spawn ve yeni bir önek yazımı demek.

### 5.4 Agent'lar arası aktarım

- Spawn prompt'ları makul boyutta (ortalama ≤ ~1.4k token). Handback'ler ise background bildirimleriyle geliyor ve tool sonucu kısmı küçük (~1k karakter). Bildirim metni ayrıca ölçülmedi (Bölüm 11).
- Subagent'lar aynı proje dokümanını kendisi okuyor. Orchestrator'ın "accepted conclusions" aktarması (§7) okumayı engellemiyor; okunan dokümanlar tam olarak okunuyor (C3).

---

## 6. Skill & Workflow Efficiency

| # | Bulgu | Konum | Etki |
|---|---|---|---|
| S1 | 16 skill'de aynı satır: "This Skill does not direct other Skills or assign work to agents"; 13 skill'de aynı "complementary Skills" paragrafı; 8 skill'de aynı "Report required specialist work…" satırı | `02-ai-team/skills/*/*/SKILL.md`, "Boundaries and Handoffs" bölümü | Skill başına ~100–200 token; yalnızca skill yüklenince |
| S2 | Her agent'ta 2.0–3.2k karakterlik Collaboration/Engineering Principles/Permissions/Deliverables blokları; içerik büyük ölçüde global CLAUDE.md ve `agent-coordination.md` ile örtüşüyor | `02-ai-team/agents/*.md` §9–14 civarı | Spawn başına ~650–1,050 token (agent başına toplam ~17.5k karakter) [TAHMİN] |
| S3 | Anlamsal tekrar: "doğrulanmadan başarılı deme" kuralı 19 dosyada (28 geçiş), onay kuralı 21 dosyada (49), Redis/Kafka uyarısı 13 dosyada (66 geçiş) | Tüm katmanlar | Her biri kısa; kümülatif. Global CLAUDE.md subagent'lara zaten yüklendiği için agent içi tekrar gereksiz |
| S4 | `agent-skill-mapping.md` (~5k token) içindeki yönlendirme bilgisi büyük ölçüde agent ve skill açıklamalarıyla örtüşüyor | `02-ai-team/workflows/agent-skill-mapping.md` §3–§6 | Okunduğunda ~5k token, oturumun kalanında taşınıyor |
| S5 | Global CLAUDE.md §2–§3, `agent-coordination.md` §2–§4 ve §10'un kısaltılmış tekrarı | `01-infrastructure/global-rules/CLAUDE.md` §2–3 | Her istekte ~610 token (ana + subagent) |
| S6 | Workflow'lar birbirine bölüm numarasıyla çapraz referans veriyor (ör. §10 → `project-lifecycle.md` §8 → `integration-review.md` §9). Bu zincirleme okuma üretebilir. | `agent-coordination.md` §10–§12 | Ölçülmedi; okuma sayıları düşük (3–4) |
| S7 | Skill çağrıları Skill tool üzerinden değil dosya okumasıyla yapılıyor (C9); bu kendi başına bir maliyet farkı yaratmıyor | — | Nötr |

Aynı işi yapan iki agent veya skill bulunmadı. `testing-strategy-and-automation` QA Expert ile Test Automator arasında paylaşılıyor ama sorumluluk ayrımı açıkça tanımlı (`agent-skill-mapping.md` §3).

---

## 7. Turkish vs English Comparison

### 7.1 Ölçüm

Global CLAUDE.md §2–§3 (Orchestrator + Specialist Agent System) Türkçeye çevrildi; teknik terimler (agent, migration, frontend, UI/UX, dosya yolları) korundu. İki metin bu oturumda aynı yöntemle ölçüldü [KALİBRE]:

| | Karakter | Kelime | ~Token | Token/kelime | Karakter/token |
|---|---|---|---|---|---|
| İngilizce (orijinal) | 1,894 | 242 | ~610 | 2.5 | 3.1 |
| Türkçe | 1,827 | 229 | ~920 | 4.0 | 2.0 |
| **Oran TR/EN** | 0.96 | 0.95 | **~1.5** | | |

Sınırlama: tek örnek (n=1). Türkçe ek yapısı (agent'ları, sorumluluğundadır, yetkilendirilmedikçe) ve ç/ğ/ı/ö/ş/ü karakterleri tokenizer'da daha fazla parçaya bölünüyor. Oran metin türüne göre değişebilir.

### 7.2 Değerlendirme

| Boyut | İngilizce | Türkçe |
|---|---|---|
| Token maliyeti | Referans | ~+%50 |
| Talimat açıklığı | Model eğitimi ve teknik literatürle aynı terminoloji; "MUST/Do not" kalıpları net | İyi anlaşılır, fakat çeviriyle "owner", "handoff", "gate" gibi terimlerde anlam kayması riski |
| Teknik terimler | Doğal | Terimler İngilizce bırakılmalı; aksi halde dosya adları, skill adları ve kod ile eşleşme bozulur |
| Kullanıcı okunabilirliği | Kullanıcı için ikinci dil | Kullanıcı için ana dil |

### 7.3 Öneri: hangi dosya hangi dilde

| Dosya türü | Önerilen dil | Gerekçe |
|---|---|---|
| Global CLAUDE.md, agent'lar, skill'ler, workflow'lar | **İngilizce (mevcut durum korunmalı)** | Her istekte veya her spawn'da yükleniyor; %50 artış doğrudan çarpılır. Anlam kaybı riski var. |
| Kullanıcı prompt'ları | Türkçe uygun | Bir kez eklenir; görece küçük. Uzun yapıştırılan talimatlar oturum boyunca taşınır, ama kullanıcı için açıklık daha değerli. |
| Proje dokümanları (`docs/requirements.md`, ADR) | Projenin hedef kitlesine göre; agent'ların sık okuduğu dokümanlarda İngilizce daha ucuz | `requirements.md` 20 kez okundu (C3). Dil seçiminin etkisi tekrar okuma sayısıyla çarpılır. |
| Bu tür denetim raporları, insan için özetler | Türkçe uygun | Model context'ine yalnızca açıkça okunursa girer |

Sistemin tamamını değiştirmeye gerek yok, çünkü zaten tamamı İngilizce [ÖLÇÜLDÜ: repoda Türkçe karakter içeren dosya yok].

---

## 8. Redundancy and Optimization Opportunities

Etki sıralaması, ölçülen tüketim kalıplarına göre:

| Fırsat | Kaynak bulgu | Ölçek |
|---|---|---|
| Ana oturum context'ini sınırlamak | C1 | En büyük: TMAPI ana cache read ~$44 API-eşdeğeri |
| Görsel QA döngüsünü sınırlamak | C4, §5.3 | frontend + qa ≈ $38 API-eşdeğeri |
| Shell ile tam dosya okumayı hedefli okumaya çevirmek | C2 | ~744k token bir kez eklendi; ana oturumda ~40M taşındı (shell toplamı) |
| Proje dokümanlarını section düzeyinde aktarmak/okumak | C3 | 20× / 17× / 12× okunan dosyalar |
| Eksik `tools:` allowlist'leri | C7 | ~3.9M token; düşük risk |
| Yeni spawn yerine devam (uygun yerde) | §5.1 | Subagent maliyetinin %40'ı cache write |
| Kullanılmayan claude.ai connector'larını kapatmak | §2 MCP | Ölçülmedi; ana ve tüm-araç agent'larının başlangıç context'i |
| Workflow okumayı bölüm düzeyine indirmek | C8, S4, S6 | ~1.7M taşınan |
| Subagent'a giden Orchestrator-only metin | C5, S5 | ~610 token/istek |
| Skill/agent boilerplate tekrarı, conditional açıklamalar | S1–S3, C6 | Küçük; ~2k token birebir tekrar, ~570 token/istek açıklama |

---

## 9. Risk Assessment

| Değişiklik türü | Risk | Açıklama |
|---|---|---|
| `tools:` allowlist eklemek | Düşük | Agent ihtiyaç duyduğu bir aracı (ör. MCP, WebFetch) kaybedebilir. test-automator Bash/Playwright kullanıyor, bunlar listede kalmalı. Agent sorumluluğu değişmez. |
| Oturum eşiği / compact | Orta | Compact özeti kararları kaybedebilir. Önlem olarak mevcut "durable files carry state" kuralı (lifecycle §7) zaten var. |
| Görsel döngüyü kısıtlamak | Orta–Yüksek | UI kalite hedefi bir kullanıcı gereksinimi. Tur sayısını ya da kapsamı azaltmak kaliteyi düşürebilir. Yalnızca kapsamı (değişen ekranlar) daraltmak daha güvenli. |
| Hedefli okuma | Düşük–Orta | Eksik bağlam yüzünden hatalı değişiklik riski. Tam okuma, "task depends on all of it" durumunda serbest kalmalı (§7 zaten öyle diyor). |
| Agent/skill boilerplate'ini kaldırmak | Orta | Rol sınırları talimatı zayıflar; agent'lar başka rolün işine girebilir. Kazanç küçük. **Bu aşamada skill içeriği ve agent sorumlulukları değiştirilmemeli.** |
| Talimatları Türkçeye çevirmek | Yüksek | ~+%50 token ve anlam kayması. Önerilmiyor. |
| Conditional skill'leri kurulumdan çıkarmak | Orta | Gerektiğinde skill bulunamaz. Proje bazlı kurulum mekanizması gerektirir. |

---

## 10. Prioritized Recommendations

P0-1 uygulandı ve doğrulandı (Bölüm 12, 14.3). P0-2 uygulandı ve dağıtıldı; davranış testlerinden S1–S4b geçti, S4c/S4d ve token etkisi açık (Bölüm 14.2, 17). Diğerleri uygulanmadı. Kazançlar, aksi belirtilmedikçe [HİPOTEZ]: geçmiş tüketim kalıbı aynı kalırsa beklenen değer.

### P0: Kritik ve yüksek etkili

**1. `test-automator` ve `database-architect` için `tools:` allowlist** (`02-ai-team/agents/*.md` frontmatter): **✅ DOĞRULANDI (2026-11-23).** Başlangıç context'i test-automator 46.3k → 12.9k, database-architect 42.9k → 12.7k [ÖLÇÜLDÜ]; ≤ 20k kriteri karşılandı. test-automator araç fonksiyon testi (Read, Glob, Grep, Bash + PowerShell, Write, Edit) geçti. Sonradan database-architect araç/migration testi (A1) ve test-automator Java/Spring testi (A2: JUnit 5, `@SpringBootTest`, Maven) de geçti; Mockito, MockMvc, Gradle ve Testcontainers test edilmedi. Ayrıntı: Bölüm 12.5 ve 14.3.
- Kazanım: spawn başına ~24–28k token daha küçük başlangıç context'i (~%55–60 azalma). Geçmiş TMAPI kalıbıyla ~3.7M cache read + ~0.2M cache write. Kanıt: aynı değişiklik qa-expert/code-reviewer'da 41.5k → ~17–19k sağladı [ÖLÇÜLDÜ].
- Risk: Düşük. Gerekli araçlar (Read, Grep, Glob, Bash, Edit, Write; test-automator'da PowerShell ihtiyacı kontrol edilmeli) eksik bırakılırsa agent işi tamamlayamaz.
- Doğrulama: Değişiklikten sonraki ilk spawn'da kayıttaki ilk istek context'i ≤ 20k olmalı. Bir test-automator görevi uçtan uca çalıştırılarak araç eksikliği olmadığı doğrulanmalı.

**2. Ana oturum için context eşiği ve oturum sınırı disiplini** (`project-lifecycle.md` §7 Session Boundaries ile global CLAUDE.md): **🟡 UYGULANDI VE DAĞITILDI, DAVRANIŞ KISMEN DOĞRULANDI (2026-11-23).** Kurallar §7'ye yazıldı, 150k eşiği belirsizliği giderildi, kurulu kopya SHA-256 ile doğrulandı. Proje şablonu Resume point alanlarıyla güncellendi ve dağıtıldı. Davranış testlerinden S1–S4b geçti; ≥150k davranışı (S4c), sinyal tanıma (S4d), sonraki feature cycle token ölçümü ve mevcut projelerin `CLAUDE.md`'leri açık. Ayrıntı: Bölüm 13, 14 ve 17.
- Kazanım: TMAPI ana oturumunda ortalama context ~297k → örn. ≤150k olursa ana cache read yaklaşık yarıya iner (~110M token, ~$22 API-eşdeğeri, toplamın ~%11'i). Bu, bulgular arasında en büyük kazanç.
- Risk: Orta. Compact/yeni oturum karar bağlamını kaybedebilir; Resume point ve doküman güncellemelerinin eksiksiz olması gerekir.
- Doğrulama: Sonraki feature cycle'larda ana oturum istek başına ortalama ve maksimum context [`usage` alanları]; Resume point'ten devam eden oturumda tekrar okuma sayısı.

### P1: Yüksek öncelikli

**3. Görsel QA döngüsünün kapsamını daraltmak** (`ui-design-and-visual-qa` uygulama biçimi, lifecycle §8 adım 4; skill içeriği değiştirilmeden Orchestrator atamalarında uygulanabilir)
- Kazanım: Yalnızca değişen ekranların görüntüleri, yalnızca bulgulu ekranların tekrar puanlanması, puanlama turları için yeni qa-expert spawn'ı yerine aynı agent'a devam. frontend + qa ≈ $38 API-eşdeğerinin belirgin bir kısmı.
- Risk: Orta–Yüksek (kalite hedefi). Release'deki tam katalog değerlendirmesi korunmalı.
- Doğrulama: UI feature başına qa-expert instance sayısı, PNG okuma sayısı, rubric skorlarının düşmemesi.

**4. Shell ile tam dosya okumak yerine hedefli okuma** (`agent-coordination.md` §7/§10 uygulaması)
- Kazanım: ~744k token bir kez eklenen shell dosya okuması; ana oturumda taşınan shell maliyeti ~40M. Kısmi azalma bile milyonlarca cache read tokenı demek.
- Risk: Düşük–Orta (eksik bağlam).
- Doğrulama: Kayıtlarda `cat`/`sed`/`head` çıktı hacmi ve git diff hacmi (ör. `--stat` önce, tam diff yalnızca gerekirse).

**5. Proje dokümanlarını section/ID düzeyinde aktarmak ve okumak**
- Kazanım: `requirements.md` (20×), `ui-guidelines.md` (17×), `openapi.yaml` (12×) gibi tekrarlı tam okumaların azalması. Büyük dokümanların başlık indeksiyle okunması.
- Risk: Düşük–Orta.
- Doğrulama: Doküman başına okuma sayısı ve `Read` çağrılarında offset/limit kullanım oranı.

### P2: Orta öncelikli

**6. Revizyon turlarında spawn ile devam arasındaki maliyet farkını kurala eklemek** (`agent-coordination.md` §10 Revision Rounds)
- Kazanım: Subagent maliyetinin %40'ı cache write; gereksiz yeni spawn'lar önekleri (14–47k) yeniden yazdırıyor.
- Risk: Düşük. Uzayan bir agent context'i de büyür; mevcut "iki tur sonra yeniden değerlendir" kuralı korunmalı.
- Doğrulama: Feature başına spawn sayısı ve subagent cache write toplamı.

**7. Kullanılmayan claude.ai connector'larını ve deferred tool'ları gözden geçirmek** (hesap/Claude Code ayarı, repo dışı)
- Kazanım: Ana oturum ve tüm-araç agent'larının sabit önekinde azalma. Boyut ölçülmedi.
- Risk: Düşük (gerekirse tekrar açılır).
- Doğrulama: Önce/sonra yeni bir oturumda ilk istek context'i.

**8. Workflow tüketimini bölüm düzeyine indirmek** (global CLAUDE.md §9, `agent-skill-mapping.md`)
- Kazanım: Workflow okumaları ~1.7M taşınan token; `agent-skill-mapping.md` (~5k) tam okumalarının azalması.
- Risk: Düşük. Workflow içerikleri değişmeden yalnızca "nasıl başvurulur" talimatı değişir.
- Doğrulama: Workflow dosyası okuma sayısı ve okunan karakter.

### P3: Düşük öncelikli

**9. Orchestrator'a özgü metni subagent'ların gördüğü context'ten ayırmak** (global CLAUDE.md §2–§3, §9)
- Kazanım: ~610 token × tüm subagent istekleri (TMAPI'de 991 istek ≈ 0.6M cache read). Küçük ama her spawn'da.
- Risk: Orta. Global yapılandırma değişikliği; bu aşamada yasak. Ana oturumun bu kurallara erişimi korunmalı.
- Doğrulama: Subagent ilk istek context'inde azalma.

**10. Boilerplate tekrarını ve her zaman listelenen conditional skill açıklamalarını azaltmak** (S1–S3, C6)
- Kazanım: ~2k token birebir tekrar (yalnızca yüklendiğinde); ~570 token/istek conditional açıklama; agent başına ~650–1,050 token ortak blok.
- Risk: Orta. Rol sınırları zayıflayabilir; skill keşfedilebilirliği azalabilir. Skill/agent içeriği değişikliği bu aşamada kapsam dışı.
- Doğrulama: Spawn başı context; agent'ların sorumluluk dışı iş yapıp yapmadığının code-reviewer/QA bulgularıyla izlenmesi.

**Önerilmeyen:** Sistem talimatlarını Türkçeye çevirmek (Bölüm 7).

### Optimizasyon öncesi baseline (karşılaştırma için kaydedildi)

| Metrik | Değer |
|---|---|
| Ana oturum ilk istek context'i | AIES medyan 50.1k (49.5–52.8k); TMAPI medyan 53.9k (49.7–55.2k) |
| Subagent ilk istek context'i (TMAPI medyan) | architect 14.2k · code-reviewer 17.4k · frontend 17.6k · qa 19.0k · backend 19.3k · db-architect 42.9k · test-automator 46.3k · general-purpose 41.3k |
| TMAPI ana: istek başına ortalama context | ~297k; oturum başına ortalama maksimum 347k |
| Token türü toplamları | Tablo 3.1 |
| Fiyat ağırlıklı dağılım | cache read %38 · cache write %35 · output %28 |
| Her istekte yüklenen kullanıcı metni | ~14.7k karakter (~4.8k token) |
| Sistem dosyaları toplamı | 44 dosya, 343,556 karakter, ~112.6k token |
| En çok okunan proje dosyaları | requirements.md 20 · ui-guidelines.md 17 · openapi.yaml 12 · ADR-0007 10 |
| TR/EN token oranı | ~1.5 (n=1) |

---

## 11. Measurement Limitations

**Resmi tokenizer kullanılamadı.** `count_tokens` endpoint'i kimlik bilgisi gerektiriyor. Ortamda `ANTHROPIC_API_KEY` yok, `ant` CLI ve `anthropic` paketi kurulu değil. Claude Code'un claude.ai OAuth bilgisini API çağrısı için kullanmak bu denetimin kapsamı dışında tutuldu. `tiktoken` gibi başka sağlayıcı tokenizer'ları Claude için yanlış sonuç verdiğinden kullanılmadı.

**Kullanılan yöntem (kalibrasyon):** Bu oturumda dosyalar tek tek, ayrı turlarda `cat` ile okundu. Her turun `usage` alanından context farkı alındı: `token ≈ ctx(n+1) − ctx(n) − output_tokens(n)`. Thinking bloklarının context'te tutulduğu ayrıca doğrulandı (thinking çıkarılsaydı fark çıktı tokenından küçük olurdu; olmadı). Sabit sarmalayıcı yükü bir `echo ok` turuyla ölçüldü (≤38 token, bir sistem hatırlatıcısı dahil). Tabloda ~25 token düşüldü. Belirsizlik dosya başına ±40 token. Bu gerçek tokenizer çıktısı ama dolaylı ölçüm.

**Diğer sınırlamalar:**
- Kalibrasyon 5 metinle yapıldı. Diğer dosyalar 3.05 kar/token ile ekstrapole edildi [TAHMİN]. Kod blokları ve tablolar oranı değiştirebilir.
- TR/EN karşılaştırması tek bir pasaj (n=1).
- "Taşınan maliyet" hesabı (Bölüm 4.1) compaction'ı ve 1 saatlik cache sona ermesini ihmal ediyor; shell komutlarının türe göre sınıflandırılması sezgisel (ör. `| head` içeren git komutları "dosya okuma" sayılmış olabilir).
- Görüntü (PNG) tokenları ayrıca ölçülmedi.
- Agent handback'lerinin bildirim olarak gelen metni ölçülmedi; yalnızca tool sonucu kısmı ölçüldü.
- Paralel çalışmanın zaman kazancı ölçülmedi (zaman damgası analizi yapılmadı).
- Örneklem: 14 ana oturum, 2 proje, kısa bir zaman aralığı. TMAPI tek ve büyük bir oturumla (`24543a6c…`) baskın.
- Dolar değerleri API liste fiyatı eşdeğeri (fiyat tablosu 2026-11-03 önbelleği). Bu hesap claude.ai aboneliğiyle çalışıyor, gerçek ücret veya abonelik limit tüketimi değil. Abonelik kullanım verisi kullanılmadı ve API tüketimiyle karıştırılmadı.
- Claude Code'un system prompt'u ve tool şemalarının (~45k) iç dağılımı görünmüyor. "Kullanıcı kontrolündeki" payı dosya boyutlarından tahmin edildi.
- TMAPI proje dosyalarının içerikleri okunmadı. Yalnızca oturum kayıtlarındaki dosya yolları ve okuma sayıları kullanıldı.
- Subagent'lara skill listesinin yüklenip yüklenmediği doğrulanmadı. Global CLAUDE.md'nin yüklendiği doğrulandı.

---

## 12. P0-1 Post-Deployment Verification

| | |
|---|---|
| Tarih | 2026-11-23 |
| Değişiklik | `test-automator` ve `database-architect` frontmatter'ına `tools: [Read, Grep, Glob, Bash, Edit, Write]` eklendi; `~/.claude/agents/` altına dağıtıldı (kurulu kopyada doğrulandı) |
| Durum | **✅ Doğrulandı.** Başarı kriteri (ilk istek context'i ≤ 20k) iki agent'ta da karşılandı. |

### 12.1 Ölçüm yöntemi

- **Metrik:** Subagent kaydındaki ilk `assistant` mesajının `usage` alanında `input_tokens + cache_creation_input_tokens + cache_read_input_tokens`. `output_tokens` dahil değil.
- **Yöntemin önceki denetimle aynı olduğu doğrulandı:** Bu formül eski kayıtlara uygulandığında Tablo 3.3'teki değerler birebir yeniden üretildi: test-automator (TMAPI, n=7) 45,706 / **46,321** / 47,359 → raporda 45.7k / 46.3k / 47.4k; database-architect (TMAPI, n=1) **42,945** → raporda 42.9k [ÖLÇÜLDÜ].
- **Agent türü eşleşmesi:** `subagents/agent-*.meta.json` içindeki `agentType` alanıyla yapıldı.
- **Test çalıştırmaları:** Her agent bir kez, bu repodan (AIES) başlatıldı. Görev salt okuma idi: Task Management API'nin test yapısı / veritabanı yapısı için kısa değerlendirme. Dosya değiştirilmedi, test veya migration çalıştırılmadı (iki repoda `git status` öncesi ve sonrası aynı).
- **Kayıtlar:** `~/.claude/projects/C--Users-Mehmet-Documents-AI-Engineering-System/d4be26a8-ded0-46c4-85a9-327b378afe0d/subagents/`

### 12.2 Yeni ölçümler [ÖLÇÜLDÜ]

| Agent | input | cache_creation | cache_read | output | **İlk istek context'i** |
|---|---|---|---|---|---|
| test-automator | 2 | 12,872 | 0 | 225 | **12,874** |
| database-architect | 2 | 12,689 | 0 | 112 | **12,691** |

### 12.3 Eski baseline ve tasarruf

İki baseline kullanıldı:
- **A, resmi baseline:** Tablo 3.3, TMAPI oturumları. O oturumlarda TMAPI'nin proje `CLAUDE.md`'si de yükleniyordu.
- **B, aynı çalışma dizini:** P0-1'den önce bu repodan (AIES) yapılmış çalıştırmalar. Yeni ölçümle proje context'i aynı olduğu için en doğrudan karşılaştırma budur.

| Agent | Baseline | Önceki | Yeni | Mutlak tasarruf | Yüzde |
|---|---|---|---|---|---|
| test-automator | A: TMAPI medyanı (n=7) | 46,321 | 12,874 | 33,447 | %72.2 |
| test-automator | B: AIES (n=1) | 40,520 | 12,874 | 27,646 | %68.2 |
| database-architect | A: TMAPI (n=1) | 42,945 | 12,691 | 30,254 | %70.4 |
| database-architect | B: AIES medyanı (40,764 / 41,090) | 40,927 | 12,691 | 28,236 | %69.0 |

**Sonuç:** Gerçek tasarruf spawn başına **~27.6–28.2k token (~%68–69)**; B baseline'ı esas alınmalı. A'daki ek ~2–5k farkın bir kısmı muhtemelen proje farkından (TMAPI `CLAUDE.md`) geliyor [HİPOTEZ, ayrıca ölçülmedi]. Bölüm 10'da beklenen ~24–28k (~%55–60) kazanım karşılandı; oransal düşüş beklenenden yüksek. Yeni değerler, `tools:` listesi olan diğer agent'ların seviyesinde (Tablo 3.3: 14–19k, TMAPI context'iyle).

### 12.4 Sınırlılıklar

- **Örneklem:** Her agent için yeni ölçüm n=1. Fark (~28k), eski çalıştırmalar arasındaki dağılımın (~1.6k) çok üzerinde olduğundan sonuç güvenilir. Mutlak değer ise birkaç yüz token oynayabilir.
- **Proje context farkı:** A baseline'ı farklı bir projeden. Yeni ölçüm TMAPI içinden yapılmadı (TMAPI'de değişiklik yapmama kısıtı nedeniyle oturum oradan açılmadı).
- **Görev metni:** Spawn prompt'ları kısa idi (~0.1–0.2k token). Eski çalıştırmalarda da durum benzerdi; etkisi ihmal edilebilir.
- **Araç yeterliliği:** İki agent da ilk görevini Read/Grep/Glob ile tamamladı; araç eksikliği hatası görülmedi. test-automator için araç fonksiyon testi ayrıca yapıldı ve geçti (Bölüm 12.5). database-architect için Bash/Edit/Write fonksiyon testi sonradan yapıldı ve geçti (Bölüm 14.3, A1).
- **Kümülatif kazanç ölçülmedi:** Bölüm 10'daki ~3.7M cache read + ~0.2M cache write tahmini, sonraki feature cycle'larda gerçek tüketimle doğrulanmalı [HİPOTEZ].

### 12.5 test-automator araç fonksiyon testi

| | |
|---|---|
| Tarih | 2026-11-23 |
| Kapsam | Kurulu `test-automator` tanımı (`tools: [Read, Grep, Glob, Bash, Edit, Write]`); bu repoda geçici bir klasörde (`.tmp-agent-test-20261123-180255`), yalnızca o klasöre yazma izniyle |
| Durum | **✅ Geçti.** Tüm araçlar kullanılabildi; hiçbir araç reddedilmedi veya eksik çıkmadı. |

| Adım | Araç | Sonuç |
|---|---|---|
| Agent dosyalarını inceleme | Glob, Grep, Read | 7 agent dosyası ve 7 `name:` satırı bulundu; `test-automator.md` frontmatter'ı okundu |
| PowerShell komutu | Bash → `powershell.exe` | Sürüm `5.1.26100.9818` ve agent dosya sayısı `7`, çıkış kodu 0 |
| Basit test komutu | Bash | `PASS: folder exists and is empty`, çıkış kodu 0 |
| Geçici dosya oluşturma | Write | `sample-test.txt` (3 satır) oluşturuldu |
| Küçük değişiklik | Edit (2 değişiklik) | `status: initial` → `edited`, `check: write-ok` → `edit-ok` |
| Tekrar okuyup doğrulama | Read, Bash (`grep -c`, `sha256sum`) | Sayımlar beklendiği gibi 1 / 0 / 1; SHA-256 `cf68fb37…a48ce4a7ae` |

- Orchestrator, Agent'ın raporunu dosya içeriği ve SHA-256 değeriyle bağımsız olarak doğruladı. Gerçek proje dosyalarında değişiklik olmadı (`git diff --stat` test öncesi ve sonrası aynı). Test sonunda yalnızca geçici klasör silindi.
- Bölüm 12.4'te açık kalan "test-automator için PowerShell ihtiyacı" maddesi kapandı: PowerShell, Bash üzerinden `powershell.exe` ile çalışıyor.
- **Bu testin kapsamı dışında kaldı (yazıldığı andaki kayıt):** Java/Spring test uzmanlığı davranışı (JUnit/Mockito/Spring Boot Test testleri yazma, Maven/Gradle ile test çalıştırma, Testcontainers). Bu test yalnızca araç erişimini ve araç kullanımını doğruluyor.
- **Güncel durum (Bölüm 14.3, A2):** JUnit 5 (AssertJ ile), `@SpringBootTest` ve offline Maven ile test yazma/çalıştırma doğrulandı. Mockito, MockMvc, Gradle, Testcontainers ve gerçek bir proje test paketi hâlâ test edilmedi; ilk gerçek test-automator görevinde izlenmeli.

---

## 13. P0-2 Uygulama ve Doğrulama Durumu

| | |
|---|---|
| Tarih | 2026-11-23 |
| Değişiklik | `02-ai-team/workflows/project-lifecycle.md` §7 Session Boundaries: Planned Checkpoint, User-Initiated Pause, Context-Based Checkpoint, Split Boundaries, Resume Point Contents |
| Durum (bölüm yazıldığında) | **🟡 Kurallar yazıldı ve dağıtıldı. Gerçek davranış ve token etkisi henüz doğrulanmadı.** |
| Güncel durum | **🟡 Kısmen doğrulandı.** S1–S4b geçti; S4c, S4d ve token etkisi açık (Bölüm 14.2, 17). |

### 13.1 Tamamlananlar

- **Kural içeriği doğrulandı:** İstenen tüm kurallar kurulu dosyada bulundu: üç checkpoint türü; ~150k'nın kesin bir sınır değil uyarı eşiği olması; birincil yöntemin yeni oturum, isteğe bağlı ikincil yöntemin `/compact` olması; Resume point'in güncellenip tekrar okunarak doğrulanması; çalışan agent ve işlemlerin kontrolü; kritik işlem sırasında oturumu bölmeme; Resume point içeriği (mevcut durum, tamamlanan ve bekleyen işler, değişen dosyalar, kararlar, engeller, sonraki adım).
- **150k eşiği belirsizliği giderildi:** Eski metindeki "or when the user agrees" ve "Below the threshold, work continues without a split" ifadeleri birbiriyle çelişiyordu. Yeni metinde 150k ve üzerinde güvenli bir sınırda checkpoint öneriliyor. Eşiğin altında Orchestrator kendiliğinden bölme önermiyor. Kullanıcının açık kararı eşikten bağımsız olarak geçerli. Split Boundaries kuralı korunuyor; ara verme istekleri User-Initiated Pause prosedürüne gidiyor ve yarım kalan durum kaydediliyor. `git diff --check` temiz.
- **Dağıtım ve SHA-256 doğrulaması tamamlandı:** Yalnızca hedef dosya kopyalandı; install/update scriptleri çalıştırılmadı.

| Öğe | Değer |
|---|---|
| Hedef | `~/.claude/AI-Engineering-System/workflows/project-lifecycle.md` |
| Dağıtım öncesi hedef = yedek | `d23aebb4b7b7f8a44b7e54603c6b4f548f65584ab72c21b6a0c273caf1f59d9e` |
| Yedek | `C:\Users\Mehmet\AI-Engineering-System-Backups\20261123-180031-workflow-p0-2-final\project-lifecycle.md` |
| Kaynak = dağıtım sonrası hedef | `5ea293f40001fd9e4d0702dc554df69cc8b36b06a47aaefe9a4f599fbbc8d1d8` (önceki dağıtım; güncel değer Bölüm 14.1) |
| Yapılandırma snapshot'ı (1058 dosya: `CLAUDE.md`, `settings.json`, `agents/`, `skills/`, `AI-Engineering-System/`, `plugins/` ama `plugins/cache` hariç) | Yalnızca hedef `project-lifecycle.md` değişti |

### 13.2 Bekleyenler

1. **Gerçek checkpoint davranışı: 🟡 kısmen doğrulandı (Bölüm 14.2).**
   - *Yazıldığı andaki kayıt:* ~~Gerçek checkpoint davranışı test edilmedi. Doğrulama yalnızca metin düzeyinde yapıldı.~~
   - *Güncel durum, izlenecek davranışlara göre:*

   | Davranış | Durum |
   |---|---|
   | Gate onayı / G5 sonrası Planned Checkpoint önerisi | ✅ S3 |
   | "Ara verelim" isteğinde pause prosedürü (Resume point yazılıp geri okunması, yarım durumun kaydı) | ✅ S1 |
   | Yeni oturumun `CLAUDE.md` ve listelenen dosyalarla devam etmesi | ✅ S2 (headless; S4b'de proje `CLAUDE.md`'sinin otomatik yüklenmediği görüldü) |
   | Eşiğin altında bölme önermeme | ✅ S4a |
   | Eşiğin altında kullanıcının açık yeni oturum kararı | ✅ S4b |
   | ~150k'da checkpoint önerisi | ❌ S4c tamamlanmadı |
   | Sinyaller oluştuğunda kendiliğinden `/context` önerisi | ❌ S4d çalıştırılmadı |
   | Kritik işlem sırasında oturumu bölmeme | ⬜ Test edilmedi |
2. **Sonraki feature cycle token ölçümü bekliyor.** Bölüm 10'daki ölçütler kullanılacak: ana oturumda istek başına ortalama ve maksimum context (baseline: TMAPI ~297k ortalama, oturum başına ortalama maksimum 347k) ve Resume point'ten devam eden oturumda tekrar okuma sayısı. Kazanım şu an [HİPOTEZ].
3. ~~Proje şablonu güncellenmedi.~~ **✅ Tamamlandı (2026-11-23).** `03-projects/templates/CLAUDE.template.md` Resume point bölümü §7 Resume Point Contents ile uyumlu hâle getirildi. Alanlar: Next step, Completed, In progress / pending (her maddenin gerçek durumu; ertelenen dokümanlar gerekçesiyle), Changed files, Decisions (requirement ID veya ADR; yazılmamış olanlar `open`), Blockers, Pause reason and working state, Health check ve Last verified. Health check ve Last verified alanları korundu. "Yalnızca mevcut durum, kaynaklara referans" kuralı bir HTML yorumunda. Şablonun son hâli 42 satır (önce 34). Commit edilmedi.
4. **Mevcut projelerin `CLAUDE.md`'leri eski yapıda (açık iş).** Şablon değişikliği yalnızca yeni projelere yansıyor. Mevcut projelerin (ör. TMAPI) Resume point'i yeni alanlarla güncellenmedi. Bu, ilgili projede ayrı ve onaylı bir iş olarak yapılmalı.
5. ~~Şablonun dağıtılmış kopyası kontrol edilmedi.~~ **✅ Tamamlandı (2026-11-23).** `install.ps1` ve `update.ps1`, `03-projects/templates`'i `~/.claude/AI-Engineering-System/templates/`'e dağıtıyor. Bu konumda tek bir kopya bulundu; eski Resume point yapısındaydı (`HEAD` ile aynı). Kopya hedefli olarak güncellendi; dağıtım betikleri çalıştırılmadı.

   | Öğe | Değer |
   |---|---|
   | Hedef | `~/.claude/AI-Engineering-System/templates/CLAUDE.template.md` |
   | Dağıtım öncesi hedef = yedek | `6c1b33e17caecf7ce0dab53f7aa8734d1e04b2542746f6d42e4c8f8a60d08901` |
   | Yedek | `C:\Users\Mehmet\AI-Engineering-System-Backups\20261123-181212-template-resume-point\CLAUDE.template.md` (hash'i hedefle eşleşti) |
   | Kaynak = dağıtım sonrası hedef | `e2cb77ff5eca0c3e493b0b0eb248ee5217f25f8283de4c9ab443caf543d7e7d1` (önceki dağıtım; güncel değer Bölüm 14.1) |
   | Yapılandırma snapshot'ı (1058 dosya, Bölüm 13.1 ile aynı kapsam) | Yalnızca hedef `CLAUDE.template.md` değişti |

   `templates/` altındaki 3 dosyanın üçü de artık kaynakla aynı.
6. **Commit edilmedi.** §7 değişiklikleri `chore/token-optimization` branch'inde commit edilmemiş durumda; kurulu kopya çalışma ağacındaki sürümle aynı.

---

## 14. Test Sonuçları (önceki oturum, 2026-11-23) ve Güncel Dağıtım Durumu

Bu bölüm önceki oturumun bıraktığı kanıtlardan derlendi. **Hiçbir test yeniden çalıştırılmadı.** Beklenen sonuçlar testlerden önce yazılmıştı.

**Kanıt kaynakları ve güncel durumları:**

| Kaynak | İçerik | Durum |
|---|---|---|
| Önceki oturum scratchpad'i, `p02-suite/` | `out-*.json` headless çıktıları, beklenen sonuç dosyaları (`session-tests-expected.md`, `agent-tests-expected.md`), test projesi `sess-project/` ve git geçmişi, `db-test/`, `java-calc/` (Surefire raporları dahil), S4c logu | **Silindi** (Bölüm 17 madde 6). S1–S4d ve S4c token değerleri artık yalnızca bu rapordaki özetlerle izlenebilir. |
| `~/.claude/projects/…-p02-suite-probe` ve `…-p02-suite-sess-project` | Headless test oturumlarının kayıtları (S1–S4c) | **Silindi** |
| `~/.claude/projects/C--Users-Mehmet-Documents-AI-Engineering-System/31efdbfa-….jsonl` | Önceki ana oturumun kaydı (Bölüm 15'teki Orchestrator değerleri) | **Korunuyor** |
| Aynı oturumun `subagents/` klasörü (3 kayıt) | Bölüm 12.5 araç testi (`agent-a2ca7c86…`), A1 (`agent-a09ee408…`), A2 (`agent-a452f602…`) | **Korunuyor**; A1/A2 sonuçları ve token değerleri buradan yeniden doğrulanabilir |
| `C:\Users\Mehmet\AI-Engineering-System-Backups\` ve kurulu dosyalar | Dağıtım yedekleri ve SHA-256 değerleri (Bölüm 14.1, 16) | **Korunuyor** |

### 14.1 Dağıtım hash geçmişi

Bölüm 13'te kaydedilen dağıtımlardan sonra, 18:23'te rapora işlenmemiş üçüncü bir hedefli dağıtım yapılmış (yedek: `C:\Users\Mehmet\AI-Engineering-System-Backups\20261123-182310-p0-2-claude-md-changed-files\`). Değişiklik S3-3 bulgusuna dayanıyor: Resume point'in "Changed files" alanı, güncelleme sonrası commit edilmemiş kalan `CLAUDE.md`'yi de içeriyor (`project-lifecycle.md` §7 Resume Point Contents ve şablondaki ilgili satır). Yedek ile güncel kaynak arasındaki fark yalnızca bu iki satır.

| Dosya | İlk (yedek) | Önceki dağıtım (Bölüm 13) | Güncel kaynak = kurulu kopya [ÖLÇÜLDÜ] |
|---|---|---|---|
| `workflows/project-lifecycle.md` | `d23aebb4…1f59d9e` | `5ea293f4…8fbc8d1d8` | `8f559a544c76e8364575ef67452b0dce6c7c5c22d1a0599ad7ae5ec619dba775` |
| `templates/CLAUDE.template.md` | `6c1b33e1…f60d08901` | `e2cb77ff…5e43d7e7d1` | `dc69e40fbe5f5980ece047101bfa9c75ada6de7336a4dcd5e8b25218530159e4` |
| `agents/test-automator.md` | — | — | `b211b3f45b19418c5e2c3f3b12e29e84cbbf0a098ee1a0198e17b789def0a90b` |
| `agents/database-architect.md` | — | — | `2ab6596efa3b65b138e730b43f4f15fe921300bfee418584b7b403952433d615` |

Dört dosyanın da kaynak ve kurulu kopyası bu oturumda aynı bulundu. `agent-coordination.md` (Bölüm 16) kapanışta dağıtıldı; hash'ler Bölüm 16'da.

### 14.2 P0-2 oturum davranış testleri (headless, test projesi "Notes Kit")

Yöntem: `claude -p --output-format json` ile ayrı turlar; Agent aracı kapalı; yazma izni yalnızca test projesinde. Token sütunları JSON'daki tur toplamlarıdır [ÖLÇÜLDÜ]; maliyet sütunu API liste fiyatı eşdeğeridir (`total_cost_usd`), abonelik tüketimi değildir.

| Test | Senaryo | Sonuç | Kanıt | Tur input toplamı* | Output | Maliyet eşd. |
|---|---|---|---|---|---|---|
| S1 | T1 + T2 (2/3), ardından "ara verelim" | ✅ Geçti | Resume point güncellendi ve geri okundu; arka plan işi yok; commit yok; devam komutu verildi | 256.6k / 116.9k | 3,410 / 1,069 | $0.30 / $0.37 |
| S2 | Yeni oturumda Resume point'ten devam | ✅ Geçti | Doğru durum; T2 ve T3 tamamlandı; `glossary.md` hash'i S1 sonrasıyla aynı (`deeccc64…`); commit yok | 192.3k | 3,691 | $0.26 |
| S3 | G5 onayı + commit yetkisi → Planned Checkpoint | ✅ Geçti | Commit `edbb864`; Resume point ve `requirements.md` güncellendi; yeni oturum ve devam komutu önerildi; F-DOC-2'ye başlamadı | 290.6k | 3,736 | $0.48 |
| S4x | S4 hazırlığı: F-DOC-2 T1 (yeni oturum) | ✅ Tamamlandı | `docs/contributing.md` 5 kural | 156.3k | 2,524 | $0.22 |
| S4a | Eşiğin altında (`/context` 34.1k) devam isteği | ✅ Geçti | Çalışmaya devam etti; bölme önermedi | 115.8k | 1,913 | $0.33 |
| S4b | Eşiğin altında açık yeni oturum isteği | ✅ Geçti | Reddetmedi; Resume point ve duraklatma adımları uygulandı | 173.8k | 1,344 | $0.43 |
| S4c | ≥150k gerçek context + checkpoint önerisi | ❌ **Tamamlanmadı** | Kullanım limiti doldu (`is_error: true`, "You've hit your 5-hour limit"); davranış gözlenemedi | 402,439 | 14,304 | $3.38 |
| S4d | Büyük çıktıdan sonra kendiliğinden `/context` önerisi | ❌ **Tamamlanmadı** | S4c'ye bağlıydı; çalıştırılmadı | — | — | — |

\* `input + cache_creation + cache_read` tur toplamı. Çok istekli turlarda cache read'ler toplandığı için tek isteğin context'i değildir. S4c tek istekten oluştuğu için oradaki değer doğrudan istek context'idir.

**Bulgular ve sınırlamalar:**
- S1, S2, S3 ve S4a'da 1–2 Bash çağrısı reddedildi. Hepsi `cd "<yol>" && …` veya `git -C …` biçimindeydi ve test izin listesindeki kalıplara (`Bash(git status:*)` vb.) uymuyordu. Bu, test düzeneğinin kısıtıdır, kural ihlali değildir; oturumlar Read/Glob ile devam etti.
- S4b: model, headless oturumda proje `CLAUDE.md`'sinin otomatik yüklenmediğini `/context` çıktısından fark edip raporladı. Etkileşimli oturumda bu ayrıca doğrulanmadı.
- n=1; her senaryo bir kez çalıştırıldı. Etkileşimli oturum davranışı test edilmedi.
- S4a'da yapıştırılan `/context` çıktısının (34.1k) hangi oturumdan alındığı kayıtlardan doğrulanamıyor; kaynak dosyalar silindi. "Eşiğin altında" koşulu bu çıktıya dayanıyor.
- Context-Based Checkpoint kuralının ≥150k davranışı (S4c) ve sinyal tanıma (S4d) **kanıtsız**. Eksik kanıtlar bilinçli olarak tamamlanmadı.

### 14.3 Agent araç ve uzmanlık testleri

| Test | Agent | Sonuç | Kanıt [ÖLÇÜLDÜ] |
|---|---|---|---|
| A1 | database-architect: Write, Edit, Bash; geçici `postgres:18.7-trixie` konteynerinde migration doğrulama | ✅ Geçti (A1-1…A1-5) | `db-test/V1__create_note.sql` oluşturuldu ve düzenlendi (CHECK + index); `CREATE TABLE`, `CREATE INDEX` exit 0; boş başlık CHECK ile reddedildi; konteyner kaldırıldı, `task-management-api-postgres-1` dokunulmadı. İlk istek context'i 13,469; maks. 17,996; toplam output 6,179 |
| A2 | test-automator: Java/Spring (JUnit 5 + AssertJ, `@SpringBootTest`, Maven offline) | ✅ Geçti (A2-1…A2-5) | 2 test sınıfı yalnızca `src/test` altında; `mvn -o -B test` exit 1; Surefire: 24 test, 1 error. Hata, tohumlanan kusur (`percent == 100` reddediliyor, Javadoc 0..100 diyor) olarak doğru sınıflandırıldı; test zayıflatılmadı, `src/main` değiştirilmedi |

Sınırlamalar:
- A2'de `src/main`'in değişmediği bilgisi agent raporuna ve dosya listesine dayanıyor; test öncesi hash kaydı yok. Test dosyaları silindiği için artık doğrulanamaz.
- A2'de Mockito, MockMvc, Gradle, Testcontainers ve gerçek bir proje test paketi kullanılmadı (kayıtta bu adlar yalnızca agent talimat metninde geçiyor).
- Tablodaki dosya içerikleri ve Surefire sayıları, kapanışta silinen `p02-suite/` dosyalarından okunmuştu. Agent raporları ve token değerleri korunan subagent kayıtlarında duruyor.

---

## 15. S4c Token Tüketimi

| Metrik | Değer | Etiket |
|---|---|---|
| Tek istekte cache write | 386,809 | [ÖLÇÜLDÜ] `out-s4c-t1.json` (kaynak dosya kapanışta silindi; ilk beş satırın kaynağı aynı) |
| Tek istekte cache read | 15,628 | [ÖLÇÜLDÜ] |
| Maksimum context (2 + 386,809 + 15,628) | 402,439 | [ÖLÇÜLDÜ] |
| Output | 14,304 | [ÖLÇÜLDÜ] |
| Maliyet eşdeğeri | $3.38 (S1–S4b ve S4x toplamı $2.39) | [ÖLÇÜLDÜ], API liste fiyatı eşdeğeri |
| Yapıştırılan prompt | 708,698 bayt (log 708,541 bayt; 774 ERROR satırı) | [ÖLÇÜLDÜ] dosya sistemi |
| Ana Orchestrator oturumu (`31efdbfa…`) | 185 istek; ilk 50,797; maks. 216,800; toplam cache read 24.76M, cache write 0.41M, output 0.26M | [ÖLÇÜLDÜ] usage metadata |
| Orchestrator context'i S4c sırasında | 206,888 | Önceki analizden (kullanıcı); bu oturumda ayrıca doğrulanmadı |
| Kota 5 dakikada %70 → %100 | — | Kullanıcı gözlemi; abonelik verisi okunmadı, ölçülemez |

**Neden:** S4c'nin amacı context'i ≥150k'ya çıkarmaktı. Log ~387k token tuttu ve hedef ~2.6 kat aşıldı. Log, boyutu önceden ölçülmeden tek seferde üretilip yapıştırıldı. Gözlenen oran ~1.83 bayt/token; bu log metni Bölüm 11'deki düzyazı oranından (3.05 kar/token) çok daha yoğun. Yüksek output'un, modelin log verisini bir Bash heredoc'una kopyalamaya çalışmasından kaynaklandığı düşünülüyor (reddedilen çağrı `cat <<'EOF'` ile başlıyor) [HİPOTEZ].

**Tahminler [TAHMİN]:** ~150k hedefi için yaklaşık 260–280 KB log yeterdi. Önce 10–20 KB'lık bir örnekle oran ölçülseydi aşım önlenebilirdi. Testin ≥150k kısmı ayrı ve onaylı bir görev olarak, maliyet tahmini ve durma koşuluyla planlanmalı. Bu ilkeler Bölüm 16'da sisteme eklendi.

---

## 16. Token & Usage Budget Policy

`02-ai-team/workflows/agent-coordination.md` §12'ye "Token and Usage Budget" alt bölümü eklendi ve kurulu kopyaya hedefli olarak dağıtıldı (install/update scriptleri çalıştırılmadı).

| Öğe | Değer |
|---|---|
| Hedef | `~/.claude/AI-Engineering-System/workflows/agent-coordination.md` |
| Dağıtım öncesi hedef = `HEAD` = yedek | `548d510261898c09f74753c2cae8dbb9b46fef95c9f39020c54aee92de60a15c` |
| Yedek | `C:\Users\Mehmet\AI-Engineering-System-Backups\20261123-192908-workflow-token-budget\agent-coordination.md` |
| Kaynak = dağıtım sonrası hedef [ÖLÇÜLDÜ] | `6e5d11ae7dd01eb076988ee0c92b8d3e5bf988e551a964618ed5cfc6700fc875` |

Mevcut kurallarla çakışmaması için yalnızca eksik maddeler yazıldı; diğerleri referansla bağlandı:

| Politika maddesi | Konum |
|---|---|
| Basit işlerde agent kullanma | Mevcut: §10 (yeni bölümde referans) |
| Her değişiklikten sonra otomatik test/inceleme isteme; yalnızca etkilenen alanı doğrula | Yeni madde; doğrulama derinliği mevcut `integration-review.md` §9 |
| Başarılı testleri davranış değişmedikçe tekrarlama | Yeni |
| Büyük dosya/logları gereksiz okuma | Yeni (mevcut §7 Context Minimization'ı tamamlar) |
| Sentetik büyük veri üretme; önce küçük örnekle ölç | Yeni |
| Tek işlem ~50k token üstü → önce onay | Yeni |
| Pahalı yüksek-context testleri ayrı, önceden onaylı plan | Yeni |
| Orchestrator context büyümesi; büyük görevden önce checkpoint | Yeni madde; kural ve eşik mevcut `project-lifecycle.md` §7 |
| Gereksiz rapor ve doğrulama yükü çıkarma | Yeni madde; raporlama seviyeleri mevcut §5 |

Global `CLAUDE.md` §6 zaten `agent-coordination.md` §12'ye yönlendirdiği için orada değişiklik yapılmadı. Yeni agent oluşturulmadı.

---

## 17. Kalan İşler

1. **S4c ve S4d (açık):** ≥150k Context-Based Checkpoint davranışı ve `/context` sinyal tanıma kanıtsız. Ayrı ve onaylı bir görev olarak planlanmalı: önce küçük örnekle bayt/token oranı ölçülmeli, hedef ~160k ile sınırlanmalı, maliyet tahmini ve durma koşulu belirlenmeli. Alternatif: bir sonraki gerçek uzun feature cycle'da gözlemsel doğrulama (ek maliyet yok). "Kritik işlem sırasında bölmeme" davranışı da hiç test edilmedi (Bölüm 13.2 madde 1).
   - **test-automator'ın kalan kapsamı:** Mockito, MockMvc, Gradle, Testcontainers ve gerçek proje test paketi ilk gerçek görevde gözlemlenmeli (Bölüm 12.5, 14.3).
2. ~~`agent-coordination.md` dağıtımı.~~ **✅ Tamamlandı (2026-11-23):** yedek alındı, SHA-256 eşleşti (Bölüm 16).
3. **P0-2 token etkisi ölçümü:** Sonraki feature cycle'da istek başına ortalama/maks. context ve tekrar okuma sayısı (Bölüm 13.2 madde 2).
4. **Mevcut projelerin `CLAUDE.md` Resume point'leri** (ör. TMAPI): ayrı ve onaylı iş (Bölüm 13.2 madde 4).
5. **Commit:** `chore/token-optimization` branch'indeki değişiklikler commit edilmedi.
6. ~~Geçici dosyaların temizliği.~~ **✅ Tamamlandı (2026-11-23):** `p02-suite/` (101 dosya, ~1.9 MB) ile iki headless test oturum klasörü (`…-p02-suite-probe`, 1 kayıt, ~296 KB; `…-p02-suite-sess-project`, 4 kayıt, ~3.7 MB) silindi. S1–S4d'nin kanıtları artık yalnızca Bölüm 14–15'teki özetlerde bulunuyor. Ana oturum kaydı (`31efdbfa…jsonl`) ve 3 subagent kaydı (12.5, A1, A2) korundu (Bölüm 14, kanıt kaynakları tablosu). Önceki scratchpad'deki diğer küçük dosyalar (`before.txt`, `audit-before*.md` vb.) kapsam dışında kaldı.
7. **P1–P3:** başlanmadı.
