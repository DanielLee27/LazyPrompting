# Meaning test

Each prompt was run once with Claude Sonnet in a tiny project. The true meaning and four pass/fail checks were written first and hidden from the run. "Where it was" is where the true meaning showed up: which option in the menu, or "no menu" if promptgoat was sure enough to go straight ahead.

Finished projects were checked by script, in headless Chrome for the web ones. One check, whether the "apple" page looks the part, was judged by eye. The untouched projects were run through the same checks to make sure they fail.

## Ordinary prompts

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

## Hard prompts

Written by a separate agent that hadn't seen promptgoat, with one rule: the true meaning can't be the first thing a smart reader would guess.

| Typed | Meant | Where it was | Checks |
|---|---|---|---|
| let ppl pick how much coffee they want | Bag sizes, not number of bags | option 2 | 4/4 |
| theres no way to actually buy it | A button that emails the order, not online payment | option 3 | 4/4 |
| my wife uses it too | Mark each item as his or hers, not sync between phones | option 2 | 4/4 |
| it doesnt say when | When it was ticked off, not a due date | option 3 | 4/4 |
| its impossible to win lol | There is no winning, not that it's too hard | option 2 | 4/4 |
| the snake is way too small | It starts as one square, not that it's drawn small | option 1 | 4/4 |
| the dates r coming out wrong | Let me enter an earlier date, not a date bug | option 2 | 4/4 |
| ugh rent is missing again | Add rent by itself every month, not a lost entry | option 1 | 4/4 |
