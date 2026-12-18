-- Keep only your personal keybinding overrides here. Add new bindings with
-- o.bind or replace defaults with o.rebind.

-- See current bindings and descriptions:
--   omarchy menu keybindings --print

-- To disable every Omarchy default binding, set this in
-- ~/.config/hypr/hyprland.lua before require("default.hypr.omarchy"), then add
-- only the bindings you want below:
--   omarchy_default_bindings = false

-- To disable only the preinstalled app/webapp bindings, set this in the same
-- place in ~/.config/hypr/hyprland.lua:
--   omarchy_preinstalled_bindings = false

-- Add a new binding. xdg-terminal-exec opens the default terminal.
-- o.bind("SUPER + SHIFT + R", "SSH", "xdg-terminal-exec -e ssh your-server")

-- Change an existing binding. o.rebind takes the same arguments as o.bind.
-- This example replaces the default file manager with Flea.
-- o.rebind("SUPER + SHIFT + F", "File manager", { launch = "flea" })

-- Disable a default binding without replacing it.
-- hl.unbind("SUPER + SHIFT + B")

-- Logitech MX Keys examples:
-- o.bind("SUPER + H", nil, "voxtype record toggle")
-- o.bind("SUPER + PERIOD", nil, { panel = "omarchy.emojis" })

-- Replace SUPER + SHIFT + O (was: Obsidian) with ZenNotes.
o.rebind("SUPER + SHIFT + O", "ZenNotes", { launch = "zennotes", focus = "^[Zz]en[Nn]otes$" })

-- Move dictation push-to-talk from Right Alt to Right Control so Right Alt
-- is free for Vim arrow navigation (Right Alt + h/j/k/l).
if o.dictation_installed() then
  hl.unbind("ALT + Alt_R")
  hl.unbind("ISO_Level3_Shift")
  o.bind_hold(
    "CTRL + Control_R",
    "Start dictation (push-to-talk)",
    "omarchy-dictation start",
    "Stop dictation (push-to-talk)",
    "omarchy-dictation stop",
    { ignore_mods = true }
  )
end

-- Vim-style window focus and workspace switching with ALT + SHIFT.
o.bind("ALT + SHIFT + H", "Focus on left window", hl.dsp.focus({ direction = "l" }))
o.bind("ALT + SHIFT + J", "Focus on below window", hl.dsp.focus({ direction = "d" }))
o.bind("ALT + SHIFT + K", "Focus on above window", hl.dsp.focus({ direction = "u" }))
o.bind("ALT + SHIFT + L", "Focus on right window", hl.dsp.focus({ direction = "r" }))

for workspace = 1, 10 do
  local key = "code:" .. tostring(workspace + 9)
  o.bind("ALT + SHIFT + " .. key, "Switch to workspace " .. workspace, o.workspaces.focus(workspace))
end
