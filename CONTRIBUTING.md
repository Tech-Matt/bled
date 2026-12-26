# Contributing to Bled

Thanks for wanting to help. Bug reports are as useful as code, and you don't need to know Blood to write one.

## Bugs and ideas

[Open an issue](https://github.com/Tech-Matt/bled/issues/new/choose). For a bug, write down the exact keys you pressed,
what you expected and what happened instead. `bled --version` and your system help too.

For an idea, tell me what you were trying to do when you missed it. That's more useful than a finished design.

## Before you write code

The [roadmap](ROADMAP.md) shows what's planned and in which order. Work on the next milestone helps the most.

Small fixes can go straight into a pull request: a bug, a typo, a missing Vim command, a language that isn't coloured.

For anything bigger, open an issue first and wait for an answer. That goes for new features, a different look, new
dependencies, and moving a lot of code around. I may already be working on it, or I may not want it in Bled, and it's
better to find out before you spend a weekend on it.

## Setting up

You need x86-64 Linux. The packages and commands are in the README under
[Build it yourself](README.md#build-it-yourself). `tools/setup.sh` installs the exact version of Blood that Bled needs.
Newer ones probably won't work, because the language still changes a lot.

These are the checks. Run them before you open a pull request:

```sh
export PATH="$HOME/.blood/bin:$PATH" BLOOD_CC="$PWD/tools/wgpu-cc"
blood check bled.main     # does it compile? Takes a few seconds
blood test bled           # all the tests. Only start it if the check passes, or it can hang
blood build bled.main -o build/bled --release
```

Then start `build/bled` and try your change by hand. The tests don't see what's on the screen.

## Where things are

| | |
|---|---|
| `bled/vim/` | the editing engine. It knows nothing about windows or files |
| `bled/text/` | the text itself and its undo history |
| `bled/app.blood` | what's open, and what each key and click does |
| `bled/paint.blood` | draws all of that, and changes none of it |
| `bled/main.blood` | the window, the clipboard and the background tasks |
| `bled/command.blood` | every command in the menus, with its shortcut |
| `bled/*_tests.blood` | the tests |
| `vendor/` | code from Blood. Please don't change it in a pull request about something else |

## What I look for

- **One thing per pull request.** Two fixes are easier to read as two pull requests.
- **A test** for what you changed. For a bug, one that fails without your fix.
- **Vim's behaviour.** If a key exists in Vim, it should do what it does there. Say so in the pull request if it can't.
- **Speed.** Every key has to show up in the next frame. Don't read files, start programs or go through the whole text
  while handling a key.
- **Both ways of editing.** A new command needs a shortcut for people who switched Vim's keys off too.
- **A screenshot**, if it changes how something looks.

Comments say in plain words what the code does and why. If the code already says it, leave the comment out. The same
goes for messages in the editor: short, and in words that people use.

## Pull requests are between people

I expect a person to write every pull request: the description, the answers to my questions, and any comments on it. Use
simple words and tell me what you changed and why. It doesn't matter if your English isn't the best. I'd much rather
read your own words with mistakes in them than a perfect text from an AI.

AI tools are fine for the code. But you have to own what you push: read all of it, understand it, run the checks, and try
it in the editor yourself. If I ask why something is done the way it is, I want to hear it from you.

Say in the pull request if you used AI, and what for. I'll close pull requests that nobody seems to stand behind.

## Licence

Bled is under the [GPL, version 3](LICENSE). When you open a pull request, you agree to this:

- You wrote the change, or you have the right to hand it in.
- It's licensed under the GPL, version 3, like the rest of Bled.
- You keep the copyright on your part. You also allow Mattia Rizzo to release it under other licences, as part of Bled.

The last point is there so that one person can still decide about Bled's licence later, without asking everyone who ever
changed a line. Every version released under the GPL stays under the GPL.
