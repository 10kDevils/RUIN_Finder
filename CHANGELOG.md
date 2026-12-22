# RUIN Finder changelog

Versioning: the third number counts the meaningful changes made since the second number last went up.

## 0.9.8

- When there are more flags than fit one catch-up, the newest go first. World timers you mark carry your full name.
- When someone who asked to join gets into your group, their request goes and the role they asked for is counted, also when the game gives only the first word of their name.

## 0.9.7

- Your own Finder links and listing use your full name, so others' RUIN recognizes them as yours.

## 0.9.6

- **Muster events for your activity.** Every upcoming Muster event of the activity you picked now shows on the board (a Leveling event for Questing), however far out and whether or not it still needs players; events of other activities don't show. Rows say when an event is full or you're already signed up.

## 0.9.5

- Version matched to the rest of the RUIN suite.

## 0.9.2

- **Flags.** Mark someone you grouped with as a Ninja, Quitter, Scrub or Toxic, and the whole org sees it. When you join a party or raid with a flagged player you're told in chat, in a window, with a sound for each tag, or all three, and their party/raid frame glows: yellow for Ninja, purple for Quitter, red for Scrub, green for Toxic. Settings and the list are on the new Flags tab between Board and Where; `/finder flag <tag> [note]` flags your target.

## 0.9.1

- Version matched to the rest of the RUIN suite; no changes.

## 0.9.0

- **Layers are gone; joining a member replaces them.** WoW Forever no longer lets addons tell one layer from another, so Finder can't show which layer anyone is on or send you to a chosen one, and the Layers tab is removed. On the Where tab, members in your zone now have a *Join* button: they invite you and you land in their copy of the zone (`/finder join <name>`). *Ask anyone here* (`/finder hop`) lets any member in your zone answer, though it may be your own layer.

## 0.8.10

- Version matched to the rest of the RUIN suite; no changes.

## 0.8.9

- Version matched to the rest of the RUIN suite; no changes.

## 0.8.2

- **Lock tag locks the tag.** The Where page's button only ever unlocked it; pressing it again now locks the tag where you dropped it.

## 0.8.1 — 2026-11-16

- In the Blizzard window style, the Muster events on the board are labeled in the game's gold, not Muster's orange.

## 0.8.0 — 2026-11-15

- **Tooltips are compact and sit beside what you point at**: long lines break onto several short ones, and the tooltip opens to the side of the button with more room.
- **Link your listing in chat**: *Link in chat* on the Your listing card puts `[RUIN Finder: You - Dungeon: ...]` in the chat box. Anyone can read it; anyone with Finder sees a link that opens the board with your listing at the top, highlighted.
- **No errors from nameplates in fights**: layer detection and RUIN marks skip what Retail 12 hides about a nameplate in combat.
- **Listing links only for your own listing**: `[RUIN Finder: Name - ...]` turns into a link only when Name is the player who sent it, so nobody can post a RUIN-colored link that looks like someone else's (or an official) listing. Battle.net whispers aren't linked.

## 0.7.1 — 2026-11-12

- **Where the guild tag sits by your target frame is up to you** (Finder > Where): pick a side or corner (below, below left or right, above, above left or right, left or right side), or press **Move tag** to drag it anywhere around the frame (it shows a sample until you target a member) and press **Lock tag** when done. Picking a spot puts it back there. Also /finder tag <spot>, /finder tag move, /finder tag lock. It starts on the right side of the frame. The Where page's header is rearranged to fit the new controls.
- **New activity: Rares** (right below Questing), for hunting rare mobs, rare items and secrets.
- **"Which one" is a dropdown now** and follows the activity: every dungeon or raid, PvP (Dueling, World, Battlegrounds), every questing zone (no capital cities), Rares (Mobs, Items, Secrets), Professions (Farming, Services) and Social (Just Chatting, Theory Craft, RP).
- **The Spec box is a dropdown that starts on Auto**: it reads your spec from your talents the way Codex does, and asks Codex itself when it's installed. For Professions it lists every primary, secondary and class profession; for Social, the tone of the chat (Casual, Mutual, Engaged).
- **Group size and Allow Queue**: set how many players you want; once your group has that many, it stops taking join requests (the board shows it as full). Tick Allow Queue to keep taking requests anyway.
- **Join requests list** on your listing card: everyone asking to join your group shows up as they ask, with Invite and Decline. Declined players are told, and queued requests are marked.

