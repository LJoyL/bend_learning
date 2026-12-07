# Bend exercise file format

Applies to `exercises/lN_*.bend` (+ gitignored `lN_*_sol.bend`). Written
for the instructor; the student should never need to read this file.

## Structure (5 sections, in order)

1. **Header — ≤ 8 lines.** Title, "New:" syntax list, "Rules:" one-liners,
   run command. No orientation prose.

2. **Examples — 2-3, runnable, ≤ 15 lines each.** Each proves exactly one
   rule. Comments only where the compiler forces a choice (`# +r: used
   twice`). Every rule a task needs must be *demonstrated* here, never
   merely described.

3. **Tasks — ≤ 5 lines each**, under a header naming the sol file
   ("write your defs in lN_name_sol.bend"). Per task:
   what (1 line) → why it matters (1 line, about Bend/craft, never about
   the pedagogy) → locked signature(s) → expected behavior → optional
   1-line hint (a pointer, never a skeleton).
   Never: which `+` is needed, the helper def's name/shape, or a
   pre-explanation of a compiler error the student is about to hit.

4. **One file per lesson; student code is uncommitted local change.**
   No special sections or markers — the student writes defs inline
   (typically under the matching task) and uncomments task tests. The
   lesson file is committed exactly ONCE, at creation, containing zero
   student code; from then on it is never committed again. `git add` a
   lesson file only at that creation moment.
   Lesson files must stay importable: module paths can't start with a
   digit, hence `lN_` filenames.

5. **TEST harness — bottom of file.** Example prints active (they ship).
   Task test prints ship commented, with expected values inline
   (`# expect: 7`) inside a `# === TESTS BEGIN/END ===` block; the
   student uncomments as defs start existing. Harness helpers (e.g.
   `show_tree`) are marked "not part of any task".

## Instructor rules

1. **Verify before delivering.** Run the file in WSL
   (`wsl -e bash -lc "cd /mnt/d/Documents/Projects/Bend &&
   ~/.bend/bin/bend exercises/<file>"`). Test every claim made in a
   comment. The official guide itself contains errors — trust only the
   compiler.
2. **Comments describe Bend, never the exercise's construction.** A
   sentence that explains why a task is *written* a certain way gets
   deleted.
3. One new concept per lesson; everything else is old code doing new work.
4. **Reuse ≥ 1 concept from every earlier lesson in each new lesson**
   (spaced repetition) — ideally in a task the student must solve. Sol
   files can `import` past lessons directly (`lN_` names are importable).
5. Difficulty lives in the spec, not the prose: terse task, locked
   signature, exact expected output.
6. **Hints decay.** A concept already demonstrated in the examples or
   practiced in an earlier lesson gets *no* how-to hint — the student is
   expected to own that tool by now. New concepts get at most a
   one-line pointer. If a task needs help beyond that, the gap is
   discussed after the attempt, not pre-patched in a comment.
7. Ship green: run the file (student-code-free) before the one-time
   commit. Only fresh lessons, docs, and demos reach `main`.
8. **NEVER commit a lesson file that already contains student work** —
   that pushes live solutions (it happened once via a `git add -u`;
   lessons 1-2 were retro-stripped to fix it).

## Style notes (observed, compiler-tested)

- 2-space indent is canonical; `case` flat against `match` also parses.
- Annotated reusable let works in `do` blocks: `+t : Tree = Node{...}`.
- Constructors: one per line.
- A destructuring let IS a match: refused on computed values.
