# Spec review: Fishing web — câu cá online nhiều người, giống thật

- **Slug:** `fishing-web`
- **Template:** v2
- **Profile:** full
- **Round:** `5`
- **Date:** `2026-12-05`
- **Reviewers run:** round 4: `wf:design-reviewer`, `wf:requirements-reviewer` (after UI amendment Q70–Q74)
- **Lint:** `spec-lint: ok (spec, design)`

## Reviewed artifacts

| Artifact | Content sha256 |
|----------|----------------|
| artifacts/specs/fishing-web.md | `efd85731e5a795e0b51f5538a11f61573aa4cf4e4a915521880fdd14d7b688cf` |
| artifacts/designs/fishing-web.md | `d84081534526f2d7fb7f1f10803215828d95911ad0c2617e4b32705881591596` |

## Findings

| ID | Severity | Rule | Location | Finding | Evidence | Suggested fix | Status |
|----|----------|------|----------|---------|----------|---------------|--------|
| R1 | major | RQ-AMB | `specs/fishing-web.md:224` | "Hồ" means two things: the single lake map (Q12) and a room ("Hồ #1 — 5/8"). FR15/BR13 say room, but the user said "cả hồ" (Q14, Q25). | Q12, Q14, Q25 | Pick canonical terms, add to GLOSSARY, restate FR15/BR13 with confirmed scope. | fixed |
| R2 | major | RQ-TRACE | `specs/fishing-web.md:339` | "Tổng xu" leaderboard defined as current balance; could mean lifetime earned. Q15 says update "khi câu được cá". | Q15 | Ask meaning; add AC for refresh. | fixed |
| R3 | major | RQ-TRACE | `specs/fishing-web.md:59` | FR15, FR21, FR23 demoted to Should without user signal. | Q14, Q15, Q25, Q27 | Confirm priorities or make Must. | fixed |
| R4 | major | RQ-VER | `specs/fishing-web.md:331` | Bait rare-chance effect and rod reel-speed effect have no FR/AC; G3 unverifiable. | Q13 | Add FR text and statistical ACs. | fixed |
| R5 | major | RQ-COMP | `specs/fishing-web.md:413` | State model lacks disconnect transitions for Charging, Waiting, Bite. | spec UC7, BR10 | Add rows with bait outcome. | fixed |
| R6 | major | RQ-TRACE | `specs/fishing-web.md:326` | Rules not put to the user: BR1 character set + case-insensitive uniqueness, BR7 round down, BR9 tie/empty rooms, BR14 one row/tie, BR5 line survives. | Q10, Q15, Q17, Q24 | Confirm with user. | fixed |
| R7 | major | RQ-TRACE | `specs/fishing-web.md:493` | Invented thresholds: NFR3, NFR6, NFR8, NFR10, 1280×720, G1 30 s (no metric). | Q16 | Confirm with user; add metric for G1. | fixed |
| R8 | major | RQ-COMP | `specs/fishing-web.md:434` | Session replacement: seat and fight fate undefined. | spec FR25, state diagram | Add rows and AC. | fixed |
| R9 | major | RQ-CONS | `specs/fishing-web.md:466` | SCR3 HUD lacks shop/leaderboard/mute controls and FR20/21/28; no error state. | Q30 | Add controls, FRs, error state. | fixed |
| R10 | major | RQ-EDGE | `specs/fishing-web.md:352` | No AC for selling another player's fish or forged shop action during Waiting/Fighting. | Q21 | Add negative ACs. | fixed |
| R11 | major | RQ-EDGE | `specs/fishing-web.md:522` | No AC for DB down; landed fish fate when DB down vs Q29; EC10/EC12 map to wrong ACs. | Q29 | Add AC, state outcome, fix mappings. | fixed |
| R12 | major | RQ-AMB | `GLOSSARY.md:51` | Project glossary empty though SPEC relies on domain terms. | GLOSSARY.md | Add definitions. | fixed |
| R13 | major | RQ-AMB | `specs/fishing-web.md:418` | Leaving Waiting unclear: no reel-in input distinct from strike; timeout auto vs manual conflict. | spec UC3 3a, state table | Name input; define timeout. | fixed |
| R14 | minor | RQ-EDGE | `specs/fishing-web.md:248` | Missing name boundary ACs (17 chars, 3 chars, bad chars). | BR1 | Add ACs. | fixed |
| R15 | minor | RQ-CONS | `specs/fishing-web.md:221` | Basket 20 hard-coded vs configurable; profanity list not in FR24. | FR24 | Say default 20; add list. | fixed |
| R16 | minor | RQ-TRACE | `specs/fishing-web.md:220` | Q21 client-side prediction not carried. | Q21 | Carry as constraint. | fixed |
| R17 | minor | RQ-NFR | `specs/fishing-web.md:488` | NFR1 reference machine undefined. | NFR1 | Fix minimum hardware. | fixed |
| R18 | minor | RQ-COMP | `specs/fishing-web.md:357` | Visitor denials lack ACs; leaderboard auth unspecified. | Roles table | Add ACs or state public. | fixed |
| R19 | major | DS-SEC | `designs/fishing-web.md:407` | Names not Unicode-normalized: NFC vs NFD "Cá" bypass case-insensitive uniqueness and miscount length; `lower()` depends on DB locale for "Đ". | SPEC BR1, AC-FR1.2, AC-FR2.5 | NFC before validate/store, count code points, ICU locale, collide test. | fixed |
| R20 | major | DS-FAIL | `designs/fishing-web.md:468` | Socket auth has no DB-failure path; a DB error mapped to UNAUTHORIZED makes clients delete tokens and lose accounts. | SPEC G2, EC9, AC-FR3.2 | `authenticate()` throws on DB error; `SERVER_ERROR` keeps token; test. | fixed |
| R21 | major | DS-CONTRACT | `designs/fishing-web.md:251` | `fish:reel` sent every tick (20/s) collides with the 20 msg/s socket limit. | SPEC FR10, NFR2, NFR6 | Edge-triggered `fish:reel`; fix UC3 diagram. | fixed |
| R22 | major | DS-CONC | `designs/fishing-web.md:554` | `landFish` retry has no idempotency key → late COMMIT + retry stores a duplicate fish; Saving vs disconnect/replace/AFK undefined; UC3 alt wrong. | SPEC BR15, BR18, AC-FR12.4/12.5 | Room-generated `catchId`, `ON CONFLICT DO NOTHING`; Saving survives disconnect/replace, AFK waits; fix diagram. | fixed |
| R23 | major | DS-CONC | `designs/fishing-web.md:234` | Room guards need player data (gear, bait, basket) but source/freshness undefined; `landFish` at capacity undefined. | SPEC BR3, BR16, AC-FR12.2, AC-FR17.1 | `PlayerState` snapshot updated by EconomyService after commit; `landFish` always accepts. | fixed |
| R24 | major | DS-COV | `designs/fishing-web.md:82` | Diacritic-stripped substring profanity match masks normal Vietnamese ("lon bia", "du lịch", "các bạn"). | SPEC BR1, BR12, AC-FR14.4 | Whole-word, NFC, keep diacritics; tests (Q40). | fixed |
| R25 | major | DS-SEC | `designs/fishing-web.md:443` | 5 creations/min/IP shares one key behind Docker port publishing → 6th LAN newcomer gets 429, breaks G1. | SPEC G1, NFR6, AC-FR26.2 | Drop IP limit for LAN MVP (Q39); SPEC NFR6 amended; LAN checklist. Reopened in confirmation pass (UC1 diagram still showed the IP limit); diagram fixed. | fixed |
| R26 | minor | DS-CONC | `designs/fishing-web.md:77` | Room with only Held seats could be deleted; Held seats not counted in x/8. | SPEC BR9, BR10, AC-FR22.1 | Held seats count and keep room; unit test. | fixed |
| R27 | minor | DS-SEC | `designs/fishing-web.md:567` | Permission "Guest cannot create player" not enforced. | SPEC Roles & permissions | `409 ALREADY_REGISTERED` with valid token (Q41). | fixed |
| R28 | minor | DS-SEC | `designs/fishing-web.md:572` | CSP `connect-src 'self' ws:` allows any ws host. | DESIGN l.572 | `connect-src 'self'`. | fixed |
| R29 | minor | DS-OBS | `designs/fishing-web.md:586` | No thresholds/alerts for DB errors, save failures, auth failures, slow ticks. | SPEC NFR4 | Counters in 30 s summary, warn when > 0, F3 overlay. | fixed |
| R30 | major | RQ-EDGE | `specs/fishing-web.md:83` | Resume with token while DB down unspecified; UC1 1b could delete the token on a DB error. | Q9, Q20, G2, EC10 | UC1 1c keeps token; AC-FR3.4. | fixed |
| R31 | major | RQ-COMP | `specs/fishing-web.md:510` | "Rời phòng" has no FR/AC; fight/bait/Saving outcome and seat release undefined. | SCR3, state l.477/486 | FR33 + AC-FR33.1–33.4 (Q43). | fixed |
| R32 | major | RQ-COMP | `specs/fishing-web.md:463` | Saving has no disconnect / replaced / AFK / leave transitions; could drop a landed fish. | Q29, Q37, BR18 | Saving rows + AC-FR12.6. | fixed |
| R33 | major | RQ-AMB | `specs/fishing-web.md:368` | Bait selection not locked outside Idle; switching bait while Waiting is ambiguous/exploitable. | FR17, FR18, FR31, BR16 | BR16 + BR6 bait locked at cast; AC-FR17.4 (Q44). | fixed |
| R34 | major | RQ-VER | `specs/fishing-web.md:338` | FR27 shop (and SCR5) keyboard path has no AC. | Q32, FR27 | AC-FR27.4, AC-FR27.5. | fixed |
| R35 | major | RQ-CONS | `specs/fishing-web.md:240` | FR31 does not require premium > normal; AC compares premium vs basic only. | Q13, Q24, BR6 | Strict basic < normal < premium; AC-FR31.3 (Q45). | fixed |
| R36 | minor | RQ-TRACE | `specs/fishing-web.md:119` | "Thu dây" and auto reel-in have no Q-id and no FR; ACs attached to FR9. | AC-FR9.4/9.5 | FR34 (Q46); ACs moved to AC-FR34.1–34.3. | fixed |
| R37 | minor | RQ-TRACE | `specs/fishing-web.md:353` | Q40 match rule and Q41 409 not in SPEC BR/AC. | Q40, Q41 | BR1/BR12 text; AC-FR14.6, AC-FR1.5. | fixed |
| R38 | minor | RQ-COMP | `specs/fishing-web.md:366` | No field for lifetime-coins tie-break "ai đạt trước". | BR14, Data | `lifetime_reached_at`. | fixed |
| R39 | minor | RQ-AMB | `specs/fishing-web.md:361` | BR9 silent on Held seats for x/8 and deletion. | BR9, BR10, FR22 | BR9 sentence. | fixed |
| R40 | minor | RQ-AMB | `specs/fishing-web.md:59` | Glossary state chain lacks Saving; diagram lacks Waiting disconnect arrow; guard hard-codes 20. | GLOSSARY, state model | Glossary, arrow, "giỏ < sức chứa". | fixed |
| R41 | minor | RQ-AMB | `specs/fishing-web.md:22` | Bare "hồ" still used for room. | GLOSSARY, Q33 | Replaced with "phòng". | fixed (reopened round 3 confirmation, fixed) |
| R42 | minor | RQ-VER | `specs/fishing-web.md:50` | G1 "có người khác" not measured by metric. | G1, Q36 | Dropped "có người khác". | fixed |
| R43 | blocker | DS-CONC | `designs/fishing-web.md:567` | Saving state lives on the Room seat; `room:leave` frees it, so a player can leave during Saving, join another room and cast → breaks BR18 and BR3 (21 fish). `room:announce` target undefined after leave. | SPEC BR3, BR18, AC-FR12.6 | `PlayerState.pendingSave {catchId, roomId}` checked by castStart in every room; announce to landing room (Q51); AC-FR33.5; test. | fixed |
| R44 | minor | DS-SEC | `designs/fishing-web.md:593` | `requirePlayer` on "every other route" would block static client files. | DESIGN l.593 | Scope to `/api/*` except `POST /api/players`. | fixed |
| R45 | minor | DS-CONTRACT | `designs/fishing-web.md:510` | Snapshot sends `float {x,y}` but lane layout needs `distance` + `dMax`. | DESIGN l.156 vs l.510 | Snapshot carries `distance`, `dMax`; no x/y. | fixed |
| R46 | minor | DS-CONTRACT | `designs/fishing-web.md:344` | Selling another's fish returns ok:true; UC5 skips CommandQueue and BR16 guard. | SPEC AC-FR19.4, BR16 | `NOT_FOUND` for unmatched ids; UC5 diagram fixed. | fixed |
| R47 | minor | DS-CONTRACT | `designs/fishing-web.md:580` | Auth DB error UI is "Đang kết nối lại…", AC-FR3.4 wants error + retry button. | SPEC AC-FR3.4 | Page-open path shows AC copy + button; overlay only mid-game. | fixed |
| R48 | minor | DS-DATA | `designs/fishing-web.md:343` | Sell UPDATE never sets `lifetime_reached_at` and runs on 0 rows. | SPEC BR14 | Set only when total > 0; skip on 0 rows. | fixed |
| R49 | minor | DS-CONC | `designs/fishing-web.md:256` | Seat state during `consumeBait` await undefined; stale result can land on a new owner's seat. | SPEC FR33, BR17 | `Casting` state + seat `generation`; stale results dropped. | fixed |
| R50 | minor | DS-SEC | `designs/fishing-web.md:599` | Redact misses `handshake.auth.token`. | SPEC NFR7 | Add paths; test socket path. | fixed |
| R51 | minor | DS-SIMPLE | `designs/fishing-web.md:570` | Room ↔ EconomyService call cycle via `busy` flag. | DESIGN l.28, 570 | Fishing/busy/pendingSave in PlayerState; EconomyService never calls Room. | fixed |
| R52 | minor | DS-PERF | `designs/fishing-web.md:446` | Species leaderboard index does not serve `DISTINCT ON (player_id)`. | SPEC BR14 | Index `(species_id, player_id, weight_g DESC, caught_at)`. | fixed |
| R53 | major | RQ-TRACE | `specs/fishing-web.md:531` | Q42 lane decision missing from SPEC. | Q42 | FR35 + AC-FR35.1–35.3; SCR3. | fixed |
| R54 | major | RQ-CONS | `specs/fishing-web.md:369` | Whole-word profanity cannot catch glued words in space-less names; contradicts AC-FR2.2. | BR1, AC-FR2.2, Q40 | Names: substring match (Q47); AC-FR2.7, AC-FR2.8. | fixed |
| R55 | major | RQ-AMB | `specs/fishing-web.md:235` | AFK "input" undefined; server never sees mouse moves. | FR23, BR11, AC-FR23.2, FR11 | BR11 defines input + activity signal (Q48); AC-FR23.4. | fixed |
| R56 | major | RQ-VER | `specs/fishing-web.md:225` | FR13 "real time" has no bound. | FR13, Q16 | < 200 ms p95 (Q50); AC-FR13.3. | fixed |
| R57 | major | RQ-EDGE | `specs/fishing-web.md:558` | No AC for exceeding 20 msg/s. | NFR6, EC5 | Drop excess, keep connection (Q49); AC-FR11.4; EC5. | fixed |
| R58 | minor | RQ-EDGE | `specs/fishing-web.md:228` | No AC for forged buy of owned gear. | UC4 2b, FR16 | AC-FR16.5. | fixed |
| R59 | minor | RQ-CONS | `specs/fishing-web.md:531` | SCR3 hard-codes x/20. | BR3, FR24 | "x/sức chứa". | fixed |
| R60 | minor | RQ-CONS | `specs/fishing-web.md:223` | FR11 input list exhaustive but incomplete. | FR5, FR17, FR33, FR34 | Non-exhaustive list with missing inputs. | fixed |
| R61 | minor | RQ-CONS | `specs/fishing-web.md:457` | State diagram missing replaced/leave arrows. | state table | Arrows added. | fixed |
| R62 | minor | RQ-COMP | `specs/fishing-web.md:425` | Room has no creation-order field for BR9 tie. | BR9 | Increasing room id. | fixed |
| R63 | minor | RQ-COMP | `specs/fishing-web.md:534` | SCR6 lacks "Không có cá cắn" and save-failed outcomes. | AC-FR34.2, AC-FR12.5 | Added to SCR6. | fixed |
| R64 | minor | RQ-AMB | `specs/fishing-web.md:232` | FR20 uses "lake" for room. | GLOSSARY | "room". | fixed |
| R65 | minor | RQ-VER | `specs/fishing-web.md:170` | Own-row highlight in UC6 untested. | UC6 | AC-FR21.8. | fixed |
| R66 | blocker | DS-CONTRACT | `designs/fishing-web.md:39` | AFK timer reset by every client event, including automatic `telemetry` and `settings:set`, so an idle tab is never kicked. | l.39, l.686, l.694; BR11 | Explicit list of input events; telemetry/settings excluded; test `telemetry does not reset afk`. | fixed |
| R67 | major | DS-CONTRACT | `designs/fishing-web.md:29` | `config:public` used for FR39 but no such contract exists. | l.84, l.574–699 | `GET /api/config/public` contract + HttpApi row. | fixed |
| R68 | minor | DS-CONTRACT | `designs/fishing-web.md:787` | No 'no bite' probability, so AC-FR34.2 / UC3 3b never happen with defaults. | biteWaitSec, maxWaitSec | Q64: no no-bite chance; UC3 3b is a safety net; AC-FR34.2 uses a test config. | fixed |
| R69 | minor | DS-FAIL | `designs/fishing-web.md:721` | 2 s timeout not specified server- or client-side; a late COMMIT could succeed after the user sees an error. | l.721 | Server-side `statement_timeout` + idle-in-transaction timeout; reload PlayerState after error. | fixed |
| R70 | minor | DS-DATA | `designs/fishing-web.md:785` | Config species/gear may drift from DB rows. | l.549–555, l.785 | zod: exactly 3 rod/line tiers; startup check every species_id in DB exists in config. | fixed |
| R71 | minor | DS-CONC | `designs/fishing-web.md:605` | Old tab may auto-reconnect after `session:replaced`; attach order follows auth completion. | l.510, l.605 | No auto-reconnect after replaced; attach ordered by handshake seq; tests. | fixed |
| R72 | minor | DS-SEC | `designs/fishing-web.md:258` | Late-strike allowance uses client-reported RTT. | l.258, l.692 | RTT measured by server (ack/ping), never from telemetry. | fixed |
| R73 | minor | DS-CONTRACT | `designs/fishing-web.md:625` | Snapshot lacks names, duplicates `distance?`; UC3 retry omits announce; fishlog/isBeginner missing from components. | l.173, l.397, l.625 | Names via `room:joined`/`room:seat`; dedupe; announce on retry; component fields. | fixed |
| R74 | minor | DS-CONC | `designs/fishing-web.md:34` | Token bucket capacities unspecified. | AC-FR14.2, AC-FR11.4 | Game: fixed 1 s window of 20; chat: bucket capacity 1, refill 1/s. | fixed |
| R75 | minor | DS-DATA | `designs/fishing-web.md:430` | UC4 has no bait-purchase statement or selectBait guards. | UC4 2a, BR6 | Upsert `bait_stock … ON CONFLICT DO UPDATE`; selectBait rules. | fixed |
| R76 | minor | DS-ALT | `designs/fishing-web.md:13` | Summary says Phaser 3; header omits ADR 0003. | ADR 0003 | Phaser 4; ADR 0003 in header. | fixed |
| R77 | major | RQ-CONS | `specs/fishing-web.md:251` | Motion 0 turns off cues that FR44 needs when muted. | FR41, FR44, AC-FR41.1 | FR41: still forms at 0 %; AC-FR44.4. | fixed |
| R78 | major | RQ-VER | `specs/fishing-web.md:253` | Normal strike window left as tuning value, so AC-FR43.2 is not decidable. | Constraints, Open questions | Q60: 0.9 s normal; removed from tuning list. | fixed |
| R79 | major | RQ-TRACE | `specs/fishing-web.md:248` | FR38 values (3 reactions, 10 s, ~2 s) not from the user. | Q54 | Q61: user confirmed 3 reactions, 10 s, 2 s. | fixed |
| R80 | major | RQ-TRACE | `specs/fishing-web.md:246` | FR36 limits invented; failed first save undefined. | Q53, BR18 | Q60 confirmed numbers; still a newcomer after failed save. | fixed |
| R81 | major | RQ-AMB | `specs/fishing-web.md:249` | FR39 'cheapest upgrade not owned' can suggest a downgrade. | AC-FR39.2 | Tier above highest owned; line first on tie; AC-FR39.4. | fixed |
| R82 | major | RQ-COMP | `specs/fishing-web.md:582` | New Must features have no place on screens. | SCR2–SCR4 | SCR2/SCR3/SCR4 updated for fish log, settings, reactions, hint. | fixed |
| R83 | minor | RQ-COMP | `specs/fishing-web.md:252` | FR42/FR43 persistence and FR41 default unspecified. | FR28, FR41 | Persisted; toggle stops at fight end; default rule. | fixed |
| R84 | minor | RQ-VER | `specs/fishing-web.md:408` | FR44 moments lack ACs; 'âm lượng như của A' unmeasurable. | AC-FR44.1–3 | AC-FR44.3 rewritten; AC-FR44.4–6 added. | fixed |
| R85 | minor | RQ-CONS | `specs/fishing-web.md:420` | BR5 has no newcomer exception; Scope Must list and Interfaces stale. | BR5, Scope | BR5 exception; Must list and Interfaces extended. | fixed |
| R86 | minor | RQ-COMP | `specs/fishing-web.md:438` | Permission rows missing for reactions, fish log, settings. | FR37, FR38 | Rows added. | fixed |
| R87 | minor | RQ-AMB | `GLOSSARY.md:49` | Làn, sổ tay cá, luật người mới, phản ứng not in glossary. | FR35–FR44 | Terms added (plus vùng gần/giữa/xa). | fixed |
| R88 | minor | RQ-TRACE | `specs/fishing-web.md:433` | BR19 not from user and partly untestable. | BR19 | Q63: user confirmed; rewritten as testable (a)–(d). | fixed |
| R89 | blocker | RQ-COMP | `specs/fishing-web.md:FR7` | Distance gives no payoff, so optimal play is a minimum cast and the scene flattens (experience review X1). | FR7, BR4, laneLayout | Q59: FR45 zones (far = rarer, heavier); castBaseMaxM 20; buoy lines; zone in power arc. | fixed |
| R90 | blocker | DS-COV | `designs/fishing-web.md:208` | Own float identified only by seat colour at 1.05–1.99:1 on water (X2). | NFR9, WCAG 1.4.11 | Fixed orange-red tip with white band ≥3:1; others grey tip; NFR9 3:1 non-text; AC-FR44.6. | fixed |
| R91 | major | DS-COV | `designs/fishing-web.md:168` | Avatars too small; own figure not distinguishable in greyscale (X3). | prototype avatar() | 96–110 px; rim light, seat ring, 'Bạn' chip; others −40 % saturation; greyscale test. | fixed |
| R92 | major | DS-COV | `designs/fishing-web.md:216` | Nibble and bite look the same at far range (X4). | prototype floatPos | Nibble scaled by depth, ≤30 % of bite travel, no ring. | fixed |
| R93 | major | DS-COV | `designs/fishing-web.md:210` | Others' bites as loud/bright as own and can evict own ripples (X5). | Q62 | Others' bite silent, 1 ring at 35 %; 8 ripple slots reserved for own line. | fixed |
| R94 | major | DS-COV | `designs/fishing-web.md:216` | No power arc or charge sound: distance cannot be aimed (X6). | SCR3 | In-lane arc with zone ticks, pitch ramp, snap-tick at 100 %. | fixed |
| R95 | major | DS-COV | `designs/fishing-web.md:237` | Hints off by one and placed far from the character (X7). | prototype hud() | Hints mapped to state, drawn above own lane. | fixed |
| R96 | major | DS-PERF | `designs/fishing-web.md:265` | Downgrade at p5 < 50 lets the client sit below NFR1's 55; backbuffer/DPR unspecified (X8). | NFR1 | p5 < 57 over 5 s; backbuffer 1280×720; Filter spike first in PLAN. | fixed |
| R97 | major | RQ-VER | `specs/fishing-web.md:AC-FR44` | ACs omit several cues, hierarchy and first-catch time; '20 s' vs G1 (X9). | G1, AC-FR44 | AC-FR36.5 (≤25 s), AC-FR44.4–6; DESIGN text aligned. | fixed |
| R98 | major | RQ-COMP | `specs/fishing-web.md:FR36` | Beginner's first catch is a long monotone hold (X10). | prototype | Cast cap 40 %, reel ×2, one scripted run (FR36). | fixed |
| R99 | minor | DS-COV | `designs/fishing-web.md:220` | Motion 0 still pulses/vibrates; lane dim not dt-based (X11). | AC-FR41.1 | Still forms (static red + icon); dim uses dt. | fixed |
| R100 | minor | DS-COV | `designs/fishing-web.md:219` | Bite thump below laptop-speaker range (X12). | SND.bite | Layered 1–3 kHz plip. | fixed |
| R101 | minor | DS-COV | `designs/fishing-web.md:219` | Global shake moves all lanes; hard-edged lane rectangle (X13). | lanes() | Shake own rod/line/float only; soft glint + gradient dimming. | fixed |
| R102 | minor | DS-COV | `designs/fishing-web.md:Tiền cảnh` | Empty seats make a dead room; identical row (X14). | Ducheneaut 2006 | Props on empty seats, fish jumps in empty lanes, seat y ±6 px, umbrellas every 2 lanes. | fixed |
| R103 | minor | RQ-CONS | `specs/fishing-web.md:BR19` | Fake bot reactions are a dark-pattern precedent (X15). | BR19 | FR38/BR19: reactions only from real players. | fixed |
| R104 | minor | RQ-TRACE | `specs/fishing-web.md:FR44` | '!' toggle absent from SPEC (X16). | SCR8 | Optional '!' added to FR44; A/V calibration Won't. | fixed |
| R105 | minor | DS-COV | `designs/fishing-web.md:222` | 300 px result card covers neighbouring lanes (X17). | card() | Card ≤152 px inside own lane above the character. | fixed |
| R106 | major | RQ-COMP | `specs/fishing-web.md:527` | No fight time limit; AFK has no transition for active fishing states; held button undefined as input. | State table, BR11 | Q65: fish escapes after 60 s; held button counts; AFK while fishing → Idle; AC-FR10.4, AC-FR23.5–23.6. | fixed |
| R107 | major | RQ-COMP | `specs/fishing-web.md:256` | '!' option in FR44 has no screen, AC or user answer. | SCR8, Q58, Q62 | Q66: kept, off by default, in SCR8; AC-FR44.7. | fixed |
| R108 | major | RQ-COMP | `specs/fishing-web.md:610` | SCR7/SCR8 not keyboard-operable; SCR8 has no error state. | FR27, SCR8 | Tab/Enter rule covers SCR7, SCR8; AC-FR27.6; SCR8 error state. | fixed |
| R109 | minor | RQ-TRACE | `specs/fishing-web.md:257` | Zone limits, rod range, 85 %, tie rule, reduced-motion default without user answer. | Q59 | Q67, Q69 confirm; values are config defaults. | fixed |
| R110 | minor | RQ-CONS | `specs/fishing-web.md:238` | FR24 omits zone and bait wait factors. | FR24, FR40, FR45 | FR24 lists them plus tension threshold. | fixed |
| R111 | minor | RQ-VER | `specs/fishing-web.md:413` | No AC for own-lane highlight and 60 ms hit-stop. | Q58 | AC-FR44.8. | fixed |
| R112 | minor | RQ-TRACE | `specs/fishing-web.md:602` | Depth perspective (Q42) and ambience (Q57) only in prose. | Q42, Q57 | AC-FR35.4 for depth; ambience stays DESIGN-only (SCR3 prose, DESIGN 'Tiền cảnh và cảnh sống'). | fixed |
| R113 | major | DS-FAIL | `designs/fishing-web.md:402` | Saving retry owned by Room, which is deleted when the last player leaves. | BR18, AC-FR12.6 | Q68: SaveRetrier at player level; AC-FR12.8 + test. | fixed |
| R114 | major | DS-FAIL | `designs/fishing-web.md:738` | No client-side bound on pool connect / stalled TCP; CommandQueue can hang. | AC-FR16.4 | connectionTimeoutMillis 2 s, query_timeout 2.5 s; release queue; reload state on unclear COMMIT. | fixed |
| R115 | major | DS-CONC | `designs/fishing-web.md:724` | saveFailed can be sent while an attempt still commits after 30 s. | AC-FR12.5 | Q68: wait for in-flight attempt, final SELECT; AC-FR12.7. | fixed |
| R116 | minor | DS-CONTRACT | `designs/fishing-web.md:696` | Bait-pack buy has no request id; resend charges twice. | BR15 | Q69: requestId on shop:*, LRU in CommandQueue; AC-FR16.6. | fixed |
| R117 | minor | DS-CONTRACT | `designs/fishing-web.md:584` | Chat length checked by zod returns BAD_REQUEST, not CHAT_TOO_LONG; unit unclear. | AC-FR14.3 | Length in handler, code points after NFC. | fixed |
| R118 | minor | DS-SEC | `designs/fishing-web.md:743` | Unknown event names silently ignored, not logged. | AC-FR11.1 | socket.onAny guard logs and rate-limits. | fixed |
| R119 | minor | DS-CONTRACT | `designs/fishing-web.md:633` | Snapshot lacks fish size and burst for fight visuals. | FR44 | fishSize (class) and burst added. | fixed |
| R120 | minor | DS-CONTRACT | `designs/fishing-web.md:93` | Rate-limit algorithm described inconsistently. | NFR6 | One description everywhere; all events count. | fixed |
| R121 | minor | DS-CONTRACT | `designs/fishing-web.md:372` | consumeBait ignores beginner rule. | FR36 | Guard rules ≠ beginner. | fixed |
| R122 | minor | DS-PERF | `designs/fishing-web.md:25` | Cast broadcast waits for consumeBait DB round-trip. | FR13, NFR2 | Broadcast flying float immediately; only bite timer waits. | fixed |
| R123 | minor | DS-OBS | `designs/fishing-web.md:726` | G1 first-cast time not measurable. | Success metrics | telemetry firstCast → client_first_cast_ms. | fixed |
| R124 | minor | DS-CONTRACT | `designs/fishing-web.md:643` | One `escaped` kind for missed strike and fight timeout. | AC-FR9.2, AC-FR10.4 | kind fightTimeout with its own copy. | fixed |
| R125 | minor | DS-CONTRACT | `designs/fishing-web.md:694` | config/public lacks tensionWarn and reaction window. | FR24, FR38, FR44 | Added tensionWarn, reactions, fightTimeoutSec, looksCount. | fixed |
| R126 | minor | DS-CONTRACT | `designs/fishing-web.md:758` | Error row says 'Đang kết nối lại…' for auth DB error at page open. | AC-FR3.4 | Row split: page open vs reconnect. | fixed |
| R127 | major | DS-CONC | `designs/fishing-web.md:95` | requestId LRU lifetime undefined; resend after lobby disconnect double-charges. | BR15, AC-FR16.6 | Q78: shop_requests table in same transaction. | fixed |
| R128 | major | DS-CONC | `designs/fishing-web.md:745` | Reload of PlayerState on reconnect may drop pendingSave. | BR18, BR3 | attach reuses PlayerState; reload only persistent fields; test. | fixed |
| R129 | minor | DS-CONTRACT | `designs/fishing-web.md:742` | Late announce/reactions when catcher left or room deleted undefined. | FR38, BR18 | Q79: announce without reactions; skip if room deleted. | fixed |
| R130 | minor | DS-FAIL | `designs/fishing-web.md:77` | No loader fallback for missing CC0 assets. | External deps | loaderror handling in LakeScene. | fixed |
| R131 | major | RQ-COMP | `specs/fishing-web.md:258` | Overlay behaviour during fishing undefined. | FR27, FR20, AC-FR46.3 | Q75: BR20; AC-FR46.3–46.4. | fixed |
| R132 | minor | RQ-CONS | `specs/fishing-web.md:259` | Own card shows reaction buttons. | FR38 | FR47 excludes viewer; AC-FR47.4. | fixed |
| R133 | minor | RQ-CONS | `specs/fishing-web.md:60` | Scope Must list lacks FR46–FR49. | Scope | Added. | fixed |
| R134 | minor | RQ-AMB | `specs/fishing-web.md:261` | Look per seat vs per person. | Q74 | Q76: per player; Player.look; AC-FR49.3. | fixed |
| R135 | minor | RQ-AMB | `specs/fishing-web.md:70` | Won't 'đồ trang trí' reads as contradicting FR48/FR49. | Q13 | Reworded to shop cosmetics. | fixed |
| R136 | minor | RQ-CONS | `specs/fishing-web.md:241` | FR27 Tab/Enter list omits leaderboard. | AC-FR27.5 | Added. | fixed |
| R137 | minor | RQ-COMP | `specs/fishing-web.md:638` | Card has no empty state; '/8' hard-coded. | FR24 | Empty state + count from config; AC-FR47.5. | fixed |
| R138 | minor | RQ-VER | `specs/fishing-web.md:445` | AC-FR48.1 covers only some creatures; 'near' undefined. | FR48 | Full checklist; ≤ 90 px. | fixed |
| R139 | minor | RQ-COMP | `specs/fishing-web.md:253` | Idle animations not governed by motion setting. | FR41, FR49 | Q80: off at 0 %, rate × M; AC-FR49.4. | fixed |
| R140 | minor | RQ-CONS | `specs/fishing-web.md:537` | State diagram misses 60 s and AFK arrows. | State table | Arrows added. | fixed |
| R141 | minor | RQ-TRACE | `specs/fishing-web.md:258` | 'Full màn hình' interpreted without asking. | Q70 | Q77: fill window + fullscreen button F; AC-FR46.5. | fixed |
| R142 | blocker | PL-ORDER | `tickets/fishing-web.md:406` | T12 e2e cases use bait select, chat, fish log, settings, shop built later. | PLAN/TICKETS | S12 move cases: chat→T16, fish log→T17, mute switch→T13, AC-FR27.8→T15; drawers are frames only in T12; reopened in confirmation, toggle-reel case moved to T13. | fixed |
| R143 | blocker | PL-TRACE | `tickets/fishing-web.md:113` | AC-FR24.1 test cannot run in T3 (needs player creation). | PLAN/TICKETS | Moved to T4 (`startingCoins from config (250)`). | fixed |
| R144 | blocker | PL-TRACE | `plans/fishing-web.md:216` | FR36 'exactly one run' and 'no paid bait used' untested. | PLAN/TICKETS | S8 one-run test, S9 premium-bait test, TC-T13.8 asserts both. | fixed |
| R145 | blocker | PL-TRACE | `tickets/fishing-web.md:146` | AC-FR1.4 (DB down on create) had no case. | PLAN/TICKETS | TC-T4.11. | fixed |
| R146 | blocker | PL-TRACE | `tickets/fishing-web.md:237` | AC-FR7.3 had no case. | PLAN/TICKETS | TC-T7.9, sim rule in S7. | fixed |
| R147 | blocker | PL-TRACE | `tickets/fishing-web.md:439` | AC-FR44.8 had no case. | PLAN/TICKETS | TC-T13.11 (lane brightness, hit-stop). | fixed |
| R148 | blocker | PL-TRACE | `tickets/fishing-web.md:609` | AC-FR25.3 fight cancel on tab replace untested. | PLAN/TICKETS | TC-T18.10. | fixed |
| R149 | major | PL-TRACE | `tickets/fishing-web.md:206` | AC-FR6.2 concurrent join untested. | PLAN/TICKETS | TC-T6.8. | fixed |
| R150 | major | PL-TRACE | `tickets/fishing-web.md:309` | AC-FR13.3 p95 over 100 casts not measured. | PLAN/TICKETS | TC-T9.18 automated integration test. | fixed |
| R151 | major | PL-ORDER | `plans/fishing-web.md:253` | S11 e2e need casting before keyboard exists. | PLAN/TICKETS | Input via `window.__fishTest` (S5). | fixed |
| R152 | major | PL-ORDER | `plans/fishing-web.md:169` | S4 uses pauseDb (S10) and socket handshake (S5). | PLAN/TICKETS | pauseDb in S2; handshake log test in S5. | fixed |
| R153 | major | PL-ORDER | `tickets/fishing-web.md:454` | T13 cases need fish log (T17) and announce (T16). | PLAN/TICKETS | AC-FR27.6→T17 (blocked by T13), AC-FR28.2→T16. | fixed |
| R154 | major | PL-ORDER | `tickets/fishing-web.md:649` | T19 reactions need T16. | PLAN/TICKETS | T19 split: card (blocked by T16), T21 looks, T22 ambient. | fixed |
| R155 | major | PL-TEST | `plans/fishing-web.md:143` | No step sets up test harness/scripts. | PLAN/TICKETS | S2: vitest configs, Playwright config, scripts, smoke e2e. | fixed |
| R156 | major | PL-RISK | `plans/fishing-web.md:427` | CSP, body limits, textContent render missing. | PLAN/TICKETS | S2 CSP + bodyLimit, S5 maxHttpBufferSize, S16 XSS test; risk row. | fixed |
| R157 | major | PL-TRACE | `tickets/fishing-web.md:275` | Forged-message ACs (36.3, 32.2, 40.2) tested only in sim. | PLAN/TICKETS | Moved to T9 forgery cases TC-T9.14–9.16. | fixed |
| R158 | major | PL-TRACE | `plans/fishing-web.md:348` | Card lifetimeEarned missing. | PLAN/TICKETS | S19 Change, TC-T19.1. | fixed |
| R159 | major | PL-ENV | `plans/fishing-web.md:396` | Fixtures needed for bait/coins states. | PLAN/TICKETS | `fixtures.ts` (S9), e2e `fixtures/db.ts` (S13). | fixed |
| R160 | minor | PL-ORDER | `plans/fishing-web.md:311` | Parallel tickets share test files; S10 missing SessionRegistry.ts. | PLAN/TICKETS | Split announce.int/afk.int/determinism.int; S10 files updated. | fixed |
| R161 | minor | PL-ORDER | `plans/fishing-web.md:156` | config/public auth before auth exists; auth file names. | PLAN/TICKETS | S3 open, S4 adds `http/auth.ts` + 401 test; S5 `auth/socketAuth.ts`. | fixed |
| R162 | minor | PL-TRACE | `tickets/fishing-web.md:509` | AC-FR20.2 locked vs toast; Fighting case. | PLAN/TICKETS | Button locked; TC-T15.2 covers Waiting and Fighting. | fixed |
| R163 | minor | PL-TRACE | `tickets/fishing-web.md:307` | Basket-full check location inconsistent. | PLAN/TICKETS | Guard at castStart in S9. | fixed |
| R164 | minor | PL-TRACE | `tickets/fishing-web.md:141` | ACs without explicit case rows. | PLAN/TICKETS | Rows added (T4, T6, T13, T14, T16, T17, T12). | fixed |
| R165 | minor | PL-RISK | `plans/fishing-web.md:430` | Rollback row malformed; migrate:down and tags missing. | PLAN/TICKETS | Row split; script in S2; tags in DoD. | fixed |
| R166 | minor | PL-DOD | `plans/fishing-web.md:401` | DoD lacks observability, .gitignore, kill-server. | PLAN/TICKETS | DoD items; .gitignore in S2; kill in S20. | fixed |
| R167 | minor | PL-INVEST | `plans/fishing-web.md:342` | S19 too broad. | PLAN/TICKETS | Split into S19/S21/S22. | fixed |
| R168 | blocker | PL-TRACE | `tickets/fishing-web.md:152` | AC-FR1.2 case-insensitive name had no case. | PLAN/TICKETS | TC-T4.16. | fixed |
| R169 | blocker | PL-TRACE | `tickets/fishing-web.md:614` | AC-FR37.3 sold species record had no case. | PLAN/TICKETS | TC-T17.12. | fixed |
| R170 | major | PL-ORDER | `tickets/fishing-web.md:581` | T16, T21, T22 use S13 settings/audio but ran parallel. | PLAN/TICKETS | S13 → S16, S21, S22; critical path restated. | fixed |
| R171 | major | PL-ORDER | `plans/fishing-web.md:240` | Late rare-fish announce in S10 before announce channel exists. | PLAN/TICKETS | Moved to S16 (depends S10); TC-T16.13–16.14. | fixed |
| R172 | major | PL-ORDER | `tickets/fishing-web.md:410` | No server telemetry handler. | PLAN/TICKETS | `telemetryHandler.ts` + `telemetry.int.test.ts` in S11. | fixed |
| R173 | major | PL-ORDER | `tickets/fishing-web.md:158` | T4 cases expected lobby built in S6. | PLAN/TICKETS | T4 asserts name screen gone; lobby landing TC-T6.11. | fixed |
| R174 | major | PL-TRACE | `tickets/fishing-web.md:151` | BR1/BR12 negative ACs not run with own inputs. | PLAN/TICKETS | TC-T4.17–4.19, 4.21. | fixed |
| R175 | major | PL-TRACE | `tickets/fishing-web.md:156` | AC-FR3.4 client half not e2e. | PLAN/TICKETS | TC-T4.20. | fixed |
| R176 | major | PL-TRACE | `tickets/fishing-web.md:376` | Saving paths: tab replace and AFK during Saving. | PLAN/TICKETS | TC-T18.11–18.12. | fixed |
| R177 | major | PL-TRACE | `tickets/fishing-web.md:646` | AFK client mapping untested. | PLAN/TICKETS | TC-T18.13–18.14, `afk.spec.ts`. | fixed |
| R178 | major | PL-TRACE | `tickets/fishing-web.md:671` | AC-FR38.1 visible reaction untested. | PLAN/TICKETS | TC-T19.6. | fixed |
| R179 | major | PL-RISK | `plans/fishing-web.md:452` | Water auto-downgrade untested; T1 thresholds differ from DESIGN. | PLAN/TICKETS | T1 aligned to DESIGN; `waterQuality.test.ts` TC-T11.7. | fixed |
| R180 | minor | PL-TRACE | `tickets/fishing-web.md:247` | AC ids listed in tickets other than the one with the case; AC-FR34.2 server case. | PLAN/TICKETS | TC-T9.19 added; other ids left (cases exist). | open |
| R181 | minor | PL-TRACE | `tickets/fishing-web.md:158` | Cases not asserting full AC outcome (3.1, 44.2/44.5, 28.3, 11.4, 17.4). | PLAN/TICKETS | Expected columns extended. | fixed |
| R182 | minor | PL-INVEST | `tickets/fishing-web.md:534` | T15 requestId resend had no case. | PLAN/TICKETS | TC-T15.9. | fixed |
| R183 | minor | PL-TEST | `tickets/fishing-web.md:201` | Verify commands skipped own cases. | PLAN/TICKETS | T5, T6, T11 Verify updated. | fixed |
| R184 | minor | PL-TEST | `plans/fishing-web.md:69` | 3-machine LAN name check dropped. | PLAN/TICKETS | S20, TC-T20.7. | fixed |
| R185 | minor | PL-ORDER | `plans/fishing-web.md:359` | Parallel steps share wiring files. | PLAN/TICKETS | Extension points in S11/S12; merge one step at a time. | fixed |
| R186 | minor | PL-DOD | `plans/fishing-web.md:441` | 30 s summary logger not built. | PLAN/TICKETS | S10 `obs/summary.ts` + `metrics.int.test.ts`. | fixed |
| R187 | minor | PL-ENV | `plans/fishing-web.md:426` | jq, CC0 audio, hardware missing. | PLAN/TICKETS | jq and audio assets added; hardware asked to user. | fixed |
| R188 | minor | PL-ENV | `plans/fishing-web.md:134` | Spike pnpm i inside workspace. | PLAN/TICKETS | `--ignore-workspace`. | fixed |
| R189 | minor | PL-SIZE | `plans/fishing-web.md:143` | S2 mixes scaffold and migration. | PLAN/TICKETS | Kept as one M step; left open. | open |
| R190 | minor | PL-INVEST | `tickets/fishing-web.md:166` | Out-of-scope still points to T19. | PLAN/TICKETS | Changed to T21/T22. | fixed |

