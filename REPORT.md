# Oikentic 0.7.2 — Project Report | تقرير المشروع

> **Brand.** The product is branded **Oikentic** (logo assets: `docs/brand/`, `frontend/brand/`). It was developed and released through v0.7.1 under the working title "Qwen Studio"; as of v0.7.2 the studio is named Oikentic. Everything below about the model refers to the open-weights Qwen2.5-Coder-14B-Instruct and its owners.

[English](#english) · [العربية](#العربية)

---

## English

### 1. What this project is

Oikentic is a **self-hosted, single-user, local AI coding workspace** — a Replit/Bolt-style studio that you install and run **on your own PC**. After installation it opens directly in the browser at `http://127.0.0.1:8080`; there is **no account system, no registration and no login** anywhere in the product. By default it binds to the loopback interface only, and nothing is exposed to the internet.

One install gives you the complete loop: a project workspace (file explorer, code editor, AI builder chat with persisted history), a Terminal panel that runs whitelisted build/test profiles inside an isolated sandbox and shows the real exit code, stdout/stderr and isolation summary, an AI coding agent that edits real files on disk, optional live previews and static publishing of finished projects, and a **Model Manager** that fetches the official Qwen checkpoint onto your machine — on your explicit click only. The model itself runs locally from the downloaded weights, so day-to-day use after the one-time download is fully offline.

### 2. The AI model behind it (attribution)

| | |
|---|---|
| Model | **Qwen2.5-Coder-14B-Instruct** |
| Developed by | **The Qwen team at Alibaba Cloud** |
| Weights license | **Apache-2.0** |
| Weights included here? | **No.** They are never bundled in the repository, the release ZIP or the Docker images, and nothing is downloaded at install time or on startup |
| How the weights arrive | Press **Model → Download model** in the UI: the official checkpoint is fetched from the Hugging Face Hub (`Qwen/Qwen2.5-Coder-14B-Instruct`, ≈27.5 GiB across 15 files) with resume-on-interrupt, per-shard SHA-256 verification against the Hub manifest and a disk-space precheck — or you copy the `safetensors` files into `models/` yourself |
| How the model runs | Locally, in-process (the `inference/` engine, Hugging Face `transformers`, `local_files_only=True`), served on loopback `127.0.0.1:8100/v1` in OpenAI-compatible format. After the one-time download, inference is fully offline |
| Are the weights modified? | **No.** The studio never fine-tunes or alters the weights; it loads them read-only and serves them as-is |

> **Non-affiliation notice.** Oikentic is an independent open-source project. It is **not affiliated with, endorsed by, or sponsored by Alibaba Group, Alibaba Cloud, or the Qwen team** in any way. The names "Qwen" and "Qwen2.5-Coder-14B-Instruct" refer to the open-weights model and are used solely to identify the model this studio runs; all trademarks and all rights in the model remain with their respective owners. See `LICENSES.md` and `NOTICE`.

### 3. What the studio does

- **Workspace without login:** one local workspace per installation; create projects immediately; projects, files, editor, chat history and deployments are all local (SQLite + project directories).
- **AI coding agent:** native OpenAI tool/function calling plus a JSON-text fallback; file listing, reading, writing, editing, appending and deleting are project-scoped; bounded tool loop with loop detection and history compaction.
- **Terminal:** fixed whitelisted profiles only (`auto`, `python_compile`, `pytest`, `npm_test`, `npm_build`) — project code never executes on the host or through an arbitrary shell.
- **Preview and publishing:** optional per-project preview containers and static publishing on separate hostnames (needs Docker in production; everything else runs without it).
- **Model Manager:** download / resume / verify / bind / delete the official checkpoint; progress with percent, speed, remaining time and ETA; disk-space precheck; automatic `LOCAL_INFERENCE` activation after successful verification.
- **Local inference engine:** auto device/quantization planning from **measured free VRAM** (bf16 on 40 GB+ cards, 4-bit NF4 on 24 GB cards), honest startup errors instead of silent out-of-memory.
- **Operator status:** live status of the model endpoint and sandbox runner in the UI and at `/api/system/status`.

### 4. Modifications added in this build

The base of this repository was an open-source starter (released through v0.7.1 under the working title "Qwen Studio"; the product is branded Oikentic as of v0.7.2) — a multi-user web app with an account system and an external model endpoint). Everything below was designed, implemented and verified **as additions in this build**; the full change record lives in `CHANGELOG.md`.

