# DoubleTap

DoubleTap adds native double-press keyboard gestures to Kitty and Neovim.

The goal is to make a double press behave as one distinct input gesture. A
double `Ctrl-R`, for example, should invoke only its double-press mapping—not
first execute ordinary `Ctrl-R` and then execute the double mapping.

Kitty recognizes and encodes the gestures. Neovim is the first consumer and
exposes them through its existing `<2-...>` mapping notation. Both forks are
required.

## How it works

Kitty temporarily retains eligible key events while the physical gesture is
unresolved.

For a modified target such as `Ctrl-R`:

```text
Ctrl down
R down
R up
Ctrl up       -> ordinary Ctrl-R
```

A matching second press changes the result:

```text
Ctrl down
R down
R up
R down        -> double Ctrl-R
R up
Ctrl up
```

The retained first press is not sent before the double gesture.

Standalone modifiers use release-based confirmation:

```text
Shift down
Shift up
Shift down
Shift up      -> double Shift
```

Waiting for the second release prevents a double modifier action from firing
when the second press was actually intended to begin another chord.

Printable keys are unaffected. Pending gestures are resolved safely on timeout,
different input, focus changes, IME input, protocol changes and window
destruction.

## Clone

```sh
git clone --recurse-submodules https://github.com/sryeadon/doubletap.git
cd doubletap
```

## Configure

In `kitty.conf`:

```conf
double_press_interval 0.3
double_press_modifier_keys shift+ctrl+alt+super+hyper+meta
```

The interval controls how quickly the matching presses must occur. A value of
zero disables DoubleTap recognition.

`double_press_modifier_keys` controls standalone modifier gestures. On macOS,
`super` is the Command key.

Example Neovim mapping:

```lua
vim.keymap.set("n", "<2-C-r>", "<cmd>echo 'double Ctrl-R'<CR>")
```

This is an experimental extension tested on macOS with Apple Silicon.
