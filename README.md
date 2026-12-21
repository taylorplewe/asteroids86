> [!IMPORTANT]
> This is the `fasm-windows` research branch, written for the [fasm g](https://flatassembler.net/) assembler, targeting **Windows.** I can successfully build the project but can't get it to run and have abandoned trying to. Please see the [main branch](https://github.com/taylorplewe/asteroids86) for running the game on Windows, and for other operating systems running on x86 like **Mac** or **Linux**, see the [`nasm-sdl`](https://github.com/taylorplewe/asteroids86/tree/nasm-sdl) branch.

In my research into various x86 assemblers, I heard some people speak highly of fasm (flat assembler), so I wanted to try it out. Luckily, I already had a large x86 project to try it on, this one. Following is my findings after re-writing the whole project for fasmg.

### Why fasmg and not fasm 1?
Honestly, mostly for [the `namespace` keyword](https://flatassembler.net/docs.php?article=fasmg_manual#2). My ideal development experience when writing assembly is to have modules (files) that all contain their own scope (for the most part). e.g., I want to write code for the player character in a file called `player.s`, and all the functions therein belong to a scope called `player`. The syntax for calling these functions from another module would be something like `call player::update` or `call player.update`. To my pleasant surprise, fasm supports exactly this syntax. But, fasm 1 requires you to prepend every symbol in a scope with `.` for it to belong to that scope.

For example, this:
```assembly
.update:
  lea rdi, [.item]
```
instead of what you might expect, this:
```assembly
update:
  lea rdi, [item]
```
Perhaps it's a minor gripe, and you could probably get used to it after a bit, but it seemed really annoying to me. Anyways, the new fasm g engine allows you to use `namespace player` underneath `player:` and every symbol that follows will automatically belong to the `player` scope, until `end namespace` is reached. (At the end of the day I'd really just rather have ca65's [`.scope`](https://cc65.github.io/doc/ca65.html#ss11.111) directive.)

In addition to this, the website makes it clear that fasm g is a successor to fasm 1. In fact, code & documentation refers to it as "fasm 2".

### In what ways is flat assembler better than MASM?
In short:
- allows scoping of symbols
  - whereas *all* symbols in a compilation unit belong to one global scope in MASM, fasm allows scoping rules so you can do stuff like the aforementioned `call player.update`.
- allows including the contents of a binary file directly into the source via the `file` directive (other assemblers call this directive "`incbin`", [such as ca65](https://cc65.github.io/doc/ca65.html#ss11.72))
  - I see the benefits of MSVC's resource system, but sometimes I just want to include a little graphic or something and don't want to fuss with it.
