# Tracking Audit — Acme Corp (March 2026)

**Container:** GTM-XXXXXXX
**Audit date:** 2026-03-12
**Audited against:** CLIENT.md tracking spec (last updated February 2026)

---

## Summary

Acme Corp's tracking setup is mostly healthy with one urgent issue and two items worth addressing. The Meta Pixel is firing correctly on the purchase event, and Google Ads conversion tracking is clean. The main problem is a duplicate GA4 config tag that's inflating pageview counts. Server-side tagging via Stape is routing correctly for the purchase event but the add-to-cart event is only firing browser-side.

🔴 URGENT: 1 finding
🟡 WARNING: 2 findings
🟢 HEALTHY: 7 checks passed

---

## Findings

### 🔴 URGENT

#### Duplicate GA4 config tag inflating pageviews

**What:** Two GA4 configuration tags are active in the container: `GA4 Config — Main` (tag ID: 14) and `GA4 Config — Backup` (tag ID: 31). Both fire on the "All Pages" trigger and send to the same GA4 property (123456789). This means every pageview is being counted twice.

**Why it matters:** Double-counted pageviews inflate session data, deflate conversion rates, and make bounce rate unreliable. Any GA4 report filtered by sessions or pageviews is currently inaccurate. This also doubles the event volume sent to GA4, which could affect data retention limits on the free tier.

**Fix:** Remove tag ID 31 (`GA4 Config — Backup`). It appears to have been created during initial setup and never cleaned up. Keep tag ID 14 (`GA4 Config — Main`) which is the one referenced in other event tags' configuration settings. Apply this change in a new GTM workspace, verify pageview counts normalize over 24 hours, then publish.

---

### 🟡 WARNING

#### Add-to-cart event not routing through Stape server-side

**What:** The `add_to_cart` event fires via a browser-side GA4 event tag (tag ID: 19) and a browser-side Meta Pixel event. Neither routes through the Stape server container at `sgtm.acmecorp.example.com`. The `purchase` event, by contrast, correctly routes through Stape for both GA4 and Meta.

**Why it matters:** Browser-side tracking for add-to-cart is subject to ad blocker interference and ITP restrictions. The purchase event is routed server-side precisely to avoid this — the same logic applies to add-to-cart, especially since the add-to-cart audience is used for retargeting (14-day cart abandoners). Missing add-to-cart events means a smaller retargeting pool.

**Fix:** Add server-side routing for the `add_to_cart` event. This requires: (1) updating the browser-side GA4 and Meta tags to send via the Stape transport URL instead of directly, and (2) configuring corresponding server-side tags in the Stape container. Use the `tracking-setup` skill to generate a proposal for this change.

#### Consent mode not configured for California visitors

**What:** No consent management platform (CMP) tag was found in the container. The GA4 config tag has `consent_mode` set to `granted` by default for all regions. Acme Corp sells nationwide including California, where CCPA applies.

**Why it matters:** While CCPA requirements for ad tracking are less prescriptive than GDPR, California's privacy framework requires an opt-out mechanism for data sales. Running all tracking in `granted` mode without a CMP means there's no mechanism for California visitors to opt out of cross-site tracking used for retargeting audiences.

**Fix:** Implement a CMP that supports CCPA opt-out (CookieBot, OneTrust, or a lightweight custom solution). Configure the GTM consent mode to respect the CMP's signals. Priority: medium — this isn't an emergency, but should be addressed before the next compliance review. The `tracking-setup` skill can propose a consent mode configuration.

---

### 🟢 HEALTHY

The following checks passed:

- **Meta Pixel fires on purchase event.** Tag ID 8 fires on the "Purchase Confirmation Page" trigger. Pixel ID matches CLIENT.md (9876543210). Event volume in GA4 is non-zero for the last 7 days (83 purchase events).
- **Google Ads conversion tag fires on purchase event.** Tag ID 12 fires on the "Purchase Confirmation Page" trigger. Conversion label matches CLIENT.md (AW-1234567890/AbCdEf). Non-zero volume confirmed.
- **No duplicate conversion pixels.** Only one Meta Pixel instance and one Google Ads conversion tag for the purchase event. No double-counting risk for conversions.
- **Purchase event routes through Stape server-side.** Both the GA4 and Meta purchase event tags send via `sgtm.acmecorp.example.com`. Server container is receiving events (non-zero volume in last 7 days).
- **DataLayer variables are current.** All dataLayer variables referenced by tags use current naming conventions. No deprecated `dataLayer` push formats detected.
- **No tags firing on overly broad triggers for conversion events.** All conversion-specific tags fire on page-specific or event-specific triggers, not "All Pages."
- **GTM container version is published.** The live container matches the latest published version. No unpublished workspace changes pending.
