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
/plugin marketplace add DanielLee27/LazyPrompting
/plugin install promptgoat@promptgoat
```

Or copy the skill in by hand:

```bash
git clone https://github.com/DanielLee27/LazyPrompting.git
mkdir -p ~/.claude/skills && cp -R LazyPrompting/skills/promptgoat ~/.claude/skills/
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

Every test prompt had its true meaning written down first and hidden from promptgoat.

| Kind of prompt | Example | Right meaning offered, or done straight away |
|---|---|---|
| Clear | "make dark roast 17 dollars" | 10 of 10 |
| Lazy | "make the done ones go away" | 10 of 10 |
| Nasty: the obvious reading is wrong | "the box is too small", meaning the *tick box* | 50 of 72 |

- **Read the options on vague prompts.** "You pick, goat" goes with the first guess. That's usually right for lazy prompts, but it was right only 14 of 72 times on the nasty ones.
- **If none of them fit, type a few words in Other.** That beats rewording the whole prompt.

These are small tests: tiny projects, Claude Sonnet, and prompts and scoring done by AI agents. Every prompt and score is in [tests/RESULTS.md](tests/RESULTS.md).

## Works with

[ponytail](https://github.com/DietrichGebert/ponytail) trims how much code gets written, while promptgoat decides what gets built, so they should stack. That pairing hasn't been tested yet.

## Development

`tests/save-points.sh` checks undo, redo and back against awkward projects: nested repos, odd filenames, Git LFS rules, big files, failing hooks.
