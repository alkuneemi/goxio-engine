# Git hooks — أومكسيو

## pre-push

يرفض رفع مسارات `sahab_*` و `cco_*` و `*BOXONLY*` إلى أي مستودع غير
`alkuneemi/omxio-customer-modules`، ويطبع قاعدة المالك الإلزامية (2026-12-01).

```bash
# تثبيت على نسخة محلية
./tools/git-hooks/install-pre-push.sh --repo /path/to/clone

# على سيرفر ksa (يفحص /root و /data، ويتخطى kn-svc-* و Tabweeb)
./tools/git-hooks/install-pre-push.sh
./tools/git-hooks/install-pre-push.sh --dry-run
```

لا تدمج ولا تعمل force-push ولا تنشر بدون موافقة المالك.
