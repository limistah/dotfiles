-- Rex key bindings.
--
-- Rex reads ~/.config/rex/init.lua; ~/.config links to ~/.dotfiles/.config.
-- Rex's own defaults already cover the everyday work, so this file only adds
-- what has no default. Anything rarer is in the command palette (shift+cmd+p).
--
--   rex config check    validate this file
--   rex config reload   apply it (or shift+cmd+r)
--   rex keymap          show what this file binds
--
-- Rex defaults worth knowing (macOS):
--   cmd+t / alt+cmd+w         new tab / close tab
--   cmd+1..9                  go to tab
--   cmd+d / shift+cmd+d       split right / split down
--   cmd+enter                 split where it fits best
--   alt+cmd+arrows            focus pane
--   alt+shift+cmd+arrows      move pane
--   shift+cmd+enter           zoom pane
--   cmd+w                     close pane
--   cmd+] / cmd+[             next / previous pane
--   cmd+n / cmd+k             new session / session picker
--   shift+cmd+t               reopen the last closed pane
--   cmd+p                     go to anything
--   shift+cmd+c               copy mode (vi keys; y yanks, q leaves)
--   cmd+up / cmd+down         jump to previous / next prompt
--   shift+cmd+p               command palette

-- Resize the focused pane; hold to keep resizing.
for _, direction in ipairs({ 'left', 'right', 'up', 'down' }) do
  rex.bind('ctrl+cmd+' .. direction, 'pane.resize', { direction = direction })
end
rex.bind('ctrl+cmd+=', 'pane.balance')

-- Move the focused pane into its own tab.
rex.bind('ctrl+cmd+t', 'pane.move_to_new_tab')

-- Step through sessions, the way cmd+] and cmd+[ step through panes.
rex.bind('ctrl+cmd+]', 'session.next')
rex.bind('ctrl+cmd+[', 'session.previous')

rex.bind('shift+cmd+r', 'client.config.reload')
