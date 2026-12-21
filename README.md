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
Perhaps it's a minor gripe, and you could probably get used to it after a bit, but it seemed really annoying to me. 
