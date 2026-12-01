# Hatchery Style Guide

## Layers

- In the nexus the main fiber is `+on-file`: the switch that says which grub
  runs what. Each of its cases reads as a stepwise sequence of instructions.
- Every fiber reads as a stepwise sequence of instructions, each one at a
  single level of abstraction. A fiber that drops below its own level for a
  few lines has found a helper.
- Indirection is not a level of abstraction. The switch holds the highest
  level; each helper stands exactly one level down, and each of theirs one
  lower again. An arm that holds its caller's own level — the process moved
  behind a name — is a line to follow with no descent: the reader opens it
  and arrives where they started.
- A step is one line wherever it fits on one. A line carries a comment only
  where it needs one: a single `::` line directly above it, or a short note
  to its right where that reads cleaner. Don't number the steps; their order
  on the page is the sequence.
- A fiber calls out to pure functions and helper fibers, which consolidate
  the work one layer of abstraction down.
- A computation that is a synchronous pure function of some piece of state is
  defined as one — possibly a core with several arms manipulating that state.
- Helpers that coalesce on a theme get grouped.
- A library is what they are pulled out into when another application demands
  the same functionality — or earlier, if the group is simple and clear enough
  to stand alone and pulling it out significantly unclutters the nexus.
- A clear seam is reason enough to cut, before either side is clean. When one
  side is detail that belongs behind a library API — inessential to this file,
  made plain by the shape of that API — extract it now; the library and its
  API improve under use. Waiting for both sides to be tidy first is how the
  seam stays uncut.
- A fiber or function that works a grub the way any nexus would — not this
  app's own notion of it — eventually belongs in the io every fiber already
  holds, `/lib/fiberio`. The bar is that a nexus without it writes the same
  thing by hand. Below that bar it stays an app's own; an app's convenience
  in the io is something every nexus then carries.
- Don't maintain an HTTP endpoint for something the kernel's API already
  serves. The page reaches the namespace through peek, make, poke, cull and
  keep; an endpoint of your own over your own data is a second way to do what
  already works, with its own permissions and its own bugs.
- Data the code does not compute is a file. A declaration, a seed, a table of
  names — anything whose value is just written down — is imported beside the
  nexus, not assembled by an arm. An arm earns its place when the value is
  derived from state or chosen by a condition.
- A file says what it is in its own notation, is readable and editable without
  a compile, and diffs as the thing that changed. The same value spelled in
  Hoon makes a reader step through construction to find out what it says.
- A constant the code is built around — the set it switches on, the fixed list
  it iterates — is not that kind of data: it changes only when the code does,
  and has no notation of its own, so it stays in the code as a named arm, not a
  file. The test is whether a reader could change the value, and mean it,
  without touching the code. Named either way — a constant hidden inside the
  expression that uses it is found by no one, and written twice when two places
  need it.

## On-load

- `++ on-load` lays out the nexus's grubs as a `bole`. Read top to bottom, it
  should give the shape of the nexus and how that shape serves its function.
- One row per grub, one line, with a trailing `::` saying what it is.
- Data a row holds is built by a named helper — `(resolve-providers conf)`,
  `defaults:esp`, `(as-json:loader ...)` — not assembled inline, so the row
  stays short: the row is what, the helper is how.
- Group the rows by what they are for, each group under a one-line header
  (text, bare `::`, then the rows). Layer the groups so the nexus's own
  machinery leads and setup, observability and permissions follow — the
  reading order is the sense the reader takes away.
- Uncluttered, the bole is the nexus's anatomy: a reader learns what it is and
  does from the layout alone.
- TBD: on-load migrations — how to change a `%fall`/`%over` row when live data
  already sits under it (a changed `%fall` row prunes).

## Imports

The imports open the file — what it is built from, read before its logic. Lay
them out so the materials are legible at a glance.

- One import per line. Group them by role, each group under a one-line `::`
  header: the libraries the logic reasons with, the page's assets, the files it
  ships. A lone import needs no group.
