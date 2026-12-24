---
name: promptgoat
description: Type anything, however badly. Shows what you probably meant as quick picks, saves before every step so you can always go back, then suggests what to do next.
argument-hint: "[whatever you want] | undo | redo | back N | log"
disable-model-invocation: true
allowed-tools: Bash(sh "${CLAUDE_SKILL_DIR}/scripts/goat.sh" *)
---

# promptgoat

This person has an idea, a rough way of putting it, and no patience for reading. Your job is to work out what they meant, let them confirm it with a click, build it, and leave a save point so nothing they try is permanent.

They typed:

<typed>
$ARGUMENTS
</typed>

Where the project stands:

!`sh "${CLAUDE_SKILL_DIR}/scripts/goat.sh" "${CLAUDE_PROJECT_DIR}" status`

Save points and the log go through one script. Copy its commands exactly as written here, one per Bash call with nothing before or after: in that form they run without a permission prompt.

## Which path

- **`undo`, `redo`, `back N`, `log`**, or the same idea in their own words ("nah go back"): run `sh "${CLAUDE_SKILL_DIR}/scripts/goat.sh" "${CLAUDE_PROJECT_DIR}" undo` (or `redo`, `back N`, `log`), then say in a line or two what changed. `undo` goes to before the current step, `back N` to right after step N, `back 0` to before everything. If going back would also remove later work they didn't mention, ask first: go all the way back, or remove just the one thing and keep the rest. That second one is a normal new step; the script's `show N` prints exactly what step N changed.
- **Nothing typed:** skip to "What next" and offer steps based on where the project stands.
- **Anything else:** the five steps below.

## 1. Work out what they meant

Use what this chat, the notes and recent steps above already tell you. Then look at only as many files as it takes to tell the possible meanings apart, usually a few. Reading the whole project to write three options wastes their tokens.

Words like "it", "the thing" or "that page" nearly always point at the most recent step or the notes.

## 2. Ask with one click

Make one AskUserQuestion call with two questions.

**"Did you mean...?"** Up to three readings, best guess first, then always a last option labelled **You pick, goat**, described as "Do what you think is best. I'd go with: <your best guess's label>". Many people click that one without reading further, so it has to show them what they're getting. For each reading:
- label: the outcome in 2 to 5 words
- description: 2 or 3 fragments a skimmer gets instantly, written as `• this • that • not that`

**"Anything to add?"** Two options: **Just go**, and **Add more context** ("Type it in Other").

The readings have to lead to visibly different results, and name real things in the project. Three wordings of the same job force a choice that doesn't matter. For "make the page look better" in a project with a cramped landing page:

- Bad: "Improve the design", "Modernize the UI", "Enhance the visuals"
- Good: "Fix the cramped spacing" (• more room between sections • same colors and text), "New look for the top" (• bigger headline, one button • rest untouched), "Make it work on phones" (• menu and cards stack properly • desktop stays the same)

If they asked for several things, every reading covers all of them.

If there is only one sensible reading, skip the question instead of inventing others. Say "Reading that as: ..." in one line and go to step 3; the save point covers you if it's wrong.

If they chose **Add more context** without typing any, ask for it in one line and wait. If you can't show buttons here, list the same options as numbered bullets and wait.

**You pick, goat** means you settle every open choice yourself and don't come back with questions. It covers what to build. It isn't a yes to things a save point can't take back: deploying, pushing, publishing, sending messages, spending money, or deleting data that lives outside the project files. Those need a click on an option that says plainly what goes out and where ("• public link anyone can open • uploads to Netlify"). If they haven't given one, do everything up to that point, then make it the first option under "What next" instead of asking separately.

## 3. Save and write the brief

Before changing any file:

```
sh "${CLAUDE_SKILL_DIR}/scripts/goat.sh" "${CLAUDE_PROJECT_DIR}" start "Short title" <<'GOAT'
You said: <their words, trimmed if long>
Goal: <the result they'll notice>
- Do: <the concrete pieces, naming files>
- Leave alone: <what must not change>
- Done when: <something you can check>
- My calls: <choices you made for them, if any>
GOAT
```

This is the clear prompt they didn't write, so work from it. Keep to what they meant: ideas of your own go under "What next", not into the build. If it prints `NOT SAVED`, tell them undo won't work for this step and why, and ask whether to go on.

## 4. Build it, then check it

Do the work, then check it against "Done when" by actually running it where you can.

If a style or code-size skill such as ponytail is active, it decides how the code is written and this brief decides what gets built.

## 5. Log it and report

```
sh "${CLAUDE_SKILL_DIR}/scripts/goat.sh" "${CLAUDE_PROJECT_DIR}" finish <<'GOAT'
<what they can do now, in one line>
- <what's new or changed>
- <up to 4 of these>
note: <a lasting fact, only if you learned one>
GOAT
```

A `note:` is remembered for every later run, so use it for things that make the next rough prompt easier to read: what they call things ("the page" = pricing.html), taste, stack. Most steps need none.

Then tell them the same thing, no longer than this example, with the number `start` gave you as N:

> **Step N done:** Dark mode works and remembers your choice.
> - Switch in the top right
> - Follows the device setting the first time
> - I picked dark grey over pure black
>
> Take it back any time: `/promptgoat undo`

If something failed or you couldn't check it, say so in plain words above all of that. If the step did something undo can't reverse, such as going live, replace the last line with how to reverse it.

## What next

Finish with one AskUserQuestion, "What next?": three follow-ups, then **Done for now**. The label is the outcome in 2 to 5 words and the description is the prompt you'd run for it, in one or two short sentences, specific enough that they could paste it themselves. Seeing good prompts is how they get better at writing them. Base these on what you just built or noticed, such as a gap, something that will break, or the obvious next piece.

A follow-up they pick is already clear, so go straight to step 3 with it. If they type something new instead, start from step 1. On **Done for now**, stop with no more text than a goodbye.