**Single-user local workspace (0.7.1)**
- Removed the entire account system — no login, registration, sessions, roles or passwords; the studio opens directly on the workspace; every former `/api/auth/*` route answers 404 (a dedicated scan script plus tests pin the absence).
- Safe migration for older multi-user databases: automatic timestamped backup, single-transaction merge into the one-workspace schema, full rollback on failure.
- Loopback-only binding by default; remote access is rejected at startup unless explicitly enabled.

**Local model mode and Model Manager (0.7.1 → 0.7.2)**
- New `inference/` engine that loads Qwen safetensors from `models/` and serves an OpenAI-compatible API on loopback, so no external model server is needed (`LOCAL_INFERENCE=true`).
- New Model Manager UI + `GET/POST /api/model/*` endpoints: resumable downloads (ETag-validated HTTP Range into `.part` files, finished files never re-downloaded), per-file and overall progress, disk-space precheck, SHA-256 verification of every shard, path binding for existing checkpoints, retry, delete-with-confirmation. Only model artefacts (safetensors/json/txt/jinja/md/LICENSE) are fetched — executables and archives are refused, GET/HEAD only, no token is read or sent, and installers/startup never download weights.
- Memory-aware auto quantization that plans from measured free VRAM and fails with exact figures instead of silently OOM-ing.

**GPU/CUDA install path with honest verification (0.7.2)**
- `scripts/install.bat` and `scripts/install.sh` gained an explicit `--cuda` / `--cpu` / `--with-model` choice; a CPU-only torch build is no longer installed on NVIDIA hosts.
- New `scripts/check_torch.py` runs a **real** `torch.cuda.is_available()` verification after install — a CUDA install whose torch cannot see the GPU fails with the actual cause (CPU-only build vs missing/old driver) and the fix, instead of a fake success message. Torch switching uninstalls the conflicting build first (pin: torch 2.6.0 from the official cu124 index).
- Docker GPU image fix: the model extra now resolves the full transformers dependency set and runs an in-image import smoke test.

**Unlimited-limits contract (0.7.2)**
- Every application-side limit now supports and ships with **0 = unlimited** by default: reply tokens, conversation history budget, agent tool turns, concurrent chats, daily chat/tool/deployment quotas, project count, workspace storage and file size. Positive values re-enable each guard; a dedicated test suite (`tests/test_unlimited_limits.py`) pins the contract.

**UI design passes (CSS-only) and real screenshots**
- A graphite theme refresh, then the deeper "Aurora Graphite" pass: layered surfaces with hover elevation, focus-visible rings, gradient primary buttons, asymmetric chat bubbles with entrance animation, blurred dialog backdrops, shimmer progress, slim scrollbars, favicon and meta tags — with every selector, id, breakpoint and behaviour preserved (zero HTML/JS behaviour changes).
- Five real Playwright captures of the running app (workspace, Model Manager, new-project dialog, empty state, narrow layout) live in `docs/screens/` and are embedded in the README.

**Sandbox, runner and deployment hardening**
- Terminal panel with whitelisted profiles and honest exit codes; gVisor `runsc` enforcement in production; orphan-container reaping on timeouts; static-publish path containment; a coherent timeout chain across client/runner/nginx; operator-configurable sandbox limits; npm dependency installation only through the internal Verdaccio proxy (disabled by default).

**Documentation and quality gates (English + Arabic)**
- Arabic quick start (`START_HERE_AR.md`); install guides for Windows/Linux, GPU guide, CPU guide, model deployment and runbook; `LICENSES.md` and `NOTICE` with the model attribution and non-affiliation statement.
- A 301-test pytest suite, a release gate (`scripts/verify_all.sh`), a pre-release audit with weights-exclusion enforcement, and an honest `NOT TESTED` list for everything this environment could not exercise.

