-- Prueba de estrés: errores de tecleo aleatorios en palabras comunes del chat.
-- Ejecutar: python tests/runlua.py tests/stress.lua <pasta do ChatTranslator-0.9.5> <pasta deste projeto>
-- Mide: corrigió bien / corrigió a otra palabra (error) / la dejó como estaba.
local ctRoot, projRoot = arg[1], arg[2]
local ADDON = "Chat-Translator-Spelling-Correction-ES"
local function run(path, ...) local f = assert(loadfile(path)); return f(...) end
local ns = {}
for _, file in ipairs({ "Core/Namespace.lua", "Locales/Locale.lua", "Core/Utf8.lua", "Core/Script.lua", "Core/Engine.lua" }) do
  run(ctRoot .. "/ChatTranslator/" .. file, "ChatTranslator", ns)
end
local packDir = ctRoot .. "/ChatTranslator_esES/"
for line in io.open(packDir .. "ChatTranslator_esES.toc"):read("*a"):gmatch("[^\r\n]+") do
  if not line:find("^#") and line:find("%.lua%s*$") then run(packDir .. line:gsub("\\", "/"):gsub("%s+$", ""), "x", {}) end
end
local mine = {}
for _, f in ipairs({ "Spell.lua" }) do run(projRoot .. "/" .. ADDON .. "/" .. f, ADDON, mine) end

local CT = ChatTranslator
local D, Utf8, Spell = CT.Data.Get("es"), CT.Utf8, mine.Spell

local WORDS = {
  "quiero", "necesito", "alguien", "grupo", "mazmorra", "llave", "gracias", "mañana", "gente", "hermandad",
  "sanador", "tanque", "murió", "volver", "esperar", "comprar", "vender", "misión", "difícil", "fácil",
  "montura", "nadie", "siempre", "también", "ahora", "después", "porque", "cuando", "ayudar", "entrar",
  "salir", "dinero", "oro", "jugador", "personaje", "equipo", "arma", "escudo", "poción", "comida",
  "jefe", "primero", "segundo", "rápido", "despacio", "cuidado", "izquierda", "derecha", "delante", "detrás",
  "empezar", "terminar", "invitar", "aceptar", "reclutando", "temporada", "semana", "bueno", "verdad",
  "conseguir", "mentira", "problema", "seguro", "mejor", "peor", "nivel", "talento", "hechizo", "banda",
}

local ALPHA = "abcdefghijklmnopqrstuvwxyz"
local function chars(w) local t = {} for c in w:gmatch("[%z\1-\127\194-\244][\128-\191]*") do t[#t + 1] = c end return t end
local function typo(w)
  local cs = chars(Utf8.StripAccents(w))         -- quien escribe rápido también olvida la tilde
  local n, k = #cs, math.random(4)
  local i = math.random(n)
  if k == 1 and n > 4 then table.remove(cs, i)                                         -- olvidó una letra
  elseif k == 2 and i < n then cs[i], cs[i + 1] = cs[i + 1], cs[i]                      -- invirtió dos
  elseif k == 3 then local r = math.random(26); cs[i] = ALPHA:sub(r, r)                -- tecla equivocada
  else table.insert(cs, i, cs[i]) end                                                   -- letra repetida
  return table.concat(cs)
end

local function measure(quiet)
  math.randomseed(tonumber(arg[4]) or 42)
  local right, wrong, none, skipped = 0, 0, 0, 0
  local wrongList = {}
  for _ = 1, 2000 do
    local w = WORDS[math.random(#WORDS)]
    local t = typo(w)
    local key = Spell.RealKey(D, t, Utf8)
    if key then
      skipped = skipped + 1                         -- el error es otra palabra que existe: ningún corrector lo sabe
    else
      local fix = Spell.Correct(t, D, Utf8)
      if not fix then none = none + 1
      elseif Utf8.StripAccents(fix) == Utf8.StripAccents(w) then right = right + 1
      else
        wrong = wrong + 1
        if #wrongList < 25 then wrongList[#wrongList + 1] = t .. ">" .. fix .. " (era " .. w .. ")" end
      end
    end
  end
  local total = right + wrong + none
  if quiet then return right, wrong, none end
  print(string.format("errores de tecleo probados: %d (más %d que se convirtieron en otra palabra válida)", total, skipped))
  print(string.format("corrigió bien:       %4d  (%.0f%%)", right, 100 * right / total))
  print(string.format("corrigió mal:        %4d  (%.0f%%)", wrong, 100 * wrong / total))
  print(string.format("la dejó como estaba: %4d  (%.0f%%)", none, 100 * none / total))
  print("ejemplos de corrección errónea:")
  for _, s in ipairs(wrongList) do print("  " .. s) end

  return right, wrong, none
end

if arg[3] == "sweep" then
  local base = {}
  for k, v in pairs(Spell.W) do base[k] = v end
  local results = {}
  for _, weight in ipairs({ 1, 2, 3 }) do
    for _, margin in ipairs({ 1, 2, 3, 4 }) do
      for _, first in ipairs({ 0, 3, 6 }) do
        for k, v in pairs(base) do Spell.W[k] = v end
        Spell.W.weight, Spell.W.margin, Spell.W.first = weight, margin, first
        local r, w, n = measure(true)
        local t = r + w + n
        results[#results + 1] = { r / t, w / t, string.format("weight=%d margin=%d first=%d", weight, margin, first) }
      end
    end
  end
  table.sort(results, function(x, y) return (x[1] - 3 * x[2]) > (y[1] - 3 * y[2]) end)
  for i = 1, 10 do
    local x = results[i]
    print(string.format("%-28s bien %.1f%%  mal %.1f%%", x[3], 100 * x[1], 100 * x[2]))
  end
else
  measure(false)
end
