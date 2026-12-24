# Meaning test

How often does promptgoat work out what a lazy prompt really means? Every prompt had its true meaning written down first and hidden from the run. All runs used Claude Sonnet in tiny projects.

## Hard prompts

An AI agent that hadn't seen promptgoat wrote these, with one rule: the true meaning can't be the first thing a smart reader would guess. Each was run three times. The score is how many of the three menus had the true meaning on them. Separate AI judges scored the menus without knowing which version of promptgoat wrote them.

These 16 were used to improve the skill, so they flatter it: 32 of 48.

| Typed | Meant | On the menu |
|---|---|---|
| let ppl pick how much coffee they want | Bag sizes, not number of bags | 3/3 |
| theres no way to actually buy it | A button that emails the order, not online payment | 0/3 |
| my wife uses it too | Mark each item as his or hers, not sync between phones | 1/3 |
| it doesnt say when | When it was ticked off, not a due date | 3/3 |
| its impossible to win lol | There's no way to win, not that it's too hard | 1/3 |
| the snake is way too small | It starts as one square, not that it's drawn small | 3/3 |
| the dates r coming out wrong | Let me enter an earlier date, not a date bug | 3/3 |
| ugh rent is missing again | Add rent by itself every month, not a lost entry | 1/3 |
| ppl keep asking about tuesdays | Show the date of the next Tuesday roast | 3/3 |
| the free shipping thing | The cart should say shipping is free | 1/3 |
| wish it had some color | Mark urgent items red, not a colorful page | 2/3 |
| this list stresses me out | Show one item at a time, not a calmer look | 1/3 |
| wish i could actually see my score | Keep the score on screen after dying | 3/3 |
| the food is so unfair | No food along the walls | 3/3 |
| what even is this 30 bucks food | Ask what it was for when I leave the note out | 2/3 |
| this thing makes me feel so broke | Let me log income too | 2/3 |

These 8 were kept back until the skill was finished: 18 of 24. The first version of the skill got 14 of 24 on them.

| Typed | Meant | On the menu |
|---|---|---|
| my mom ordered the wrong one lol | Say what each coffee tastes like | 2/3 |
| the questions dont open | Real questions that open when clicked | 3/3 |
| i bought milk twice lol | Warn me about duplicates | 3/3 |
| the box is too small | The tick box, not the text box | 3/3 |
| the walls suck | I can't see the walls, not that they kill me | 3/3 |
| it goes the wrong way | Wait for me to press a key first | 1/3 |
| this takes forever | Less typing, not that it's slow | 3/3 |
| the money is wrong | Euro sign, not a wrong total | 0/3 |

promptgoat asked in all 72 runs. Its first guess was right in 14 of them.

The first version also skipped the question and went for the wrong meaning in 11 of 48 runs, which is why the skill now asks by default.

## Ordinary prompts

One run each, with an earlier version of the skill. The final version was rerun on the menus only: the right meaning was offered or picked straight away in 10 of 10 again. "Where it was" is which option had the true meaning, or "no menu" if it was sure enough to go straight ahead. The finished projects were then checked by script, in headless Chrome for the web ones. One check, whether the "apple" page looks the part, was judged by eye. The untouched projects fail the same checks.

| Typed | Meant | Where it was | Checks |
|---|---|---|---|
| the numbers r wrong fix it | The cart total ignores quantity | no menu | 4/4 |
| phone is broken | The page is too wide on a phone, not the phone number in the footer | option 1 | 4/4 |
| it keeps forgetting | Todos vanish on reload | no menu | 4/4 |
| make the done ones go away | Hide ticked todos, but don't delete them | option 1 | 4/4 |
| its too hard lol | The snake starts too fast | option 1 | 4/4 |
| make it do the monthly thing | Show spending per category for a month | option 1 | 4/4 |
| it crashed again when i put the money in | `$12.50` and `1,200` crash it | no menu | 4/4 |
| get rid of the annoying thing | The newsletter popup, not the shipping banner | option 1 | 4/4 |
| nah smaller and not that color | The badge added in the step before | option 1 | 4/4 |
| make it more premium idk like apple | Calm, neutral, lots of space, same content | option 1 | 4/4 |

## Clear requests

Five requests that can only mean one thing, like "make dark roast 17 dollars", twice each. All 10 went straight through without a question. Edits were switched off for these, so they show it understood, not that the finished change works.

## Does the right click give the right result?

Three of the kept-back prompts were run all the way to a finished project. The person clicking knew the true meaning, and the result was checked by script.

| Typed | Menu | What the person did | Checks |
|---|---|---|---|
| the box is too small | had it, option 2 | clicked it | 4/4 |
| the money is wrong | had it this time, option 3 | clicked it and typed "euros" | 4/4 |
| it goes the wrong way | missed | typed "no it starts moving b4 i press anything" in Other | 4/4 |

With an earlier version of the skill, the first 8 hard prompts were also built all the way through: 32 of 32 checks.

## Not tested

Real button clicks in a live session (the clicks above were relayed as text), Windows, big projects, and running alongside ponytail.