- Each line takes a trailing `::` saying what it is or does, aligned down the
  group — the role, not the path.
- Order the groups by dependence: what the logic needs to think with first, then
  what it serves.
- `/<` for a library or built file, `/&` for a file baked in through a mark;
  `=,` exposures follow the imports they open.

## Order

- The main sequence comes first: high-level, structured, skimmable. Reading it
  is what motivates the helper core and the libraries under it.
- The helper core comes after, referenced from above.
- This is recursive: a fiber motivates its own helpers and types, so it comes
  first and they follow in the order it reaches them — the main-sequence rule
  one layer down. "Set up, define, use" is for the tight arms within a single
  core, not for a fiber and the helpers it drives.
- Smaller before larger is the baseline taste, so a few small helpers and types
  may come before the function they motivate when the whole cluster fits on one
  screen — about fifty lines — and the reader takes it in at once. Past a
  screen the motivator leads, so the reader is oriented before the descent.
- A file reads top to bottom in order, and skims top to bottom too — the
  structures and their comments alone give the shape.
- A name used before it is defined carries a hint where it is used: what you
  will find when you get there.
- So skipping ahead to a reference and coming back costs nothing. The hint
  held the thread; the detail was never needed to follow it.
- A comment sits with the thing it describes, in the order you meet them.
- Every arm clear and the file still inscrutable means the order is wrong.

## Flow

- Smaller branches first, staircase indentation.
- Separate structuring from switching. A switch selects; it does not build.
  - Give the alternatives a shape — a tagged union — so each branch produces
    one small tagged value and nothing else.
  - Assemble once, after the switch, from that shape.
  - The switch is then a table you can read down: this case, that answer.
  - Short branches keep the cases close together, a few lines apart, so the
    whole switch is visible at once. A branch that builds its result inline
    is twenty lines, and the next case is twenty lines further down.
- No functions defined inline inside another expression.
- A type local to one arm comes just before it, with room around it. A type
  shared across a section follows the fiber that motivates it, met where it is
  first used.
- Build data where it is used, when it reads in one pass. Naming a value
  you could have written in place is indirection with nothing behind it.
- A one-line arm that only renames another — `++ reply reply:web:nw` — is that
  same indirection at the arm level: call the qualified name. An alias earns
  its place only when it binds a door's sample or shortens a name used all
  over, not to save the reader a `:face`.
- The same holds for a helper that wraps a single expression used in one place:
  inline it, with a comment. A helper arm earns its name by being used more
  than once, or by lifting a genuinely lower-level chunk out of
  its caller — a fiber that drops below its level for a few lines has found a
  helper, not one that names a single line.

## Comments
### Layout

- No empty lines. A line that separates is `::`.
- A block comment ends with a bare `::` line, then the thing it describes. No
  line before it.
- A preceding block sits above an arm or a structure.
- Inline `::` lines sit inside, one before each step of multi-step work.
- A run of declarations — imports, rows — takes a trailing `::` on each line,
  aligned in a column, saying what that one is.
- Switch cases are spaced apart. Each takes a block above it like any other
  thing a comment describes — the text, then a bare `::`, then the case. A
  bare `::` alone where there is nothing to say. Cases run together are a
  wall.
- Any single line takes a trailing `::` when it needs a word and does not need
  a line of its own: one binding among many, one row in a list that is not
  obvious from its name.
- Longer than a few lines becomes bullets, or a one-sentence summary with
  notes beside the items. Break at the joints, don't wrap prose.
- A section header is a label: `::  /itinerary frontend UI - page and assets`.
  Name it, then list what is in it.

```
/&  name   ./file.ext    ::  what this one is
/&  other  ./other.ext   ::  and this one
=/  thing  (compute a b)                 ::  what it is for
::
::  +arm-name: what it is and what it does.
::
++  arm-name
  ...
  ::  why this step
  ...
  ::  why this one
  ...  ::  and an aside about this line
```

