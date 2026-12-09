# PATCH_SYSTEM.md — index of findings (§1–§39)

The reverse-engineering findings used to live in this one 135 KB file; since 2026-12-07 they are split by
topic into `docs/*.md`. This file is only the router: a `§N` reference anywhere in the repo points at a
section number below, and the table says which file holds it. Nothing here is a finding.

## § → file

| § | heading | file |
| --- | --- | --- |
| §1 | What the folder actually is | [docs/patch-layer-anatomy.md#1-what-the-folder-actually-is] |
| §2 | Mount order and who wins | [docs/patch-layer-anatomy.md#2-mount-order-and-who-wins] |
| §3 | Integrity, tampering, and re-download behaviour | [docs/patch-layer-anatomy.md#3-integrity-tampering-and-re-download-behaviour] |
| §4 | Where the balance lives (this is the decisive fact) | [docs/patch-layer-anatomy.md#4-where-the-balance-lives-this-is-the-decisive-fact] |
| §5 | Artifacts in this directory | [docs/workspace-and-saves.md#5-artifacts-in-this-directory] |
| §6 | Mod pipeline (recommended: patch the patch) | [docs/pipeline-runbook.md#6-mod-pipeline-recommended-patch-the-patch] |
| §7 | Balance map (v0.2.3, for the nerf work) | [docs/balance-map.md#7-balance-map-v023-for-the-nerf-work] |
| §8 | Version control of this work | [docs/workspace-and-saves.md#8-version-control-of-this-work] |
| §9 | Mod v1 — installed 2026-11-19 (built pack sha `954f68c592f08da0…`) | [docs/mod-designs-v1-v13.md#9-mod-v1--installed-2026-11-19-built-pack-sha-954f68c592f08da0] |
| §10 | What happens when the developer ships an update | [docs/pipeline-runbook.md#10-what-happens-when-the-developer-ships-an-update] |
| §11 | Mod v2 — adventure/hell "Mechanics" cap + in-game proof (installed 2026-11-19) | [docs/mod-designs-v1-v13.md#11-mod-v2--adventurehell-mechanics-cap--in-game-proof-installed-2026-11-19] |
| v3 | v3 (same session): probes that also measure the effect | [docs/mod-designs-v1-v13.md#v3-same-session-probes-that-also-measure-the-effect] |
| §12 | Mod v4 — level-up rarity (installed, pack sha `3fa02c7bff41e017…`) | [docs/mod-designs-v1-v13.md#12-mod-v4--level-up-rarity-installed-pack-sha-3fa02c7bff41e017] |
| §13 | Mod v5 — Tower wheel rebalanced (installed, pack sha `c2900c95fb773704…`) | [docs/mod-designs-v1-v13.md#13-mod-v5--tower-wheel-rebalanced-installed-pack-sha-c2900c95fb773704] |
| §14 | Update 0.2.3 -> 0.2.4, as executed (2026-11-20) — §10 recipe is now PROVEN | [docs/official-updates-0.2.x.md#14-update-023---024-as-executed-2026-11-20--10-recipe-is-now-proven] |
| §14.1 | Mod v6 = v5 + `MOD_XP_MULT = 1.5` (installed, pack sha `bfc81d3a3dcaf9d0…`) | [docs/official-updates-0.2.x.md#141-mod-v6--v5--mod_xp_mult--15-installed-pack-sha-bfc81d3a3dcaf9d0] |
| §15 | Mod v8 — Star Potential (installed, pack sha see `./play.sh --status`) | [docs/mod-designs-v1-v13.md#15-mod-v8--star-potential-installed-pack-sha-see-playsh---status] |
| §16 | Mod v9 — Nakurusa refining and grading (installed, pack sha `d5979566200f1321…`) | [docs/mod-designs-v1-v13.md#16-mod-v9--nakurusa-refining-and-grading-installed-pack-sha-d5979566200f1321] |
| §17 | Mod v10 — the +7 % all-stats line (installed, pack sha `24b725993bc28142…`) | [docs/mod-designs-v1-v13.md#17-mod-v10--the-7--all-stats-line-installed-pack-sha-24b725993bc28142] |
| §18 | Mod v11 — altar odds (built, pack sha `f1fc44fa1aedba9b…`) | [docs/mod-designs-v1-v13.md#18-mod-v11--altar-odds-built-pack-sha-f1fc44fa1aedba9b] |
| §19 | Update 0.2.4 -> 0.2.7, as executed (2026-11-21) — second live run of the §10/§14 recipe | [docs/official-updates-0.2.x.md#19-update-024---027-as-executed-2026-11-21--second-live-run-of-the-1014-recipe] |
| §19.1 | The one conflict, and what it says about the mod | [docs/official-updates-0.2.x.md#191-the-one-conflict-and-what-it-says-about-the-mod] |
| §19.2 | `orig/patch_0.2.5.pck` is not a pack — packs travel encrypted | [docs/official-updates-0.2.x.md#192-origpatch_025pck-is-not-a-pack--packs-travel-encrypted] |
| §19.3 | New in 0.2.7 (for future balance work) | [docs/official-updates-0.2.x.md#193-new-in-027-for-future-balance-work] |
| §20 | The update pipeline, scripted (2026-11-21) | [docs/pipeline-runbook.md#20-the-update-pipeline-scripted-2026-11-21] |
| §21 | Mod v13 — cosmetic gacha odds + softer yggdrasil (built, pack sha `66349701ea251c9e…`) | [docs/mod-designs-v1-v13.md#21-mod-v13--cosmetic-gacha-odds--softer-yggdrasil-built-pack-sha-66349701ea251c9e] |
| §22 | Update 0.2.7 -> 0.2.12: the layer model changed (2026-11-25) — pipeline rework + mod v16 | [docs/official-updates-0.2.x.md#22-update-027---0212-the-layer-model-changed-2026-11-25--pipeline-rework--mod-v16] |
| §22.1 | What the update actually is | [docs/official-updates-0.2.x.md#221-what-the-update-actually-is] |
| §22.2 | `updater.gd` (0.2.12) — the parts that decide our mod's lifetime | [docs/official-updates-0.2.x.md#222-updatergd-0212--the-parts-that-decide-our-mods-lifetime] |
| §22.3 | The pipeline rework (commits `1bce631`, `82e1a02`, + the review fixes in this commit) | [docs/official-updates-0.2.x.md#223-the-pipeline-rework-commits-1bce631-82e1a02--the-review-fixes-in-this-commit] |
| §22.4 | The 0.2.12 migration as executed (mod **v16**, pack `55ab9e01a28f29c0…`, not installed) | [docs/official-updates-0.2.x.md#224-the-0212-migration-as-executed-mod-v16-pack-55ab9e01a28f29c0-not-installed] |
| §22.5 | Playbook for the next update (replaces the §10/§14/§19 prose where they differ) | [docs/official-updates-0.2.x.md#225-playbook-for-the-next-update-replaces-the-101419-prose-where-they-differ] |
| §23 | Mod v17 — MVP cards only (installed, pack sha `77100149e20fbc9f…`) | [docs/mod-designs-v17-v20.md#23-mod-v17--mvp-cards-only-installed-pack-sha-77100149e20fbc9f] |
| §24 | Mod v18 — Satan Morroc spawn chance (built, pack sha `e76c6c75432c6870…`, not installed) | [docs/mod-designs-v17-v20.md#24-mod-v18--satan-morroc-spawn-chance-built-pack-sha-e76c6c75432c6870-not-installed] |
| §25 | Mod v19 — level-up rarity: the luck ramp replaces the luck shift (built, pack sha `f3968144486ad448…`, not installed) | [docs/mod-designs-v17-v20.md#25-mod-v19--level-up-rarity-the-luck-ramp-replaces-the-luck-shift-built-pack-sha-f3968144486ad448-not-installed] |
| §26 | Mod v20 — power drops: Bubble Gum + Berserk Potion only (built, pack sha `e92d36207f20de85…`, not installed) | [docs/mod-designs-v17-v20.md#26-mod-v20--power-drops-bubble-gum--berserk-potion-only-built-pack-sha-e92d36207f20de85-not-installed] |
| §27 | Update 0.2.12 -> 0.3.0 (2026-12-05): the patch pack grew fat, the altars moved into a Temple | [docs/official-updates-0.3.x.md#27-update-0212---030-2026-12-05-the-patch-pack-grew-fat-the-altars-moved-into-a-temple] |
| §27.1 | The three conflicts | [docs/official-updates-0.3.x.md#271-the-three-conflicts] |
| §27.2 | Verified: the shipped logic our knobs ride is still the shipped logic | [docs/official-updates-0.3.x.md#272-verified-the-shipped-logic-our-knobs-ride-is-still-the-shipped-logic] |
| §27.3 | Altar odds under the new Temple (numbers moved, direction did not) | [docs/official-updates-0.3.x.md#273-altar-odds-under-the-new-temple-numbers-moved-direction-did-not] |
| §27.4 | mod v21 = v20 ported to 0.3.0 (built, NOT installed) | [docs/official-updates-0.3.x.md#274-mod-v21--v20-ported-to-030-built-not-installed] |
| §28 | mod v22 — Sword Wings unbound, feathers that follow the class, wings sellable (built `6d29644d70a31438…`) | [docs/mod-designs-v22-sword-wings.md#28-mod-v22--sword-wings-unbound-feathers-that-follow-the-class-wings-sellable-built-6d29644d70a31438] |
| §28.1 | The four knobs (`game_data.gd`, just above `WING_REFINE_MAX`) and what each touches | [docs/mod-designs-v22-sword-wings.md#281-the-four-knobs-game_datagd-just-above-wing_refine_max-and-what-each-touches] |
| §28.2 | The accounting invariant, and how it is proved | [docs/mod-designs-v22-sword-wings.md#282-the-accounting-invariant-and-how-it-is-proved] |
| §29 | Update 0.3.0 → 0.3.4 (2026-12-07): the fat patch folded back into a bridge, and mod v23 is a delta port | [docs/official-updates-0.3.x.md#29-update-030--034-2026-12-07-the-fat-patch-folded-back-into-a-bridge-and-mod-v23-is-a-delta-port] |
| §29.1 | The layer the game mounts now | [docs/official-updates-0.3.x.md#291-the-layer-the-game-mounts-now] |
| §29.2 | The port: 13 of 15 patched scripts moved, 2 conflicts | [docs/official-updates-0.3.x.md#292-the-port-13-of-15-patched-scripts-moved-2-conflicts] |
| §29.3 | How the port was proved | [docs/official-updates-0.3.x.md#293-how-the-port-was-proved] |
| §29.4 | New shipped content the knobs do not reach (candidates, not bugs) | [docs/official-updates-0.3.x.md#294-new-shipped-content-the-knobs-do-not-reach-candidates-not-bugs] |
| §29.5 | Same day: 0.3.4 → **0.3.4.1** (hotfix delta) and mod v24 (`498561a08e2836ec…`) | [docs/official-updates-0.3.x.md#295-same-day-034--0341-hotfix-delta-and-mod-v24-498561a08e2836ec] |
| §30 | mod v25 — horde card pickups: the merge pile is the amplifier, the save write is the cost (built `9b1ae93a706f5b57…`, not installed) | [docs/mod-designs-v25-v26-performance.md#30-mod-v25--horde-card-pickups-the-merge-pile-is-the-amplifier-the-save-write-is-the-cost-built-9b1ae93a706f5b57-not-installed] |
| §30.1 | The load, measured from the player's own run | [docs/mod-designs-v25-v26-performance.md#301-the-load-measured-from-the-players-own-run] |
| §30.2 | What one copy used to cost | [docs/mod-designs-v25-v26-performance.md#302-what-one-copy-used-to-cost] |
| §30.3 | What the merge does, and why loosening it would have made it worse | [docs/mod-designs-v25-v26-performance.md#303-what-the-merge-does-and-why-loosening-it-would-have-made-it-worse] |
| §30.4 | The fix | [docs/mod-designs-v25-v26-performance.md#304-the-fix] |
| §30.5 | Verification — a tap, not a flag: the developer's `*-test` suite cannot run on our layer | [docs/mod-designs-v25-v26-performance.md#305-verification--a-tap-not-a-flag-the-developers--test-suite-cannot-run-on-our-layer] |
| §30.6 | Knobs, gates, caveats | [docs/mod-designs-v25-v26-performance.md#306-knobs-gates-caveats] |
| §31 | Where user:// lives, the rename-vs-symlink hazard, and the save backup (2026-12-08) | [docs/workspace-and-saves.md#31-where-user-lives-the-rename-vs-symlink-hazard-and-the-save-backup-2026-12-08] |
| §31.1 | Why you may not symlink a save file — three `rename()`s eat the link | [docs/workspace-and-saves.md#311-why-you-may-not-symlink-a-save-file--three-renames-eat-the-link] |
| §31.2 | The layout in use | [docs/workspace-and-saves.md#312-the-layout-in-use] |
| §31.3 | The backup: before the launch, not after | [docs/workspace-and-saves.md#313-the-backup-before-the-launch-not-after] |
| §32 | mod v26 — drop-marker glow: a cap, two knobs, zero rewritten lines (built `f5e27bdfa399df37…`, not installed) | [docs/mod-designs-v25-v26-performance.md#32-mod-v26--drop-marker-glow-a-cap-two-knobs-zero-rewritten-lines-built-f5e27bdfa399df37-not-installed] |
| §33 | mod v27 — death cosmetics: the corpse is nobody's business, so let it go (built `2663a435e47e73ae…`, not installed) | [docs/mod-designs-v27-death-cosmetics.md#33-mod-v27--instant-vanish-on-kill-built-2663a435e47e73ae-not-installed] |
| §34 | mod v28 — the Kafra walk: one whitelist, four cards, zero rewritten lines (built `ec19f182a6245ca1…`, not installed) | [docs/mod-designs-v28-kafra-walk.md#34-mod-v28--a-fixed-four-card-kafra-offer-built-ec19f182a6245ca1-not-installed] |
| §34.1 | What ships: cadence, pool, and how many cards | [docs/mod-designs-v28-kafra-walk.md#341-what-ships-cadence-pool-and-how-many-cards] |
| §34.2 | The knob | [docs/mod-designs-v28-kafra-walk.md#342-the-knob] |
| §34.3 | The three that go, and what does *not* go with them | [docs/mod-designs-v28-kafra-walk.md#343-the-three-that-go-and-what-does-not-go-with-them] |
| §34.4 | Deliberately not touched | [docs/mod-designs-v28-kafra-walk.md#344-deliberately-not-touched] |
| §34.5 | Verification | [docs/mod-designs-v28-kafra-walk.md#345-verification] |
| §35 | mod v29 — the wave's Kyrie shield gets a duration knob, defaulted to one frame (built `ba22e63652a3da36…`, not installed) | [docs/mod-designs-v29-tide-unstick.md#35-mod-v29--the-waves-kyrie-shield-gets-a-duration-knob-defaulted-to-one-frame-built-ba22e63652a3da36-not-installed] |
| §35.1 | What the Tide ships: an infinite damage pool, released only by the march | [docs/mod-designs-v29-tide-unstick.md#351-what-the-tide-ships-an-infinite-damage-pool-released-only-by-the-march] |
| §35.2 | The fault: two `return`s sit above the release, and one CC cycle is longer than the crossing | [docs/mod-designs-v29-tide-unstick.md#352-the-fault-two-returns-sit-above-the-release-and-one-cc-cycle-is-longer-than-the-crossing] |
| §35.3 | Why the colour reads brown/pink-brown, and never the Furia red | [docs/mod-designs-v29-tide-unstick.md#353-why-the-colour-reads-brownpink-brown-and-never-the-furia-red] |
| §35.4 | The fix — two consts, two insertions, zero rewritten lines | [docs/mod-designs-v29-tide-unstick.md#354-the-fix--two-consts-two-insertions-zero-rewritten-lines] |
| §35.5 | Deliberately not touched | [docs/mod-designs-v29-tide-unstick.md#355-deliberately-not-touched] |
| §35.6 | Verification | [docs/mod-designs-v29-tide-unstick.md#356-verification] |
| §36 | mod v30 — a shooter stands on its hold line until you dodge (built `7aeed0798a9aae36…`, not installed) | [docs/mod-designs-v30-ranged-standoff.md#36-mod-v30--a-shooter-stands-on-its-hold-line-until-you-dodge-built-7aeed0798a9aae36-not-installed] |
| §36.1 | The stand-off: `move = Vector3.ZERO` on the hold line | [docs/mod-designs-v30-ranged-standoff.md#361-the-stand-off-move--vector3zero-on-the-hold-line] |
| §36.2 | The colour: brown is a *young* mob, red is an *old* one | [docs/mod-designs-v30-ranged-standoff.md#362-the-colour-brown-is-a-young-mob-red-is-an-old-one--nothing-to-do-with-the-ring] |
| §36.3 | The knob — one bool, one inserted branch, zero rewritten lines | [docs/mod-designs-v30-ranged-standoff.md#363-the-knob--one-bool-one-inserted-branch-zero-rewritten-lines] |
| §36.4 | Verification | [docs/mod-designs-v30-ranged-standoff.md#364-verification] |
| §37 | mod v31 — branches twice as often, so the melee bodies have something to hit (built `b2d2bc6fd87f4289…`, not installed) | [docs/mod-designs-v31-branch-rate.md#37-mod-v31--branches-twice-as-often-so-the-melee-bodies-have-something-to-hit] |
| §37.1 | What ships: three roll sites, one `elif` chain, and a fuse that dilutes them | [docs/mod-designs-v31-branch-rate.md#371-what-ships-three-roll-sites-one-elif-chain-and-a-fuse-that-dilutes-them] |
| §37.2 | The knob — two consts, three rewritten lines, one probe | [docs/mod-designs-v31-branch-rate.md#372-the-knob--two-consts-three-rewritten-lines-one-probe] |
| §37.3 | Why the two knobs cost different things | [docs/mod-designs-v31-branch-rate.md#373-why-the-two-knobs-cost-different-things] |
| §37.4 | Deliberately not touched | [docs/mod-designs-v31-branch-rate.md#374-deliberately-not-touched] |
| §37.5 | Verification | [docs/mod-designs-v31-branch-rate.md#375-verification] |
| §38 | mod v32 — ×4 on the base legendary rate, ×4 on the Unique rate, and the 0.3.0 gate that ate a third of them (installed `b354ca450df12af9…`) | [docs/mod-designs-v32-legend-unique-rate.md#38-mod-v32--the-base-legendary-rate--4-the-unique-rate--4-and-the-030-set-gate-that-ate-a-third-of-them-built--installed-b354ca450df12af9] |
| §38.1 | What the developer did *not* change: the rate consts | [docs/mod-designs-v32-legend-unique-rate.md#381-what-the-developer-did-not-change-the-rate-consts] |
| §38.2 | The shipped nerf: the set-gate in `roll_item()` (0.3.0) — **−32 %** of legendary drops | [docs/mod-designs-v32-legend-unique-rate.md#382-the-shipped-nerf-the-set-gate-in-roll_item-030] |
| §38.3 | The player's own diagnosis, checked: the Loki stack, not the Loki value | [docs/mod-designs-v32-legend-unique-rate.md#383-the-players-own-diagnosis-checked-the-loki-stack-not-the-loki-value] |
| §38.4 | The knob: two consts, five rewritten lines, zero call sites | [docs/mod-designs-v32-legend-unique-rate.md#384-the-knob-two-consts-five-rewritten-lines-zero-call-sites] |
| §38.5 | Why uniques are the right second knob: the coin arithmetic (3 coins each, Altair lv5 = 3000) | [docs/mod-designs-v32-legend-unique-rate.md#385-why-uniques-are-the-right-second-knob-the-coin-arithmetic] |
| §38.6 | Deliberately not touched | [docs/mod-designs-v32-legend-unique-rate.md#386-deliberately-not-touched] |
| §38.7 | Verification | [docs/mod-designs-v32-legend-unique-rate.md#387-verification] |
| §38.8 | Where the ×4 does and does not reach — read before the next retune | [docs/mod-designs-v32-legend-unique-rate.md#388-where-the-4-does-and-does-not-reach--for-the-next-retune] |
| §39 | mod v33 — the altar ring 25-30 tiles → 7-10 tiles (built + installed `83fae819950bb7a5…`) | [docs/mod-designs-v33-altar-distance.md#39-mod-v33--the-altar-ring-25-30-tiles--7-10-tiles-built--installed-83fae819950bb7a5] |
| §39.1 | The shipped distance in units the player actually feels | [docs/mod-designs-v33-altar-distance.md#381-the-shipped-distance-in-units-the-player-actually-feels] |
| §39.2 | Why "very close" does not mean "on me": the channel maths | [docs/mod-designs-v33-altar-distance.md#382-why-very-close-does-not-mean-on-me-the-channel-maths] |
| §39.3 | The knob — three consts, two rewritten lines, one new function | [docs/mod-designs-v33-altar-distance.md#383-the-knob--three-consts-two-rewritten-lines-one-new-function] |
| §39.4 | Measured, not guessed: the shipped search replayed on the real stage grids | [docs/mod-designs-v33-altar-distance.md#384-measured-not-guessed-the-shipped-search-replayed-on-the-real-stage-grids] |
| §39.5 | Deliberately not touched | [docs/mod-designs-v33-altar-distance.md#385-deliberately-not-touched] |
| §39.6 | Verification | [docs/mod-designs-v33-altar-distance.md#386-verification] |

## Where a new finding goes

House rule: a new finding gets a new `§`, the next free number, in the file below; never renumber. Then add
the `§` row here.

| kind of finding | file |
| --- | --- |
| durable fact about the shipped layer (packs, mount order, updater, formats) | docs/patch-layer-anatomy.md |
| our tooling / runbook behaviour (build.sh, update.sh, mod_apply.sh, play.sh) | docs/pipeline-runbook.md |
| a knob lookup ("what scales X") | docs/balance-map.md |
| our workspace, git, save location | docs/workspace-and-saves.md |
| an analysis of one of our mod versions | docs/mod-designs-vXX-...md (next number -> a new file) |
| what the developer shipped and how the port went | docs/official-updates-<branch>.md (0.3.x now) |

## Threading notes (the traps when reading one file alone)

- Superseded: §12 by §25 (mod v19 replaces the luck shift); §20 partly by §22.3; the headline of §27
  ("a patch is a full content drop") by §29.1; §10/§14/§19 prose by §22.5 where they differ.
- Mod stack chain (what is inside what): v5→v6 (§13,§14.1) · v13 (§21) · v15→v16 (§22.4) · v16→v17 (§23)
  · v17→v18 (§24) · v18→v19 (§25) · v19→v20 (§26) · v20→v21 (§27.4) · v21→v22 (§28) · v22→v23→v24 (§29.2,
  §29.5) · v24→v25 (§30) · v25→v26 (§32) · v26→v27 (§33) · v27→v28 (§34) · v28→v29 (§35) · v29→v30 (§36)
  · v30→v31 (§37) · v31→v32 (§38) · v32→v33 (§39).
  Play-test debt follows that chain.
- Cross-file `§` pointers that a reader will need: §17→§14.1, §18→§14.1, §21→§18, §25→§12 (x4), §26→§18
  and §26→§11, §23→§21/§22, §29.1→§27, §29.4→§27.3, §30.2/§30.4→§23, §31→§30, §31.3→§30, §32→§30,
  §34.2→§32 (the zero-rewritten-lines shape), §35.4→§32/§33/§34 (the same toggle shape, and the line-number
  convention §33 introduced), §38.4→§25 (the MOD_REFINE_MULT rule: scale where the UI can still read it),
  §19.2→§3, §6→§3, §9→§5, §10→§5, §39.3→§34.2 (the same shape: a const next to the one it replaces, the read
  site re-pointed at it).
- Known bad reference, left as-is in the source text: §27's "the patch pack grew fat" paragraph cites `(§21)`
  for the claim actually made in §22.1 (mis-numbered before the split; `§21` is mod v13 gacha odds).
