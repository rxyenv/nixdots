require("cs2-vulkan-fix")
require("monitors")
require("programs")
require("autostart")
require("environment")
require("look")
require("layouts")
require("inputs")
require("binds")
require("rules")

-- Noctalia generates this file after the theme is configured.
local ok, theme = pcall(require, "noctalia")
if ok then
  theme.apply_theme()
elseif not theme:find("module 'noctalia' not found", 1, true) then
  error(theme)
end