### 5. Verification status (honest)

Development environment: **Linux, CPU-only, no Docker daemon, no GPU, no Windows.** Every result below is from a real execution in this environment; anything that could not run here is listed explicitly, never assumed. Details: `VALIDATION.md`.

| Check | Result |
|---|---|
| Full pytest suite | **PASS — 301 passed** |
| Release gate (`scripts/verify_all.sh`) | **ALL PASS** — pytest, JavaScript syntax, compileall, cross-doc consistency, dependency pins, release-tree rules, shell syntax |
| Live model-manager E2E (real backend + real Hugging Face Hub) | **14/14 PASS** — a real (tiny) Qwen checkpoint downloaded through the production path: manifest → HEAD → HTTP-Range resume (byte-exact) → SHA-256 → automatic `LOCAL_INFERENCE` binding → engine load → real generation |
| Scripted agent E2E through the real `/api/chat` + tool loop | **7/7 PASS** — project created, files written, a deliberate bug fixed and the fix verified on disk |
| Live UI check (Playwright, real app) | PASS — Model dialog shows repo `Qwen/Qwen2.5-Coder-14B-Instruct`, manifest 27.5 GiB / 15 files, and honestly refuses when free disk is insufficient |
| Operator smoke test (live instance) | PASS on health/version, workspace-without-login, project create/delete; sandbox-dependent steps NOT RUN (no Docker here) |
| Windows `install.bat` on real Windows | **NOT TESTED** — no Windows in this environment; 18 structural contract tests pin the CMD semantics |
| Real GPU CUDA install/load | **NOT TESTED** — no GPU here (`check_torch.py --cuda` honestly reports `torch.cuda.is_available() = False`) |
| Docker runner, gVisor, live preview containers | **NOT TESTED** — no Docker daemon here; runner logic is pinned by 20+ unit tests |
| Full 27.5 GiB 14B download | **NOT RUN** — exceeds this sandbox's disk; the identical production code path was proven with the real tiny checkpoint above |

### 6. Licenses and attribution

| Component | License | Rights holder |
|---|---|---|
| Oikentic application code | MIT (`LICENSE`) | This project's author |
| Qwen2.5-Coder-14B-Instruct weights | Apache-2.0 | Alibaba Cloud / the Qwen team |
| Third-party dependencies | Their own licenses, tabulated in `LICENSES.md` | Their respective owners |

Oikentic claims no ownership of the Qwen model, never modifies its weights, and is **not affiliated with Alibaba Group, Alibaba Cloud, or the Qwen team**. The model is downloaded by the operator, on the operator's explicit request, under its own Apache-2.0 license.

### 7. Where to look next

