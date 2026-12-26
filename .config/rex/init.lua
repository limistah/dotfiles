-- Rex key bindings.
--
-- Rex reads ~/.config/rex/init.lua; ~/.config links to ~/.dotfiles/.config.
-- The layout mirrors ~/.tmux.conf: press the prefix (ctrl+a), then the key
-- tmux would take. Rex's own cmd+ defaults are left untouched.
--
--   rex config check    validate this file
--   rex config reload   apply it (or: prefix, then r)
--   rex keymap          show what every key does now
--   rex actions         list every bindable action (add -C <client> for app ones)

local prefix = 'ctrl+a'

--- Bind `key` pressed after the prefix.
---@param key string
---@param action string
---@param args table|nil
local function p(key, action, args)
  rex.bind(prefix .. '>' .. key, action, args)
end

-- The prefix now starts sequences, so prefix twice sends a real ctrl+a
-- (shell beginning-of-line, or a nested tmux).
p('ctrl+a', 'pane.send_key', { key = 'ctrl+a' })

-- Reload config (tmux: bind r source-file).
p('r', 'client.config.reload')

-- Command palette (tmux: prefix : command prompt).
p('shift+;', 'client.palette.toggle')

-- Splits ---------------------------------------------------------------------
-- tmux: bind | split-window -h / bind - split-window -v, plus the stock % and ".
p('shift+\\', 'pane.split', { direction = 'right' }) -- |
p('-', 'pane.split', { direction = 'down' })
p('shift+5', 'pane.split', { direction = 'right' }) -- %
p("shift+'", 'pane.split', { direction = 'down' }) -- "

-- Pane focus -----------------------------------------------------------------
-- tmux: bind h/j/k/l and arrows select-pane.
-- (Your tmux.conf later rebinds prefix k to kill-window, so k never focused
-- up there; here k focuses up and & closes the tab, as in stock tmux.)
local directions = {
  h = 'left',
  j = 'down',
  k = 'up',
  l = 'right',
  left = 'left',
  down = 'down',
  up = 'up',
  right = 'right',
}
for key, direction in pairs(directions) do
  p(key, 'pane.focus', { direction = direction })
end
p('o', 'pane.focus_next')

-- Panes ----------------------------------------------------------------------
p('x', 'pane.close')
p('z', 'pane.zoom')
p('=', 'pane.balance')
p('shift+1', 'pane.move_to_new_tab') -- !  (tmux: break-pane)
p('shift+2', 'pane.move_to_tab') -- @  (tmux: join-pane; Rex asks which tab)
p('[', 'pane.copy_mode.enter')

-- Tabs (tmux windows) --------------------------------------------------------
p('c', 'client.tab.new')
p('n', 'client.tab.next')
p('p', 'client.tab.previous')
p(',', 'client.tab.rename')
p('shift+7', 'client.tab.close') -- &
for i = 1, 9 do
  p(tostring(i), 'client.tab.goto', { index = i })
end
p('0', 'client.tab.goto', { index = -1 }) -- last tab

-- Sessions -------------------------------------------------------------------
p('s', 'session.switch')
p('shift+t', 'session.switch') -- tmux: T opened the sesh picker
p('shift+4', 'session.rename') -- $
p('shift+9', 'session.previous') -- (
p('shift+0', 'session.next') -- )

-- Resize mode ----------------------------------------------------------------
-- prefix, then R; h/j/k/l or arrows resize (shift for bigger steps);
-- escape, enter or q leaves.
rex.mode('resize', { exclusive = true })
p('shift+r', 'client.mode.enter', { name = 'resize' })
for key, direction in pairs(directions) do
  rex.bind('resize/' .. key, 'pane.resize', { direction = direction })
  rex.bind(
    'resize/shift+' .. key,
    'pane.resize',
    { direction = direction, amount = 15 }
  )
end
rex.bind('resize/=', 'pane.balance')
rex.bind('resize/escape', 'client.mode.exit')
rex.bind('resize/enter', 'client.mode.exit')
rex.bind('resize/q', 'client.mode.exit')
