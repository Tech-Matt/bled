# Roadmap

This is what has been planned for Bled until now. Keep in mind that the roadmap might change a lot
during these early days.

Each milestone is divided into smaller parts. A ticked item is finished. If it isn't in the latest release yet, it's
on the `main` branch and will be in the next one.

## 0.1: First public release (done)

The first version available for download. It contains the editor itself, support for working on whole projects, and
installers for the three supported systems.

### Editing

- [x] Vim commands, including operators, text objects, registers, macros, marks and visual modes
- [x] Aim, Hunt, Vein and Fresh blood
- [x] Multiple cursors
- [x] Standard shortcuts as an alternative to the Vim keys
- [x] An interactive tour for new users

### Projects and code

- [x] File tree, tabs, split panes, file finder and search in all files
- [x] Marks for the lines changed since the last git commit
- [x] Errors, completion, definitions, references and rename
- [x] A panel for AI agents such as Claude, Codex and Gemini

### Installation

- [x] Installers for Linux, Windows and macOS
- [x] Updates from inside the editor
- [x] Recovery of unsaved changes after a crash

## 0.2: Contributions (in progress)

This milestone prepares the project for contributions from other people. It also includes improvements to the interface
that came out of the first days of use.

### Contribution process

- [x] A contribution guide with the rules for pull requests, the use of AI tools and the licence
- [x] A template for pull requests
- [ ] Automatic checks on every pull request, which compile Bled and run all tests
- [ ] A list of issues suitable for a first contribution, each with a description of the problem and the files involved
- [ ] An overview of the source code that explains the main parts and how they work together

### Markdown

- [x] Syntax highlighting, including the code blocks inside a document
- [x] A preview next to the text, updated while typing
- [x] Formatted answers in the agent panel
- [x] LaTeX formulas in the preview and in the agent panel
- [ ] Images in the preview

### Interface

- [x] Panes, file tree and agent panel can be resized with the mouse, and panes also with the keyboard
- [ ] A more useful replacement for the key latency shown in the status bar

## 0.3: Terminal, files and sessions

This milestone adds the most important features that still require a second program next to Bled.

### Integrated terminal

- [ ] A terminal panel that runs the default shell of the system
- [ ] Support for colours, mouse input and full-screen programs
- [ ] Several terminals open at the same time
- [ ] File names and line numbers in the output that open the file at that line
- [ ] Commands started by an agent, shown in a terminal while they run

### File management

- [ ] Creating, renaming, moving and deleting files and folders in the file tree
- [ ] Deleted files are moved to the trash of the system
- [ ] Open tabs follow a file that was renamed or moved

### Search and replace

- [ ] Replacing text in all files, with a list of the changes to review before they are applied
- [ ] Search results that include unsaved changes
- [ ] Limiting a search to certain folders or file types

### Sessions

- [ ] Restoring the open files, panes and cursor positions after a restart
- [ ] A separate session for each project
- [ ] A setting to always start without the previous session

## 0.4: Blood development

This milestone extends the support for programming, with a focus on projects written in Blood. The items under "Code
assistance" also apply to other languages, if their language server supports them.

### Building and testing

- [ ] Commands to build, run and test a Blood project from the editor
- [ ] A list of test results, with links to the tests that failed and to compiler errors
- [ ] Running a single test from the line where it is written

### Code assistance

- [ ] The parameters of a function, shown while typing its arguments
- [ ] Quick fixes, which for Blood are based on `blood lint`
- [ ] Automatic imports when a suggestion is accepted
- [ ] Documentation when the mouse is over a name
- [ ] Snippets
- [ ] Formatting on request or when saving. Blood has no formatter yet, so this starts with other languages

### Blood projects

- [ ] Creating a new Blood project from the editor
- [ ] Renaming the names that Bled currently leaves alone because it can't resolve them with certainty

## 0.5: Platforms and languages

Development happens on Linux, and the versions for Windows and macOS have mostly been checked by automated tests. The aim
of this milestone is the same quality on all three systems. It depends on reports from people who use Bled on Windows and
macOS.

### Windows and macOS

- [ ] A complete test of typing, shortcuts and file handling on real computers
- [ ] Fixes for the problems reported on both systems
- [ ] Support for Intel Macs, as soon as Blood can compile for them

### Text input and fonts

- [ ] Input methods for languages such as Chinese and Japanese, with a preview of the text being composed
- [ ] Fallback fonts for characters that the selected font does not contain

### Language servers

- [ ] Tested support for C, C++, Python, TypeScript, JavaScript, Go and Zig

### Packages

- [ ] A package in the Arch User Repository
- [ ] Packages for Homebrew on macOS and winget on Windows

## 1.0: Stable release

Version 1.0 is intended for daily work. It will be released when the following requirements are met.

### Reliability

- [ ] There are no known bugs that can cause the loss of work
- [ ] Bled has been in daily use for a month without a serious problem
- [ ] Recovery after a crash is tested on all three systems

### Compatibility

- [ ] Settings files continue to work after an update
- [ ] The most used of the [missing Vim commands](https://github.com/Tech-Matt/bled/blob/main/docs/VIM.md#not-there-yet) are available, such as `gq`, `:g` and the text objects for sentences and tags

### Documentation

- [ ] Every command and every setting is documented
- [ ] A user guide for people who have never used a modal editor

## Development process

- **Milestones** are completed one at a time. Proposals for later versions are collected in the
  [issues](https://github.com/Tech-Matt/bled/issues).
- **Bug fixes** have priority over new features. A bug that causes a crash or the loss of work is fixed in a separate
  release.
- **New versions of Blood** are adopted between two milestones, because changes in the language can affect large parts of
  the code.

To propose a change to this roadmap, please [open an issue](https://github.com/Tech-Matt/bled/issues/new/choose).