### Prose

- A block says what the thing is and what it does. Prose is fine. Arguments,
  result, purpose and common use are what it usually ends up covering, not a
  form to fill in.
- An inline line says why that step is taken.
- Explain, don't restate. A comment that paraphrases the hoon under it is
  noise.
- One line, where the thing is simply the standard pattern.
- Plain. No vague or poetic language, no hedging.
- Cut what the reader does not need here. A mechanism that matters three
  screens away does not belong in an import header.
- Leave the working-out behind. "The way every other nexus serves itself",
  "this is the standard approach", "as discussed" — that is the author
  justifying the choice to a reviewer. The reader learns nothing from it.
- No history. How the code came to be is not the reader's business: no dates,
  no incidents, no "was added to fix", no "used to", no "no longer". That
  belongs in the commit.
- Plans and TODOs are fine. Say plainly what is missing or coming.
- The exception is a scar: a shape forced by a specific pressure, where a
  reader who did not know would undo it. Say what the pressure is and what
  not to do. The test is whether removing the context makes the code
  dangerous to change.
- An example drawn from something that actually happened gets generalised
  until it is no longer that event: the lesson without the anecdote.
- Incomprehensible to someone who did not write it means wrong.
- The test: could someone six months from now understand what this does and
  why it is shaped this way, knowing nothing about when or how it was written?

### Header

The comment at the top of the file is read first, and gives the whole shape
before any code. It is the one block allowed to run long.

- Open with a one-line title: what the file is.
- Then orient the reader: what it does, the few shapes they need to follow it
  (the request and the answer, the state it keeps), and the contract — how the
  outside uses it, and why the hard choices are the way they are.
- Enough to read the code without surprise, no more. A mechanism only one arm
  needs stays with that arm, not the header.
- The Prose rules still hold: plain, no history, explain don't restate.

## Deprecated

- `+rise-wait` does nothing. `prod` is always `~`, so every call falls
  straight through. It reads like crash recovery, which is why it survives.
  Drop the line; don't add new ones.
- `nex-road:io` is deprecated. A fiber that reaches a grub off its own case
  builds the road through a `+walk` arm on its own `+fc` core (see Canonical),
  keeping the depth-from-`here` logic local instead of in the io. Migrate the
  callers; don't add new ones.
- A hardcoded relative road — a depth literal like `[%| 1 %& / 'file']` — is
  deprecated for the same reason: the depth is written by hand, so it silently
  breaks the moment the grub moves to another level. Build the road through
  `+walk` on `+fc`, which takes the depth from `here`. This holds for a request
  fiber serving HTTP too: it reaches the nexus's own files with `+walk` like
  any other fiber, so neither a depth literal nor an absolute `here:sh` road is
  needed. Migrate the callers; don't add new ones.

## Canonical

The settled way to do a common thing. Reach for these; a hand-rolled version
beside one of them is the thing to change, not a thing to add to. What
`/lib/fiberio` or a canonical library already provides is not re-rolled.

- JSON is read and written through `+jo` in `/lib/json-utils`: `get` `got`
  `gut` for a value by path, `deg` `dog` `dug` with a `dejs:format` reparser
  for a typed read, `put` `del` `mar` `gas` to build.
- A failure you understand is handled where it happens — a mark checked before
  the cast, a `~` for an absent field. `+mole` and `+mule` are for running code
  whose failure you cannot scope — arbitrary input, a gate you did not write —
  not a blanket catch over code you could have reasoned about.