- Run it on your own PC: [README → "Run it on your own PC"](README.md#run-it-on-your-own-pc-local-hosting--no-docker-needed)
- Arabic quick start: `START_HERE_AR.md`
- Installation / GPU / CPU guides: `docs/INSTALL_WINDOWS.md`, `docs/INSTALL_LINUX.md`, `docs/GPU_GUIDE.md`, `docs/CPU_GUIDE.md`
- Test evidence: `VALIDATION.md` · change record: `CHANGELOG.md` · licenses: `LICENSES.md`, `NOTICE`

---

## العربية

### ١) ما هذا المشروع؟

Oikentic هو **مساحة عمل برمجية بالذكاء الاصطناعي، محلية وللمستخدم الواحد، تستضافها بنفسك** — استوديو بأسلوب Replit/Bolt تثبّته وتشغّله **على جهازك الشخصي**. بعد التثبيت يفتح مباشرة في المتصفح على `http://127.0.0.1:8080`، ولا يوجد في المنتج أي **نظام حسابات**: لا تسجيل دخول ولا إنشاء حساب ولا جلسات ولا كلمات مرور. افتراضيًا يلتقط التطبيق على واجهة الحلقة المحلية (loopback) فقط، ولا يُكشف أي شيء للإنترنت.

تثبيت واحد يمنحك الحلقة الكاملة: مساحة عمل للمشاريع (مستكشف ملفات، محرر أكواد، محادثة وكيل برمجي مع سجل محفوظ)، ولوحة Terminal تشغّل ملفات بناء/اختبار مُدرجة في قائمة بيضاء داخل عزل وتُظهر رمز الخروج الحقيقي والمخرجات، ووكيلًا برمجيًا يعدّل ملفاتك الحقيقية على القرص، ومعاينات حية ونشرًا ثابتًا للمشاريع الجاهزة (اختياري)، و**مدير النموذج** الذي يجلب نقطة تفتيش Qwen الرسمية إلى جهازك — بموافقتك الصريحة فقط. النموذج نفسه يعمل محليًا من الأوزان المنزّلة، فالاستخدام اليومي بعد التنزيل لمرة واحدة **غير متصل بالإنترنت إطلاقًا**.

### ٢) النموذج المستخدم (الإسناد)

| | |
|---|---|
| النموذج | **Qwen2.5-Coder-14B-Instruct** |
| المطوَّر من قبل | **فريق Qwen في شركة Alibaba Cloud** |
| ترخيص الأوزان | **Apache-2.0** |
| هل الأوزان مضمّنة هنا؟ | **لا.** ليست في المستودع ولا في ملف الإصدار ZIP ولا في صور Docker، ولا يُنزَّل أي شيء وقت التثبيت أو الإقلاع |
| كيف تصل الأوزان؟ | اضغط **Model → Download model** داخل التطبيق: تُجلَب نقطة التفتيش الرسمية من Hugging Face Hub (`Qwen/Qwen2.5-Coder-14B-Instruct`، نحو 27.5 GiB في 15 ملفًا) مع استكمال عند الانقطاع، وتحقق SHA-256 لكل شِرد مقابل بيان Hub، وفحص مساحة القرص مسبقًا — أو انقل ملفات `safetensors` بنفسك إلى `models/` |
| كيف يعمل النموذج؟ | محليًا داخل العملية (محرك `inference/`، مكتبة `transformers`، بوضع `local_files_only=True`)، ويُقدَّم على الحلقة المحلية `127.0.0.1:8100/v1` بصيغة متوافقة مع OpenAI. بعد التنزيل لمرة واحدة يعمل النموذج دون أي اتصال بالإنترنت |
| هل تُعدَّل الأوزان؟ | **لا.** الاستوديو لا يُدرب النموذج ولا يعدّل أوزانه؛ يقرأها للقراءة فقط ويقدمها كما هي |

> **إشعار عدم الانتماء.** Oikentic مشروع مفتوح المصدر مستقل، وهو **غير منتسب إلى Alibaba Group أو Alibaba Cloud أو فريق Qwen، ولا يحصل على تأييدهم أو رعايتهم بأي شكل**. اسما «Qwen» و«Qwen2.5-Coder-14B-Instruct» يشيران إلى النموذج مفتوح الأوزان ويُستخدمان للتعريف بالنموذج الذي يشغّله هذا الاستوديو فقط؛ جميع العلامات التجارية وجميع حقوق النموذج مملوكة لأصحابها. راجع `LICENSES.md` و`NOTICE`.

### ٣) ماذا يقدم الاستوديو؟

- **مساحة عمل بلا تسجيل دخول:** مساحة عمل محلية واحدة لكل تثبيت؛ أنشئ المشاريع فورًا؛ المشاريع والملفات وسجل المحادثة والنشر كلها محلية (SQLite + مجلدات المشاريع).
- **وكيل برمجي:** استدعاء أدوات أصلي بأسلوب OpenAI مع بديل نصي JSON؛ سرد/قراءة/كتابة/تعديل/إلحاق/حذف الملفات داخل نطاق المشروع؛ حلقة أدوات محدودة مع كشف التكرار وضغط السجل.
- **لوحة Terminal:** ملفات تنفيذ ثابتة مُدرجة في قائمة بيضاء فقط (`auto`، `python_compile`، `pytest`، `npm_test`، `npm_build`) — كود المشروع لا يُنفَّذ على المضيف ولا عبر أي صدف حرة، بذلك عمدًا.
- **المعاينة والنشر:** حاويات معاينة لكل مشروع ونشر ثابت على نطاقات منفصلة (يحتاج Docker في النشر الإنتاجي؛ وكل ما عدا ذلك يعمل بدونه).
- **مدير النموذج:** تنزيل/استكمال/تحقق/ربط/حذف لنقطة التفتيش الرسمية؛ تقدم بالنسبة والسرعة والوقت المتبقي وETA؛ فحص مساحة القرص مسبقًا؛ تفعيل `LOCAL_INFERENCE` تلقائيًا بعد نجاح التحقق.
- **محرك الاستدلال المحلي:** تخطيط تلقائي للجهاز والتكميم من **ذاكرة VRAM الحرة المقيسة فعليًا** (bf16 على بطاقات 40GB+، وINT4 بـ NF4 على بطاقات 24GB)، وأخطاء إقلاع واضحة بدل انهيار صامت بسبب نفاد الذاكرة.
- **حالة التشغيل:** حالة نقطة نهاية النموذج ومنفّذ العزل مباشرة في الواجهة وعلى `/api/system/status`.

### ٤) التعديلات المضافة في هذه النسخة

أساس هذا المستودع هو نسخة مفتوحة المصدر (صدرت حتى v0.7.1 تحت اسم العمل «Qwen Studio»؛ وبات المنتج يحمل العلامة Oikentic اعتبارًا من v0.7.2) — تطبيق ويب متعدد المستخدمين بنظام حسابات ونقطة نهاية نموذج خارجية). كل ما يلي صُمم ونُفِّذ وتم التحقق منه **بوصفه إضافات في هذه النسخة**، والسجل الكامل للتغييرات في `CHANGELOG.md`.

