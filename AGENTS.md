# AGENTS.md: rules for agents working in InsulinPlant

This repo is public: github.com/cacherefresh/InsulinPlant. Write everything as if
anyone can read it, because they can.

## Branches

Work flows one way: a feature branch into `development`, `development` into
`sanctuary`, and `sanctuary` is tagged for release.

```
feature/<name>  ──▶  development  ──▶  sanctuary  ──▶  tag v0.2.1
                                         └─ deploys the live site
```

- **`sanctuary` is the release branch, and it deploys.** Never commit to it
  directly. A merge into it publishes https://insulinplant.cacherefresh.io
- **`development` is where features are gathered** and tried together before a
  release.
- **Every change goes on a feature branch cut from an up-to-date
  `development`:**
  ```sh
  git checkout development
  git pull
  git checkout -b feature/<feature_name>
  ```
- **Name branches `feature/<words_joined_by_underscores>`.** Use underscores,
  not hyphens or spaces.
  - ✅ `feature/new_widget`, `feature/pitch_slide_edits`
  - ❌ `feature/new-widget`, `feature/NewWidget`, `new_widget`
- One feature per branch.
- **Agents do not push, open pull requests, merge, or tag.** Rob does. Commit
  locally and tell Rob the branch name.
- After Rob merges and deletes a branch: switch to `development`, `git pull`,
  delete the local branch, and start the next feature from there.

## Releases

1. Rob opens a pull request from `development` into `sanctuary` and merges it.
   That merge deploys the live site.
2. Rob tags the merge commit on `sanctuary`:
   ```sh
   git checkout sanctuary
   git pull
   git tag -a v0.2.1 -m "v0.2.1"
   git push origin v0.2.1
   ```
   Tags are `vMAJOR.MINOR.PATCH`. Tagged releases started at `v0.2.0`, tagged
   on `sanctuary` on January 1, 2027. `v0.1.0` refers to the old version of
   the site before the three.js animations and theme rework; it was never
   tagged. Raise the minor for new features, the patch for fixes only.
   After `v0.2.0`, the next fix-only or docs-only release is `v0.2.1`, and
   the next feature release is
   `v0.3.0`. The commands above show `v0.2.1` as an example; replace it with
   the version for the release being tagged.
3. **Back-merge `sanctuary` into `development` straight afterwards:**
   ```sh
   git checkout development
   git merge origin/sanctuary
   git push
   ```

**Why step 3 matters.** Merging a pull request writes a merge commit on the
target branch only. That commit never travels back, so without the back-merge
`sanctuary` reads as one commit ahead of `development` — and another after
every release — while the files are identical. The back-merge joins the
histories again and changes no file. If the two branches ever look out of step
by a commit that changes nothing, this is why.

## What GitHub Actions does

`.github/workflows/ci_deploy.yml`:

| When | What runs |
|---|---|
| Push to `feature/**` | Analyze, test, build |
| Pull request into `sanctuary` | Analyze, test, build (must pass before merge) |
| Merge into `sanctuary` | Analyze, test, build, then deploy to GitHub Pages at https://insulinplant.cacherefresh.io |

Note that nothing runs when a feature merges into `development`: the workflow
watches pull requests into `sanctuary` and pushes to `sanctuary` and
`feature/**` only. Run the checks locally before merging there.

**Run the same checks locally before committing:**
```sh
flutter analyze
flutter test
flutter build web --release --base-href /
```
`flutter test` renders every tab and every pitch slide at phone width (360 px) and
fails on layout overflow. Don't commit with it red.

## Content rules

- **Every number is sourced or labeled.** Add a link in `lib/data/sources.dart`,
  or mark it with `Tag.estimate()` / `Tag.claim()`. Nothing in between.
- **Don't state a person's job title unless it's verified** on a current public
  source. If it isn't, leave the title out.
- **Never guess about a company's internal state.** Turn the guess into a question.
- **No private details about anyone** (health, family, anything learned in
  confidence), and no personal contact information. The one exception Rob has
  approved is the project alias `insulinplant@cacherefresh.com`, which the
  Contact form writes to. Never publish his personal address or a phone
  number, and never add another address without asking him.
- **Personal or emotional text is Rob's to write.** Never write it for him.

  **Every human story of Rob's goes in one of these two boxes.** That covers
  his life with Type 1, his family, what the disease has cost him, why he is
  the one to do this, and anything else personal or emotional. Plain prose on
  a page is for facts and sources; a box is for him. A box always says the
  words are his and never an agent's.

  | Box | Means | Marker |
  |---|---|---|
  | **Red** | Still waiting on Rob | `RobPlaceholder` in the app, `🔴 [ROB — YOUR WORDS]` in markdown |
  | **Orange** | Rob has written it | `💬 [ROB'S OWN WORDS]` in markdown, on a pitch slide |

  The order is always the same:

  1. **Put a red box there first,** with a short prompt saying what it is for.
     Do this as soon as a page needs his story, even if he has not written it
     yet. Never leave the spot blank and never fill it in yourself.
  2. **Turn it orange when he hands you the words,** and only then. Use the
     words he gave you. Fixing his spelling, typos and obvious slips is fine;
     changing his meaning, trimming his emphasis or smoothing his voice is not.
  3. **Ask before publishing a detail about anyone but Rob.** His family and
     anyone else in a story are private people: no names, and no detail he has
     not explicitly agreed to make public.

  Rob can ask how many red boxes are left. Count `RobPlaceholder` in `lib/`
  and `🔴` in `pitch_deck/`.
- **Plant-made insulin is the mission.** Never write anything that downplays it.
- **Division of labor:** Rob's side grows the plant and extracts the insulin. Cost
  Plus Drugs does fill-finish and distribution. Don't describe Rob as doing
  fill-finish.

## Where things live

| What | Where |
|---|---|
| Acreage math and phases | `lib/data/capacity.dart` |
| Source links | `lib/data/sources.dart` |
| Page text | `lib/pages/*.dart` |
| Colours, fonts, button and card styles | `lib/theme.dart`. Pages take colours from here, never their own |
| The glass look on buttons | `lib/widgets/crystal.dart` |
| The safflower, falling petals, vial line and gene lens behind every page | `lib/widgets/safflower_backdrop.dart`. The gene cassette drawn in the lens is the real one from US 7,547,821: phaseolin promoter, oleosin, trypsin-cleavable linker, insulin. Don't change those names without a source |
| Pitch slides (the app reads these) | `pitch_deck/slide_NN_*.md`, format in `pitch_deck/README.md` |
| Private drafts (git-ignored, never commit) | `DRAFT_EMAIL_NEXT_STEPS/` |
| Governance, voting rights, mission, and public roles | `GOVERNANCE.md` |