## Questions for the user

| ID | Question | From finding | Answer (Q-id) |
|----|----------|--------------|---------------|
| RQ1 | Thông báo cá hiếm gửi cho phòng (≤8 người) hay mọi phòng? | R1 | Q33 |
| RQ2 | "Tổng xu" = xu đang có hay tổng xu từng kiếm? | R2 | Q34 |
| RQ3 | Thông báo cá hiếm, bảng xếp hạng, đá AFK là Must hay Should? | R3 | Q35 |
| RQ4 | Xác nhận các luật BR1/BR5/BR7/BR9/BR14 đề xuất? | R6 | Q36 |
| RQ5 | Xác nhận các ngưỡng NFR đề xuất? | R7 | Q36 |
| DQ1 | Giới hạn tạo người chơi theo IP với MVP LAN? | R25 | Q39 |
| DQ2 | Lọc từ tục giữ dấu hay bỏ dấu? | R24 | Q40 |
| DQ3 | Chặn tạo người chơi thứ hai khi có token (409)? | R27 | Q41 |
| SQ1 | Rời phòng khi đang chờ/kéo? | R31 | Q43 |
| SQ2 | Đổi mồi khi phao dưới nước? | R33 | Q44 |
| SQ3 | Thứ bậc mồi cơ bản < thường < xịn? | R35 | Q45 |
| SQ4 | Xác nhận Thu dây / tự thu dây mất mồi? | R36 | Q46 |
| UQ1 | (người dùng) Hướng cần câu, 8 người có đè nhau? | — | Q42 |
| CQ1 | Tên chứa từ tục dính liền? | R54 | Q47 |
| CQ2 | Thao tác nào tính là input AFK? | R55 | Q48 |
| CQ3 | Vượt 20 thông điệp/giây? | R57 | Q49 |
| CQ4 | Người khác thấy cú quăng trong bao lâu? | R56 | Q50 |
| CQ5 | Rời phòng khi đang lưu cá? | R43 | Q51 |
| EQ1 | (người dùng) Góc nhìn và trải nghiệm: research và review sâu | — | Q52–Q58 |
| EQ2 | Quăng xa được gì? | R89 | Q59 |
| EQ3 | Xác nhận số liệu luật người mới và cửa sổ giật? | R78, R80 | Q60 |
| EQ4 | Số phản ứng, thời hạn, thời gian hiện? | R79 | Q61 |
| EQ5 | Có phát tiếng khi người khác có cá cắn? | R93 | Q62 |
| EQ6 | Xác nhận BR19? | R88 | Q63 |
| EQ7 | Có xác suất "không cá cắn"? | R68 | Q64 |
| FQ1 | Kéo không cuốn; giữ nút có tính hoạt động? | R106 | Q65 |
| FQ2 | Giữ dấu "!"? | R107 | Q66 |
| FQ3 | Số vùng và tầm cần; cá xa kéo lâu hơn? | R109 | Q67 |
| FQ4 | Ai giữ việc lưu cá khi phòng bị xoá; mốc 30 s? | R113, R115 | Q68 |
| FQ5 | 85 %, dây trước khi cùng giá, mặc định giảm chuyển động, mã yêu cầu? | R109, R116 | Q69 |
| UQ2 | (người dùng) Một màn hình, câu bằng bàn phím, nhân vật và sinh vật | — | Q70–Q74 |
| GQ1 | Lớp phủ khi đang câu? | R131 | Q75 |
| GQ2 | Dáng theo ghế hay người chơi? | R134 | Q76 |
| GQ3 | Full màn hình nghĩa là gì? | R141 | Q77 |
| GQ4 | Chống mua lặp qua restart? | R127 | Q78 |
| GQ5 | Cá hiếm lưu muộn khi đã rời phòng? | R129 | Q79 |
| GQ6 | Động tác rảnh tay ở 0 %? | R139 | Q80 |
| PQ1 | Phạm vi T12 | R142 | không hỏi: chuyển test về ticket xây tính năng (mặc định giữ M1 sớm) |
| PQ2 | T19 phản ứng | R154 | không hỏi: tách T19/T21/T22, T19 chờ T16 |
| PQ3 | AC-FR13.3 p95 | R150 | không hỏi: test tích hợp tự động |
| PQ4 | Dời S16–S19 | R165 | không hỏi: bỏ câu "có thể dời"; mọi FR Must, chậm thì hỏi chủ dự án |
| PQ5 | Phụ thuộc S13 | R170 | không hỏi: thêm cạnh S13 → S16/S21/S22 |
| PQ6 | Thông báo muộn | R171 | không hỏi: chuyển sang S16 |
| PQ7 | Có laptop tham chiếu và máy LAN thứ hai chưa? | R187 | đang hỏi người dùng |