**مساحة العمل المحلية للمستخدم الواحد (0.7.1)**
- حُذف نظام الحسابات بالكامل — لا تسجيل دخول ولا حسابات ولا جلسات ولا أدوار ولا كلمات مرور؛ يفتح الاستوديو مباشرة على مساحة العمل؛ كل مسارات `/api/auth/*` السابقة تجيب 404 (سكربت فحص مخصص واختبارات تثبّت الغياب).
- ترحيل آمن لقواعد بيانات المستخدمين المتعددين القديمة: نسخة احتياطية مؤرخة تلقائيًا، دمج في معاملة واحدة داخل مخطط مساحة العمل الواحدة، وتراجع كامل عند أي فشل.
- الالتقاط على الحلقة المحلية افتراضيًا؛ أي وصول بعيد يُرفض عند الإقلاع ما لم يُفعَّل صراحة.

**وضع النموذج المحلي ومدير النموذج (0.7.1 ← 0.7.2)**
- محرك `inference/` جديد يحمّل أوزان Qwen safetensors من `models/` ويقدم واجهة متوافقة مع OpenAI على الحلقة المحلية، فلا حاجة لأي سيرفر نموذج خارجي (`LOCAL_INFERENCE=true`).
- واجهة مدير النموذج + مسارات `GET/POST /api/model/*`: تنزيل قابل للاستكمال (HTTP Range مع تحقق ETag إلى ملفات `.part`، والملفات المكتملة لا تُنزَّل ثانية)، وتقدم لكل ملف وإجمالي، وفحص مساحة القرص مسبقًا، وتحقق SHA-256 لكل شِرد، وربط مسار لنقاط تفتيش موجودة، وإعادة محاولة، وحذف مع تأكيد. تُجلَب ملفات النموذج فقط (safetensors/json/txt/jinja/md/LICENSE) — يُرفض التنفيذيات والأرشيفات، وGET/HEAD فقط، ولا يُقرأ أو يُرسل أي توكن، والمثبّتات والإقلاع لا تنزّل الأوزان أبدًا.
- تكميم تلقائي واعٍ بالذاكرة يخطط من VRAM الحرة المقيسة ويفشل بأرقام دقيقة بدل نفاد ذاكرة صامت.