## 0.7.0 — 2026-11-12

- **A new look, with the rest of the suite.** Finder's pages take its rose through and through: the open tab's underline, check marks, the bar on a row under the mouse and the edge a button gets when you point at it. Its header carries a drawing of players found across a web of others, the ones you found lighting up in turn, and Finder has its own icon (a magnifying glass) on its tab, its header and in the AddOns list.

## 0.6.0 — 2026-11-11

- Released with the RUIN Gaming Companion App 0.6.0; no changes to Finder itself.

## 0.5.1 — 2026-11-06

- The looking-for-group badge moves as soon as you press on it; dragging it no longer opens Finder (a click still does).
- Where: on continent and world maps, click a census mark to open that zone's map; the marks are smaller there so they cover less of the zone (needs RUIN Core 0.5.3).
- Board: *Sign up* on a Muster event wears Muster's orange.
- Where: the census mark on a zone's own map sits in the bottom-right corner with the member count beside it ("3 RUIN"), since it counts the zone rather than marking a place. On continent and world maps the marks stay on each zone. The mark is now the winged R alone, with no box, disc or ring (needs RUIN Core 0.5.3; older Cores keep the round emblem).

## 0.5.0 — 2026-11-02

RUIN 0.5.0: every addon in the suite moves to 0.5.0 together. Includes the quieter timer catch-up (0.4.3) and the RUIN emblem on members and map pins (0.4.4).

## 0.4.4 — 2026-11-02

1 change since 0.4.3:

1. **RUIN emblem on members.** The mark over RUIN members' nameplates, the target badge and the Where map pins use the official RUIN emblem (with RUIN Core 0.4.9 or later; older Cores keep the banner icon).

## 0.4.3 — 2026-11-01

1 change since 0.4.2:

1. **Timer catch-up fixed.** When a timer arrived from someone else, Finder noted it in a stray global instead of its own variable, so after you logged in it could share its timers even though someone had already answered. It now sees the answer and stays quiet.

## 0.4.2 — 2026-10-28

Security update (works best with RUIN Core 0.4.5). 1 change since 0.4.1:

1. A listing on the board is its sender's own (nobody replaces someone else's), only a member who shared a different layer of your zone can be the one whose hop invite RUIN accepts for you, and boss and buff timers dated in the future are refused.

## 0.4.1 — 2026-10-27

Finder has sub-tabs now: Board, Where, Layers and Timers (Where and Layers need RUIN Core 0.4.3).

