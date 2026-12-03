-- Automagically™ recompile Karabiner's configs using Goku
local gokuBin = hs.fs.attributes('/opt/homebrew/bin/goku') and '/opt/homebrew/bin/goku' or '/usr/local/bin/goku'
gokuWatcher = hs.pathwatcher.new(os.getenv('HOME') .. '/.config/karabiner.edn/', function()
    output = hs.execute(gokuBin)
    hs.notify.new({ title = 'Karabiner Config', informativeText = output }):send()
end):start()

-- Automagically™ reload Hammerspoon's configs
hs.loadSpoon('ReloadConfiguration')
spoon.ReloadConfiguration:start()
hs.notify.new({ title = 'Hammerspoon', informativeText = 'Config loaded' }):send()

-- hs.loadSpoon('Hyper')
-- hs.loadSpoon('Helpers')

-- -- Use `osascript -e 'id of app "Slack"'` to find the ID of an app
-- slack = 'com.tinyspeck.slackmacgap'
-- discord = 'com.hnc.Discord'
-- bear = 'net.shinyfrog.bear'
-- intellij = 'com.jetbrains.intellij'
-- fellow = 'com.electron.fellow'

-- hyper:app(slack)
--     :action('open', {
--         default = combo({ 'cmd' }, 'k'),
--     })

-- hyper:app(discord)
--     :action('open', {
--         default = combo({ 'cmd' }, 'k'),
--     })

-- hyper:app(bear)
--     :action('open', {
--         default = alfredWorkflow('com.drgrib.bear', 'search bear'),
--     })

-- hyper:app(intellij)
--     :action('open', {
--         default = combo({ 'cmd', 'option' }, 'o')
--     })

-- hyper:app(fellow)
--     :action('open', {
--         default = combo({ 'cmd' }, 'k')
--     })

-- hyper:app('fallback')
--     :action('open', {
--         default = combo({ 'cmd' }, 'p'),
--     })

-- -- Quick 👋 reaction in Slack
-- hyper:app(slack)
--     :action('slack-rw-wave', {
--         default = chain({ keys('+:wave:'), key('return') })
--     })

-- Herdr: mouse back/forward buttons -> F18/F19, which ~/.config/herdr-app/keys.json binds to
-- my-agents.back / my-agents.forward (focus history). Only while Herdr is frontmost; other apps get the buttons as usual.
local herdrNavKeys = { [3] = 'f18', [4] = 'f19' } -- otherMouse button numbers: 3 = back (button4), 4 = forward (button5)
herdrMouseNav = hs.eventtap.new({ hs.eventtap.event.types.otherMouseDown, hs.eventtap.event.types.otherMouseUp }, function(event)
    local key = herdrNavKeys[event:getProperty(hs.eventtap.event.properties.mouseEventButtonNumber)]
    local app = hs.application.frontmostApplication()
    if not key or not app or app:bundleID() ~= 'dev.herdr.app' then return false end
    if event:getType() == hs.eventtap.event.types.otherMouseDown then hs.eventtap.keyStroke({}, key, 0) end
    return true -- swallow both down and up so Herdr never sees the raw button
end):start()