**مسار تثبيت GPU/CUDA مع تحقق صادق (0.7.2)**
- `scripts/install.bat` و`scripts/install.sh` يقبلان اختيارًا صريحًا `--cuda` / `--cpu` / `--with-model`؛ ولم يعد يُثبَّت بناء torch للأجهزة المركزية (CPU) على أجهزة NVIDIA.
- `scripts/check_torch.py` الجديد يجري تحققًا **حقيقيًا** بـ `torch.cuda.is_available()` بعد التثبيت — تثبيت CUDA الذي لا يرى torch فيه الكرت يفشل بالسبب الفعلي (بناء CPU مقابل درايفر مفقود/قديم) مع طريقة الإصلاح، بدل رسالة نجاح ملفقة. والتبديل بين البناءين يزيل البناء المتعارض أولًا (الإصدار المثبت: torch 2.6.0 من فهرس cu124 الرسمي).
- إصلاح تبعيات صورة Docker GPU: حزمة النموذج تحلّ مجموعة تبعيات transformers كاملة وتجري اختبار استيراد داخل الصورة.

**عقد الحدود غير المحدودة (0 = unlimited) (0.7.2)**
- كل حد من حدود التطبيق يدعم ويُشحن افتراضيًا بـ **0 = غير محدود**: توكنات الرد، ميزانية سجل المحادثة، أدوار أدوات الوكيل، المحادثات المتوازية، حصص اليوم للدردشة/الأدوات/النشر، عدد المشاريع، سعة مساحة العمل، وحجم الملف. القيم الموجبة تعيد تفعيل كل حماية؛ ومجموعة اختبارات مخصصة (`tests/test_unlimited_limits.py`) تثبّت العقد.

**جولات تصميم الواجهة (CSS فقط) ولقطات حقيقية**
- تحديث ثيم Graphite ثم جولة «Aurora Graphite» الأعمق: أسطح متعددة الطبقات مع ارتفاع عند المرور، حلقات تركيز مرئية، أزرار رئيسية متدرجة اللون، فقاعات محادثة غير متناظرة مع حركة دخول، خلفيات حوارات ضبابية، شريط تقدم لامع، أشرطة تمرير نحيفة، وأيقونة الموقع ووسوم وصفية — مع الحفاظ على كل مُحدد ومعرّف ونقطة توقف وسلوك (صفر تغيير في سلوك HTML/JS).
- خمس لقطات Playwright حقيقية من التطبيق العامل (مساحة العمل، مدير النموذج، حوار مشروع جديد، الحالة الفارغة، التخطيط الضيق) في `docs/screens/` ومضمّنة في README.

**تحصين العزل والمنفّذ والنشر**
- لوحة Terminal بملفات بيضاء ومخرجات صادقة؛ إلزام gVisor `runsc` في الإنتاج؛ إعادة حاويات اليتيم عند المهلات؛ احتواء مسارات النشر الثابت؛ سلسلة مهلات متماسكة بين العميل/المنفّذ/nginx؛ حدود عزل قابلة للضبط للمشغّل؛ وتثبيت حزم npm فقط عبر وكيل Verdaccio الداخلي (معطّل افتراضيًا).

**التوثيق وبوابات الجودة (إنجليزي + عربي)**
- بداية سريعة عربية (`START_HERE_AR.md`)؛ أدلة تثبيت Windows/Linux ودليل GPU ودليل CPU وتوثيق نشر النموذج وRUNBOOK؛ و`LICENSES.md` و`NOTICE` مع إسناد النموذج وإشعار عدم الانتماء.
- مجموعة اختبارات من 301 اختبارًا، وبوابة إصدار (`scripts/verify_all.sh`)، وتدقيق ما قبل الإصدار مع إلزام استبعاد الأوزان، وقائمة «لم يُختبر هنا» صادقة لكل ما لم تسمح به بيئة التطوير.

### ٥) حالة التحقق (بصدق)

بيئة التطوير: **لينكس، بدون كرت رسومية، بدون Docker، وبدون ويندوز.** كل نتيجة أدناه من تنفيذ حقيقي في هذه البيئة، وكل ما لم يستطع العمل هنا مذكور صراحة ولا يُفترض أبدًا. التفاصيل في `VALIDATION.md`.