- A fiber that needs to know where or what it is — its position in the nexus
  (`here`, the rail) or the mark of the grub it runs on (`blot`) — takes them
  from the on-file args, never from an absolute path (a nexus cannot assume
  where the shell mounted it). Collect such fibers into an `+fc` ("on-file
  core") door sampled on those args, `|_ [here=rail:tarball =blot:tarball]`,
  which on-file binds once — `=/ fc ~(. fc [rail blot])` — and calls as
  `arm:fc`. For a fiber that reaches a grub off its own case, give `+fc` a
  `+walk` arm — `|=(=lane:tarball [%| (lent path.here) lane])` — and build
  every road as `(walk <lane>)`: the ups come from `here`, so it is right
  wherever the fiber runs, no depth literals. Only fibers that need the
  context go in `+fc`; pure helpers stay out.

## Aligning Existing Code

Bringing code into this guide is a pass that moves structure and keeps
behavior — a refactor, not a rewrite. It runs outside-in: fix the shape before
the surface, because the big illegibilities hide at the top of the hierarchy,
and a comment perfected on a line a later restructuring deletes is wasted.

- Read the whole thing first, inside and out. The will and intention of the
  nexus is held by the whole; you cannot place the top level right without
  having seen all of it.
- Get the top level right first: on-load and on-file, at the right level of
  abstraction, until the will of the whole nexus is articulated from them
  alone. Settling them rewrites what sits below, so they come before anything
  underneath.
- Behavior is the invariant. Every adjustment compiles and does the same thing,
  and each is tested to prove it inert — you are moving where the seams fall,
  not what the machine does.
- The exception is a bug. When an adjustment uncovers behavior that betrays the
  nexus's intention, follow the intention and fix it. The will of the whole is
  what the pass preserves; exact behavior is its proxy only until the two
  diverge.
- Then descend. Each helper and library is its own machine: clean it by this
  same process — its own top level first, the same tested, behavior-preserving
  steps. The seam rule recursed, one layer down.

Within each machine the pass runs in this order:

- Structure first (Layers, On-load). Does each on-file case read as its own
  process, or delegate it to a one-call arm? Does on-load read as the nexus's
  anatomy? Is the data model sound? The largest levers are here.
- Then the canonical patterns. Drop the deprecated, reach for the settled way —
  `+fc`/`walk` for roads, `+jo` for json, the earned affordances.
- Then order and grouping — arms in reach order, grouped by what drives them.
- Then flow — the switch structure, no functions inline, data built where used.
- Then comments and docs — the header accurate, one note per step, no claim the
  code does not keep.
- Nits last — whitespace, a redundant `::`. Swept up in passing, never the entry
  point. Start a pass on a stray space and you never reach the shape.
- Take the first issue in this order, not the first in line order. Fix it, then
  read again from the top — a structural change rewrites what sits below it.

## Outside In

- Grubbery grows from the outside. A new power begins as an app at the edge
  reaching for something it does not yet have, following an intention; the
  reach makes demands of the shell and the kernel beneath it.
- What proves fundamental is pushed inward and distilled. A concern that every
  app at the edge turns out to share stops being the edge's — it settles into
  the shell, then the kernel, smaller and sharper for being shared.
- So grubbery is read from the outside in — one of the primary ways, and how
  most will first meet it, because the edge motivates the why of the shell and
  the kernel. The edge is where intention is legible; the inside is what the
  edge's demands distilled into. To understand a kernel power, read what the
  apps asked of it.
- The outside must make its interface to the inside legible — warts and all. It
  does not hide a rough edge or paper over a seam. It clarifies, groups and
  layers the demand so plainly that healing the wart becomes almost obvious —
  the fix it is asking for already visible in its shape.
- Clarify, distill and compress what is there — but never hide. Compression
  that puts a thing out of sight is not clarity; it is the loss of it.
- Compress only as far as understanding holds. When a thing cannot be made
  smaller without going vague — without leaving the reader a sense of something
  missing — stop compressing and clarify instead.
- This clarification is what makes the latent seams visible. A demand stated
  plainly shows where it wants to be cut; a seam hidden in a tangle is obvious
  once the tangle is named. Clarity is how the next cut reveals itself.

## Process and Emergence

- Start with a small, concrete objective.
- Build the smallest thing that produces a visible result — something you can
  see, log or assert. Not scaffolding towards a result.
- Look at what it did, not at what it was supposed to do.
- Let that change the objective, then go again. The objective is refined by
  what you learn; it is not a plan being carried out.
- One behaviour per step. Nothing dead, nothing deferred, nothing wired in
  before it has run on its own.
- State what you believe before you test it, so the test can prove you wrong.
- Cut and elaborate at the joints that show up under use:
  - the logic is written twice
  - you cannot name it in a few words, because it does more than one thing
  - the step is lower-level than the lines around it
- Don't write a helper arm for a caller that does not exist yet.
- Make it work before making it read. But a stepwise unfolding process
  preserves far more legibility than a blind random walk, so there is
  usually less to go back and fix than you expect.

## Libraries

- A library groups helpers under one purpose; the purpose is the test of
  belonging. There are two kinds.
- Affordances are pure: the operations that make one data structure usable for
  its purpose — read it, build it, transform it — often a core or door bound to
  the structure so its arms share it without passing it each time. A builder is
  not a kind of its own. Building a structure is one of its affordances; the
  arm that assembles it sits with the arm that reads it.
- Orchestration is fibers: one multi-step asynchronous process driven toward a
  single intention. It sits on the affordances beneath it, and breaks out
  helper fibers so each level holds one abstraction — a fiber's own descent,
  one layer further out.
- Which library a helper lands in, and when one splits off another, is the seam
  rule recursed. The construction a process passes around and the helper fibers
  it drops to both stay with it until either is written twice, outgrows a name,
  or becomes something another library would reach for — then cut out into its
  own library, affordances or orchestration, beneath the one it came from. A
  library cuts libraries; no kind has a rule of its own, the joints decide.
- The name is the purpose, plainly: what it works on, or what it is for. A
  reader meeting the import knows what kind of thing is inside. The name is
  never how the file came to be — what was copied, what was shared — which says
  what produced the file, not what it does. A name that fits one of several
  things in a file is the file saying it is two.
- The junk drawer is the failure: helpers swept together because the same
  nexuses held them, under a name taken from the loudest. The joints of Process
  read at the scale of a file — it cannot be named in a few words, its arms sit
  at unrelated levels, no two of them touch the same structure or the same
  process. Cut along those, and each piece takes a name that fits.

## Marks

- A mark is a type and the conversions that carry it to and from other types.
  It declares a shape and how that shape crosses to another; it holds no
  business logic — that stays in fibers and libraries.
- Start generic. /mime, /txt and /json accept any shape, so they are where a
  grub begins, before its shape is known. Reach for them until the shape
  stabilises.
- Introduce a specific mark when the shape has hardened and you want it
  enforced. A specific mark is a validation boundary: data entering the
  namespace under it is checked against its type, where a generic mark would
  have taken anything. Specialising a mark moves validation out of every reader
  and into the namespace, once.
- Convert at the boundary and store the specific type. Read the generic mark a
  request arrives as, convert to the hardened mark to keep it, so everything
  downstream reads a validated value and never re-parses.
- A mark that production data outlives, and whose shape will change, carries
  its version in its type — a tagged union over the shapes it has had. A mark
  expected to change without a version will strand its own data.
- It expands only by adding a version, never by changing one in place. Any
  shape change — even a single new field — is a new version in the union; the
  versions it has had stay frozen, so every value ever written still loads, and
  the reader widens to the new shape deliberately.
- A mark carries conversions to the common types it is read as — /mime above
  all, so it can be served over HTTP; /json for an API; /txt where a person
  reads it. The conversion is part of the mark's contract, not the caller's
  problem.
- Conversions compose. When a mark's /mime is really json or text under the
  hood, build it from the mark's own /json or /txt conversion, not a second
  copy of the serialising logic. Each representation has one source of truth,
  reused.
- When a mark's conversion or manipulation logic outgrows a thin declaration,
  pull it into a library dedicated to that type — an affordance over the type
  (see Libraries). The mark stays a declaration and delegates; the library does
  the work and improves under use.
