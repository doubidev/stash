# stash

**Stash (iOS)** config for **accessing mainland China services from overseas**.

This repository carries the Stash profile only. The Surge profile lives in
[`doubidev/surge`](https://github.com/doubidev/surge).

## Use it directly

```
https://doubidev.github.io/stash/stash-cn-return/config.yaml
```

Stash → Profiles → Add → import the URL or a local file. Then edit `proxies`
in `config.yaml` and follow the naming rules below.

### Mirrors

| Prefix | Note |
|---|---|
| `https://doubidev.github.io/stash/` | Default, served by GitHub Pages |
| `https://raw.githubusercontent.com/doubidev/stash/main/` | GitHub Raw |
| `https://cdn.jsdelivr.net/gh/doubidev/stash@main/` | jsDelivr CDN |

Landing page with one-click copy: <https://doubidev.github.io/stash/>

## Scenario

You are outside mainland China and need mainland services such as Taobao,
JD.com, 12306, WeChat and domestic banks, while everything else stays direct.

- Domestic streaming services (iQiyi / Tencent Video / Bilibili / NetEase
  Cloud Music) are **not** included — they need a dedicated unlock node.
- DNS strategy: Fake-IP for overseas domains, real-IP for domestic domains
  (`fake-ip-filter`), compatibility first.

## Naming rules

Policy groups select nodes by regex — a name that does not match means an
empty group:

| Group | Must contain | Example |
|---|---|---|
| China-bound | `CN-` / `China` / `Return` | `CN-Shanghai-01` |
| Overseas | `OV-` / `Overseas` / `HK` / `JP` / `SG` / `TW` | `OV-HK-01` |
| US | `US-` / `United States` / `USA` | `US-LA-01` |

## Files

| Path | Purpose |
|---|---|
| `stash-cn-return/config.yaml` | Complete Stash config |
| `stash-cn-return/README.md` | Design notes and troubleshooting |
| `stash-cn-return/override-cn-groups.stoverride` | Optional override to re-partition policy groups |
| `rules/*.txt` / `rules/lan-cidr.yaml` | Vendored rule sets served from Pages |
| `scripts/update-rules.sh` | Refresh rule sets / verify `SOURCES.lock` |
| `index.html` | Landing page |

## Rule sets

The rule sets are **vendored in this repo** under `rules/` and referenced by
`https://doubidev.github.io/stash/rules/<file>`.

| Rule set | Local file | Upstream |
|---|---|---|
| `cn-domain` | `rules/cn-domain.txt` | `Loyalsoldier/surge-rules` `direct.txt` |
| `cn-cidr` | `rules/cn-cidr.txt` | `17mon/china_ip_list` |
| `lan-cidr` | `rules/lan-cidr.yaml` | `Loyalsoldier/clash-rules` `lancidr.txt` |
| `apple-domain` | `rules/apple-domain.txt` | `Loyalsoldier/surge-rules` `apple.txt` |
| `advertising` | `rules/advertising.txt` | `Loyalsoldier/surge-rules` `reject.txt` |
| `muse-domain` | `rules/muse-domain.txt` | hand-maintained (Muse / Meta AI → `US`) |

`rules/SOURCES.lock` records the sha256 of every vendored file:

```bash
bash scripts/update-rules.sh            # show upstream diff (dry run)
bash scripts/update-rules.sh --apply    # overwrite rules/ and update the lock
bash scripts/update-rules.sh --check    # verify rules/ matches the lock (CI)
bash scripts/update-rules.sh --relock   # re-record hashes after editing a hand-maintained rule set
```

## CI

`.github/workflows/validate.yml` runs on every push and pull request:

- Stash `config.yaml` is valid YAML
- `rules/` matches `rules/SOURCES.lock`
- Every rule URL in the config resolves to a file in this repo
- No real node/subscription links are committed

## About nodes

All nodes under `proxies` are placeholder examples (`example.com`); no real
subscription data is included. Fill in your own nodes, and never commit
subscription links.