| الفحص | النتيجة |
|---|---|
| مجموعة الاختبارات الكاملة | **ناجحة — 301 اختبارًا ناجحًا** |
| بوابة الإصدار (`scripts/verify_all.sh`) | **كلها ناجحة** — pytest، صياغة JavaScript، compileall، اتساق المستندات، تثبيت التبعيات، قواعد شجرة الإصدار، صياغة الصدف |
| اختبار E2E حي لمدير النموذج (خلفية حقيقية + Hugging Face Hub حقيقي) | **14/14 ناجح** — نقطة تفتيش Qwen حقيقية (صغيرة) نُزِّلت عبر مسار الإنتاج الفعلي: بيان ← HEAD ← استكمال HTTP Range (مطابقة بايت بايت) ← SHA-256 ← ربط `LOCAL_INFERENCE` تلقائيًا ← تحميل المحرك ← توليد حقيقي |
| اختبار E2E للوكيل عبر `/api/chat` الحقيقي وحلقة الأدوات | **7/7 ناجح** — إنشاء مشروع، كتابة ملفات، إصلاح خطأ مقصود والتحقق من الإصلاح على القرص |
| فحص الواجهة الحي (Playwright، تطبيق حقيقي) | ناجح — حوار النموذج يعرض المستودع `Qwen/Qwen2.5-Coder-14B-Instruct` والبيان 27.5 GiB / 15 ملفًا، ويرفض بصدق عندما تكون مساحة القرص غير كافية |
| اختبار الدخان للمشغّل (نسخة حية) | ناجح على الصحة/الإصدار و«مساحة العمل بلا تسجيل دخول» وإنشاء/حذف مشروع؛ خطوات العزل لم تُنفَّذ (لا Docker هنا) |
| `install.bat` على ويندوز حقيقي | **لم يُختبر** — لا ويندوز في هذه البيئة؛ 18 اختبارًا بنيويًا تثبّت دلالات CMD |
| تثبيت/تحميل GPU/CUDA حقيقي | **لم يُختبر** — لا كرت رسومية هنا (`check_torch.py --cuda` يقول بصدق `torch.cuda.is_available() = False`) |
| منفّذ Docker وgVisor وحاويات المعاينة الحية | **لم يُختبر** — لا Docker daemon هنا؛ منطق المنفّذ مثبت بأكثر من 20 اختبار وحدة |
| تنزيل 14B الكامل (27.5 GiB) | **لم يُنفَّذ** — يتجاوز قرص بيئة التطوير؛ مسار الإنتاج نفسه أُثبت بنقطة التفتيش الحقيقية الصغيرة أعلاه |

### ٦) التراخيص والإسناد

| المكوّن | الترخيص | صاحب الحقوق |
|---|---|---|
| كود تطبيق Oikentic | MIT (`LICENSE`) | مؤلف هذا المشروع |
| أوزان Qwen2.5-Coder-14B-Instruct | Apache-2.0 | Alibaba Cloud / فريق Qwen |
| تبعيات الطرف الثالث | تراخيصها الخاصة مرصودة في `LICENSES.md` | أصحابها |

لا يدّعي Oikentic أي ملكية على نموذج Qwen، ولا يعدّل أوزانه أبدًا، وهو **غير منتسب إلى Alibaba Group أو Alibaba Cloud أو فريق Qwen**. النموذج يُنزِّله المشغّل بطلبه الصريح تحت ترخيصه الخاص Apache-2.0.

### ٧) خطوتك التالية

- تشغيله على جهازك: [README ← "Run it on your own PC"](README.md#run-it-on-your-own-pc-local-hosting--no-docker-needed)
- البداية السريعة بالعربية: `START_HERE_AR.md`
- أدلة التثبيت وGPU وCPU: `docs/INSTALL_WINDOWS.md` و`docs/INSTALL_LINUX.md` و`docs/GPU_GUIDE.md` و`docs/CPU_GUIDE.md`
- أدلة الاختبار: `VALIDATION.md` · سجل التغييرات: `CHANGELOG.md` · التراخيص: `LICENSES.md` و`NOTICE`