1. **Where the members are.** Online members of every RUIN guild by continent and zone (only zones, never exact positions), with the names in each zone and a whisper button, and a pin on each zone of the world map with how many are there.
2. **Layer detection.** Finder works out your layer from the creatures around you (two different creatures must agree for a few seconds, so a pet or a stray creature doesn't fool it) and shares only zone and layer; the Layers tab shows who is on which layer of each zone.
3. **Layer hop.** *Ask for a hop* and a member on another layer of your zone invites you (or does it automatically if they ticked *Help hops automatically*); RUIN accepts that invite for you, and once you've arrived *Leave group* (or `/finder leave`) leaves. `/finder hop` asks too.
4. **Member marks.** Players from the org's guilds get a small RUIN mark on their nameplate, and their guild tag shows under your target frame. Turn it off on the Where tab.
5. **Timers moved here from Muster.** World bosses and world buffs (Now, Announce, a warning a minute before a buff drops) are on Finder → Timers, with your old timers brought over. They still travel the way Muster sent them, so members on older Muster versions keep seeing them. `/finder timer songflower 5`; `/muster timer` still works.

## 0.4.0 — 2026-10-23 · Beta 1

The RUIN Gaming Companion App enters beta: every addon is now 0.4.0. Nothing changed since 0.3.6 apart from the version number. Report what you find under Settings → Feedback.

## 0.3.6 — 2026-10-23

3 changes since 0.3.5:

1. **Ask, Invite and Request to join.** Every row has *Ask* (whisper); players also have *Invite*, groups *Request to join*: the group's leader gets a prompt with your role, class and level and invites you with one click.
2. **Your group listing keeps count.** When someone joins your group, the role they fill comes off what the group still needs (and goes back on if they leave): the game's role for them, else the role they asked to join as, else their Finder listing's, else DPS. Finder says when the group is full.
3. The on-screen badge is only as wide as its text.

## 0.3.5 — 2026-10-19

1 change since 0.3.4 (needs RUIN Core 0.3.12):

1. **A clearer listing card, in Finder's color.** "Your listing" reads left to right: I'm looking, As (player or group), the roles you can play, then Activity, which dungeon or zone, a note and your spec, each box with a hint inside it. Alerts and the on-screen badge moved to the card's corner, away from your roles. The card is shorter for player listings, and the status message points to the Options page for the org key.

## 0.3.4 — 2026-10-19

1 change since 0.3.3:

1. Back to the original name (Finder) in the RUIN window and addon list, after 0.3.3's short-lived rename. Its tab now sits in the order Guild, Finder, Muster, Pathfinder, Codex, Exchange, Options.

## 0.3.3 — 2026-10-19

1 change since 0.3.2:

1. **New display name** (Groups tab, Group Finder page), to match the RUIN Gaming Companion App brief and RUIN Core 0.3.10's new tab order. The addon list shows it as "Groups (Finder)". The tabs now read in the brief's plain language. Only what players see changed: the addon folder, repository, command and saved-data names stay the same, so nothing needs reinstalling or re-setting.

## 0.3.2 — 2026-10-19

1 change since 0.3.1:

1. New `QuickList` so another RUIN module can start a group listing in one call. RUIN Muster's *Find group* button on a boss, rare or enemy sighting uses it (RUIN Intel's sightings moved to Muster).

## 0.3.1 — 2026-10-18

1 change since 0.3.0:

1. Picks up the new RUIN look from Core 0.3.7 and joins the RUIN Gaming Companion App (navy window, tabs across the top, the Finder tab), and the TOC lists Retail's interface number next to WoW Forever's. Works with RUIN Core 0.3.0 or later.

## 0.3.0 — 2026-10-18

- Suite release: every RUIN addon moves to 0.3.0 together, bringing everything from the 0.2.x entries below. No further code changes.
- Needs RUIN Core 0.3.0.
- From now on a RUIN addon's 0.3.x number counts its own changes since this release.

## 0.2.5 — 2026-10-18

5 changes since 0.2.0:

Needs RUIN Core 0.2.6 or later.

1. Group listings: list your group with the tanks, healers and DPS it still needs ("As: Group" or `/finder group dungeon`).
2. Automatic matching: a player who can fill a role a group of the same activity needs is a match. Both get an alert, and matches sort to the top.
3. On-screen Looking badge with your activity and match count. Left-click opens Finder, right-click stops looking, and you can drag it (`/finder badge`).
4. Level-range filter: all levels, or within 3, 5 or 10 levels of you.
5. RUIN Muster events with open slots appear on the board with a Sign up button. The page is redesigned with role icons, a status card and row tooltips.

## 0.2.0 — 2026-10-18

- Suite milestone: every RUIN addon moves to 0.2.0 together. No code changes since the last 0.1 release.
- With RUIN Core 0.2.0, this module's page opens in the new RUIN window with its own themed header: notes pinned to a board.

## 0.1.2 — 2026-10-18

- Fixed: "Binding header RUIN was attempted to be loaded more than once". Each module now has its own section under Key Bindings, and all of its bindings load.
- Your own listing now shows at the top of the board (marked "You"), so you can see exactly what others see.
- A status line says whether your listing is live, or that you're not connected to the RUIN org channel yet.

## 0.1.0 — 2026-10-18

First proof of concept.
