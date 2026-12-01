# تعليمات للبوتات — AGENTS.md

اقرأ هذا الملف أول ما تتصل بالمستودع. هذه قاعدة إلزامية من المالك، لا تتجاوزها.

## قاعدة GitHub أولاً (2026-12-01)

قاعدة إلزامية من المالك (2026-12-01): ممنوع تثبيت أو نشر أي وحدة أومكسيو على أي قالب أو سيرفر قبل ما يكون كودها نفسه مرفوع على GitHub. الوحدات العامة: alkuneemi/omxio90-addons (فرع مستقل + PR، الفرع الافتراضي night-20261114). وحدات العملاء الخاصة (sahab_* و cco_* و *BOXONLY*): المستودع الخاص المقفول alkuneemi/omxio-customer-modules فقط، مع حذف أي أسرار. ارفع بعد كل خطوة بناء. ممنوع الدمج أو force-push أو النشر بدون موافقة المالك.

Mandatory owner rule (2026-12-01): Do not install or deploy any Omxio module to any template or server until that exact code is on GitHub. Public modules: alkuneemi/omxio90-addons (feature branch + PR; default branch night-20261114). Customer-private modules (sahab_*, cco_*, *BOXONLY*): private repo alkuneemi/omxio-customer-modules only, with all secrets removed. Push after every build step. No merge, force-push, or deploy without the owner's approval.

### تفاصيل التنفيذ

- الوحدات العامة تُرفع إلى `alkuneemi/omxio90-addons` على فرع مستقل، ثم يُفتح طلب دمج (PR) إلى الفرع الافتراضي `night-20261114`.
- وحدات العملاء الخاصة (`sahab_*` و `cco_*` و `*BOXONLY*`) تُرفع فقط إلى المستودع الخاص المقفول `alkuneemi/omxio-customer-modules`، بعد حذف أي أسرار.
- ارفع بعد كل خطوة بناء. لا تدمج، لا تعمل force-push، ولا تنشر بدون موافقة المالك المباشرة.
- ثبّت خطاف `tools/git-hooks/pre-push` (أو عبر `tools/git-hooks/install-pre-push.sh`) قبل أي رفع.

---

# GoXIO (Omxio engine, based on graph-go)

## Agent skills

### Issue tracker

GitHub Issues at `guilherme-grimm/graph-go` via the `gh` CLI. See `docs/agents/issue-tracker.md`.

### Triage labels

Canonical defaults (`needs-triage`, `needs-info`, `ready-for-agent`, `ready-for-human`, `wontfix`). See `docs/agents/triage-labels.md`.

### Domain docs

Single-context — `CONTEXT.md` and `docs/adr/` at the repo root. See `docs/agents/domain.md`.