## Accepted findings

| ID | User text | Date |
|----|-----------|------|

## Rounds

| Round | Date | Reviewers | Blockers open → after fixes | Notes |
|-------|------|-----------|-----------------------------|-------|
| 1 | 2026-12-05 | wf:requirements-reviewer | 0 → 0 | 13 major, 5 minor, all fixed. Questions answered Q33–Q36; extra decisions Q37 (DB down while landing, R11), Q38 (tab takeover, R8). No blocker, so no confirmation re-run. |
| 2 | 2026-12-05 | wf:design-reviewer; wf:requirements-reviewer (SPEC NFR6 amendment) | 0 → 0 | Design: 7 major, 4 minor (R19–R29), all fixed; Q39–Q41. SPEC amended (NFR6) so SPEC re-entered scope: requirements re-review 6 major, 7 minor (R30–R42), all fixed; Q43–Q46. User raised rod direction / overlap → Q42, lane layout added to DESIGN UI. Confirmation pass of both reviewers run because DESIGN gained a new section after review. |
| 2 (confirmation) | 2026-12-05 | wf:design-reviewer, wf:requirements-reviewer | 1 → 0 | Design: 1 blocker (R43), R25 reopened, 9 minor. SPEC: 5 major, 8 minor (R53–R65). All fixed; Q47–Q51. Per the one-rerun limit, these fixes were not reviewed again by an agent; lint ok. |
| 3 (experience) | 2026-12-05 | wf:design-reviewer; wf:requirements-reviewer; experience reviewer | 3 → 0 | User asked for deep research + review of camera and experience. Cited research `artifacts/research/fishing-web-experience-research.md`; Q52–Q58 decisions. Design: 1 blocker (R66), 1 major, 9 minor. SPEC: 6 major, 6 minor. Experience: 2 blockers (R89, R90), 8 major, 7 minor. All fixed; Q59–Q64; new FR45; prototype republished. |
| 3 (confirmation) | 2026-12-05 | wf:design-reviewer, wf:requirements-reviewer | 0 → 0 | No earlier finding came back except R41 (reopened, fixed). Design: 3 major, 7 minor (R113–R122). SPEC: 3 major, 4 minor (R106–R112). All fixed; Q65–Q69. Per the one-rerun limit, not reviewed again by an agent; lint ok; hashes recorded. |
| 4 | 2026-12-05 | wf:design-reviewer, wf:requirements-reviewer | 0 → 0 | After user's UI change (one screen, keyboard fishing, character card, pond life, looks; Q70–Q74). Design: 2 major, 6 minor (R123–R130). SPEC: 1 major, 10 minor (R131–R141). All fixed; Q75–Q80. No blocker, so no confirmation rerun; lint ok; hashes recorded. |
| 5 (plan) | 2026-12-05 | wf:plan-reviewer | 7 → 0 | PLAN + TICKETS lần đầu: 7 blocker, 11 major, 8 minor (R142–R167), tất cả đã sửa; 4 câu hỏi của reviewer được quyết theo mặc định kỹ thuật (PQ1–PQ4), báo lại người dùng. Lint ok. Chạy xác nhận một lần vì có blocker. |
| 5 (plan confirmation) | 2026-12-05 | wf:plan-reviewer | 2 → 0 | R142 reopened (fixed). New: 2 blocker, 11 major, 11 minor (R168–R190); 21 fixed, R180 and R189 left open (minor). Per one-rerun limit, not reviewed again by an agent. Lint ok (plan, tickets). |
