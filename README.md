# promptgoat

A Claude Code skill for people who can't be bothered to write a good prompt.

Type `/promptgoat` and then anything, however badly. It works out what you probably meant, shows you a few short options, and builds the one you click. It saves before every step, so you can always go back.

```
/promptgoat it doesnt say when
```

> **Did you mean...?**
> 1. **Add a due date** • pick a day when adding • shows next to each item
> 2. **Show when added** • stamped automatically • nothing to pick
> 3. **Show when finished** • ticked items get a "done" date • automatic
> 4. **You pick, goat** • do what you think is best
>
> **Anything to add?** Just go / Add more context

## Install

In Claude Code:

```
/plugin marketplace add DanielLee27/Promptgoat
/plugin install promptgoat@promptgoat
```

Or copy the skill in by hand:

```bash
git clone https://github.com/DanielLee27/Promptgoat.git
mkdir -p ~/.claude/skills && cp -R Promptgoat/skills/promptgoat ~/.claude/skills/
```

You need [Claude Code](https://claude.com/claude-code) and git. Tested on macOS only so far.

## Use

| Type | What happens |
|---|---|
| `/promptgoat <anything>` | Options, one click, then it builds |
| `/promptgoat undo` | Back to before the last step |
| `/promptgoat redo` | Changed your mind again |
| `/promptgoat back 2` | Back to right after step 2 (`back 0` is the very start) |
| `/promptgoat log` | Every step so far, one line each |
| `/promptgoat` | Suggests what to do next |

Plain words work too: `/promptgoat nah i hate it go back`.

After each step you get a one-line summary, a few bullets, and three ready-made prompts for what to do next. If your prompt can only mean one thing, it skips the questions and does it.

## What it saves

Everything goes in a `.promptgoat` folder inside your project:

- `steps/`: the clear prompt it wrote from your messy one, for every step
- `log.md`: what changed, step by step
- `notes.md`: things worth remembering, like what you call "the page"
- `git/`: the save points, separate from your own git history

Undo covers your project files. It can't bring back ignored files (`.env`, `node_modules`), files over 20 MB, databases, or anything already deployed or sent. "You pick, goat" never deploys, spends money or sends anything without a separate click.

## Does it get what you mean?

We gave it 18 lazy prompts, each with a true meaning written down beforehand and hidden from it. Ten were ordinary. Eight were chosen because the true meaning was *not* the obvious one, like "the snake is way too small" meaning "it starts as a single square".

| | Ordinary (10) | Hard (8) |
|---|---|---|
| First guess was right | 10 | 2 |
| Right meaning was offered or done straight away | 10 | 8 |
| Finished result passed every check | 10 | 8 |

So on hard prompts, read the options. "You pick, goat" goes with the first guess.

It's a small test: tiny projects, Claude Sonnet, one run each. The prompts were written by Claude, and the clicks were made by a tester who knew the true meaning. All 18 are in [tests/RESULTS.md](tests/RESULTS.md).

## Works with

[ponytail](https://github.com/DietrichGebert/ponytail) trims how much code gets written, while promptgoat decides what gets built, so they should stack. That pairing hasn't been tested yet.

## Development

`tests/save-points.sh` checks undo, redo and back against awkward projects: nested repos, odd filenames, Git LFS rules, big files, failing hooks.
