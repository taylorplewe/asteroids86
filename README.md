> [!IMPORTANT]
> This is the `fasm-windows` research branch, written for the [fasm g](https://flatassembler.net/) assembler, targeting **Windows.** I can successfully build the project but can't get it to run and have abandoned trying to. Please see the [main branch](https://github.com/taylorplewe/asteroids86) for running the game on Windows, and for other operating systems running on x86 like **Mac** or **Linux**, see the [`nasm-sdl`](https://github.com/taylorplewe/asteroids86/tree/nasm-sdl) branch.

In my research into various x86 assemblers, I heard some people speak highly of fasm (flat assembler), so I wanted to try it out. Luckily, I already had a large x86 project to try it on, this one. Following is my findings after re-writing the whole project for fasmg.

### Why fasmg and not fasm 1?
Honestly, mostly for [the `namespace` keyword](https://flatassembler.net/docs.php?article=fasmg_manual#2). My ideal development experience when writing assembly is to have modules (files) that all contain their own scope (for the most part). e.g., I want to write code for the player character in a file called `player.s`, and all the functions therein belonging to a scope called `player`. The syntax for calling these functions from another module would be something like `call player::update` or `call player.update`. To my pleasant surprise, fasm supports exactly this syntax. But, fasm 1 requires you to prepend every symbol in a scope with `.` for it to belong to that scope.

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
  - even macros are scoped. This was something I was seriously really impressed by. Even ca65 doesn't scope macros.
- allows including the contents of a binary file directly into the source via the `file` directive (other assemblers call this directive "`incbin`", [such as ca65](https://cc65.github.io/doc/ca65.html#ss11.72))
  - I see the benefits of MSVC's resource system, but sometimes I just want to include a little graphic or something and don't want to fuss with a whole other build step.
- slightly more capable/flexible repeat, iterate, looping directive syntaxes
- *significantly* more capable/flexible macro system, which is one of fasm's selling points, although I must say it's quite a lot, and I don't see myself using most of it; and I wonder how much of that hurts the compilation speed (will get to that in a sec.) I didn't use any of the bells & whistles for asteroids86, just simple parameter passing & substitution, which pretty much all assemblers have.
- there's something beautifully simple about just declaring the `format` and `entry` at the top of the source, and throwing `fasm.exe` at it and it knows what to do, rather than pass command line options and have those saved in a build script somewhere. (This is one of fasm's [design principles](https://flatassembler.net/docs.php?article=design). See "3. Same Source, Same Output")

### In what ways is MASM better than flat assembler?
By far the biggest one is **compilation speed**.

Upon re-writing the whole project for fasmg, and getting it to compile with no errors, it takes fasmg a whopping **6 1/2 seconds** (6,500 ms) to assemble. It only takes MASM about 200 ms.

(Note that this speed is NOT affected by including `win64a.inc`. I removed all references to windows anything and the compilation speed was exactly the same.)

Apart from this, there are some other upsides.
- MASM also produced a *smaller* output binary compared to fasmg--**40 KB** compared to **49 KB**.
  - why exactly this is I'm curious of. Does the resource system do compression for you?
- sane struct definition syntax
  - fasmg's struct definition syntax is rather bizarre. It's usable, and flexible, but just to define simple structs that behave the way you'd expect takes some macro'ing. In fact, "structs" are just macros to fasmg; they even refer to them as ["labeled macroinstructions"](https://flatassembler.net/docs.php?article=fasmg_manual#9) and not "structs" (though the directive is `struc`.)
  - MASM makes it dead easy to define a list of structs: `points Point {5, 6}, {1, 3}, {1, 5}`. With fasm, I had to do `points:` followed by a bunch of dummy struct definitions `._0 Point 5, 6`, etc.

## Building
```sh
fasmg src/main.s bin/asteroids86.exe -i "include 'fasm2.inc'"
```
OR (in Powershell)
```powershell
.\build.ps1
```
