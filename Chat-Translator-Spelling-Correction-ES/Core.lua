-- Chat-Translator-Spelling-Correction-ES - Core.lua
-- Conecta el corrector a Chat-Translator SIN cambiar ningún archivo suyo: envuelve ChatTranslator.Engine.Translate
-- (todos los módulos de Chat-Translator llaman a la traducción por ese campo).
--
-- Español -> inglés (lo que escribes, y las líneas de otros hispanohablantes para quien lee en inglés):
--   1. Data/Corrections.lua y las reglas de contexto ("haber si" -> "a ver si") se aplican a la línea entera;
--   2. se traduce la línea; las palabras que el diccionario no reconoció pasan por Spell.lua;
--   3. si se corrigió alguna, la línea corregida se traduce otra vez;
--   4. Grammar.lua arregla la "a" personal ("kill to the boss" -> "kill the boss").
-- Inglés -> español (lo que lees): las siglas de Data/Siglas.lua entran en el diccionario del paquete
-- ChatTranslator_esES cuando se carga.
local ADDON, ns = ...
local CT = ChatTranslator
if not (CT and CT.Engine and CT.Engine.Translate and CT.Utf8 and CT.Data) then return end
if CT.Engine.SpellESInstalled then return end
CT.Engine.SpellESInstalled = true

local Engine, Utf8, Data, Spell = CT.Engine, CT.Utf8, CT.Data, ns.Spell
local find, gsub, upper = string.find, string.gsub, string.upper

local DEFAULTS = { enabled = true, siglas = true, revision = true }

local function DB()
  if type(ChatTranslatorSpellESDB) ~= "table" then ChatTranslatorSpellESDB = {} end
  local db = ChatTranslatorSpellESDB
  for k, v in pairs(DEFAULTS) do if db[k] == nil then db[k] = v end end
  return db
end
ns.DB = DB

local function Print(msg)
  local frame = rawget(_G, "DEFAULT_CHAT_FRAME")
  local text = "|cff33ccffCorrector ES:|r " .. msg
  if frame and frame.AddMessage then frame:AddMessage(text) else print(text) end
end

---------------------------------------------------------------------------------------------------
-- Diccionario: aplicar y deshacer
---------------------------------------------------------------------------------------------------
local applied = setmetatable({}, { __mode = "k" })   -- D -> { enSlang = {clave = valor original}, ... }
local NONE = {}                                       -- marca "la clave no existía"

local function set(D, tbl, k, v, saved)
  if saved[k] == nil then
    local old = D[tbl][k]
    saved[k] = (old == nil) and NONE or old
  end
  D[tbl][k] = v
end

local function restore(D, tbl, k, saved)
  local old = saved[k]
  if old == nil then return end
  if old == NONE then D[tbl][k] = nil else D[tbl][k] = old end
  saved[k] = nil
end

function ns.ApplyPack(D)
  if type(D) ~= "table" or type(D.enSlang) ~= "table" or type(D.enPhrases) ~= "table" then return end
  local st = applied[D]
  if not st then st = { enSlang = {}, enPhrases = {}, slang = {}, phrases = {} }; applied[D] = st end
  local db = DB()
  for k, v in pairs(ns.ES_SLANG) do
    if db.enabled then set(D, "slang", k, v, st.slang) else restore(D, "slang", k, st.slang) end
  end
  for k, v in pairs(ns.ES_PHRASES) do
    if db.enabled then set(D, "phrases", k, v, st.phrases) else restore(D, "phrases", k, st.phrases) end
  end
  for k, v in pairs(ns.EN_ADD) do
    if db.enabled then set(D, "enSlang", k, v, st.enSlang) else restore(D, "enSlang", k, st.enSlang) end
  end
  for k, v in pairs(ns.EN_PHRASES) do
    if db.enabled then set(D, "enPhrases", k, v, st.enPhrases) else restore(D, "enPhrases", k, st.enPhrases) end
  end
  for k, v in pairs(ns.EN_EXPLAIN) do
    if db.enabled and db.siglas then
      set(D, "enSlang", k, v, st.enSlang)
    elseif not ns.EN_ADD[k] or not db.enabled then
      restore(D, "enSlang", k, st.enSlang)
    end
  end
  st.on = db.enabled
  st.siglas = db.siglas
end

local function ensurePack()
  if not Data.IsComplete("es") then return nil end
  local D = Data.Get("es")
  local st = applied[D]
  local db = DB()
  if not st or st.on ~= db.enabled or st.siglas ~= db.siglas then ns.ApplyPack(D) end
  return D
end

---------------------------------------------------------------------------------------------------
-- Español -> inglés
---------------------------------------------------------------------------------------------------

-- La corrección con las mayúsculas de la palabra escrita: "KIERO" -> "QUIERO", "Kiero" -> "Quiero".
local function keepCase(typed, rep)
  if #typed > 1 and not find(typed, "%l") and find(typed, "%u") then return upper(rep) end
  if Utf8.IsUpperFirst(typed) then return Utf8.UpperFirst(rep) end
  return rep
end

local cache, cacheSize = {}, 0
local function correctWord(w, D)
  local c = cache[w]
  if c == nil then
    local fix, how = Spell.Correct(w, D, Utf8)
    c = fix and { fix, how } or false
    if cacheSize > 3000 then cache, cacheSize = {}, 0 end
    cache[w] = c
    cacheSize = cacheSize + 1
  end
  if c then return c[1], c[2] end
  return nil
end

-- Una palabra que el corrector automático puede tocar: no es inglés, no es nombre de jugador, no es sigla en
-- mayúsculas y no es un nombre propio en mitad de la frase.
local function eligible(tok, w, D, isFirst)
  if D.enSlang[w] or D.enRu[w] then return false end
  if Engine.names and Engine.names[w] then return false end
  if #tok.text >= 2 and not find(tok.text, "%l") then return false end
  if not isFirst and Utf8.IsUpperFirst(tok.text) then return false end
  return true
end

local function join(tokens)
  local t = {}
  for i = 1, #tokens do t[i] = tokens[i].text end
  return table.concat(t)
end

local function matchesAny(w, pats)
  for _, p in ipairs(pats) do if find(w, p) then return true end end
  return false
end

-- Las palabras de la línea en grupos sin puntuación entre ellas: { {tok, w}, ... } por grupo.
local function wordRuns(tokens)
  local runs, cur = {}, {}
  for i = 1, #tokens do
    local tok = tokens[i]
    if tok.kind == "word" and tok.script == "latin" then
      cur[#cur + 1] = { tok = tok, w = Utf8.Normalize(tok.text, "es") }
    elseif not (tok.kind == "sep" and not find(tok.text, "[^ ]")) then
      if #cur > 0 then runs[#runs + 1] = cur; cur = {} end   -- puntuación, número, enlace: el contexto empieza de nuevo
    end
  end
  if #cur > 0 then runs[#runs + 1] = cur end
  return runs
end

-- Devuelve traducción, stats. stats.spell = { {de, para, cómo}, ... } con las correcciones hechas.
local function esToEn(orig, text, D)
  local tokens = Engine.Tokenize(text, false, true)
  local fixes = {}
  local changed = false
  for _, run in ipairs(wordRuns(tokens)) do
    for i, it in ipairs(run) do
      local w = it.w
      local rep = ns.CORRECTIONS[w]
      local ctx = not rep and ns.CONTEXT[w]
      if ctx then
        local prev, nxt = run[i - 1] and run[i - 1].w, run[i + 1] and run[i + 1].w
        if (ctx.ifNext and nxt and ctx.ifNext[nxt]) or (ctx.ifPrev and prev and ctx.ifPrev[prev])
           or (ctx.ifNextPat and nxt and matchesAny(nxt, ctx.ifNextPat))
           or (ctx.unlessPrev and not (prev and ctx.unlessPrev[prev])) then
          rep = ctx.to
        end
      end
      if rep then
        fixes[#fixes + 1] = { it.tok.text, rep, "lista" }
        it.tok.text = keepCase(it.tok.text, rep)
        changed = true
      end
    end
  end
  local fixed = changed and join(tokens) or text
  local out, stats = orig(fixed, "es", "en")
  if #stats.unknownList > 0 then
    local unknown = {}
    for _, u in ipairs(stats.unknownList) do unknown[u] = true end
    local tokens2 = changed and Engine.Tokenize(fixed, false, true) or tokens
    local any, firstSeen = false, false
    for i = 1, #tokens2 do
      local tok = tokens2[i]
      if tok.kind == "word" and tok.script == "latin" then
        local isFirst = not firstSeen
        firstSeen = true
        if unknown[tok.text] then
          local w = Utf8.Normalize(tok.text, "es")
          if eligible(tok, w, D, isFirst) then
            local fix, how = correctWord(w, D)
            if fix then
              fixes[#fixes + 1] = { tok.text, fix, how }
              tok.text = keepCase(tok.text, fix)
              any = true
            end
          end
        end
      end
    end
    if any then
      fixed = join(tokens2)
      out, stats = orig(fixed, "es", "en")
    end
  end
  if ns.Grammar then out = ns.Grammar.PostFix(out) end
  stats.spell = fixes
  stats.corrected = fixed
  stats.changed = out ~= text
  return out, stats
end
ns.EsToEn = esToEn

---------------------------------------------------------------------------------------------------
-- El envoltorio
---------------------------------------------------------------------------------------------------
local origTranslate = Engine.Translate
ns.OrigTranslate = origTranslate

function Engine.Translate(text, fromLang, toLang)
  if type(text) ~= "string" or text == "" then return origTranslate(text, fromLang, toLang) end
  local ok, out, stats = pcall(function()
    local D = ensurePack()
    if not D or not DB().enabled then return origTranslate(text, fromLang, toLang) end
    if fromLang == "es" and toLang == "en" then return esToEn(origTranslate, text, D) end
    if fromLang == "en" and toLang == "es" then
      local o, s = origTranslate(text, fromLang, toLang)
      if ns.Revision and DB().revision and type(o) == "string" then
        local r, used = ns.Revision.Apply(o, D, Utf8)
        if r ~= o then s.revision, s.beforeRevision, o = used, o, r end
        s.changed = o ~= text
      end
      return o, s
    end
    return origTranslate(text, fromLang, toLang)
  end)
  if ok then return out, stats end
  -- un error aquí nunca puede romper el chat: se apaga el corrector en esta sesión y se traduce como antes
  DB().enabled = false
  ns.lastError = tostring(out)
  Print("error, corrector desactivado en esta sesión: " .. ns.lastError)
  return origTranslate(text, fromLang, toLang)
end

---------------------------------------------------------------------------------------------------
-- Eventos y comando /ctes
---------------------------------------------------------------------------------------------------
local CreateFrame = rawget(_G, "CreateFrame")
if CreateFrame then
  local f = CreateFrame("Frame")
  f:RegisterEvent("ADDON_LOADED")
  f:SetScript("OnEvent", function(_, _, name)
    if name == ADDON then DB() end
    if name == ADDON or name == "ChatTranslator_esES" then ensurePack() end
  end)
end

local function onOff(v) return v and "|cff00ff00activado|r" or "|cffff4444desactivado|r" end

local function Slash(msg)
  msg = gsub(msg or "", "^%s+", "")
  local cmd, rest = string.match(msg, "^(%S*)%s*(.-)$")
  cmd = string.lower(cmd or "")
  local db = DB()
  if cmd == "on" or cmd == "off" then
    db.enabled = (cmd == "on")
    ensurePack()
    Print("corrector " .. onOff(db.enabled))
  elseif cmd == "siglas" then
    db.siglas = not db.siglas
    ensurePack()
    Print("explicar siglas " .. onOff(db.siglas))
  elseif cmd == "revision" or cmd == "revisión" then
    db.revision = not db.revision
    Print("revisar el español traducido del inglés " .. onOff(db.revision))
  elseif cmd == "en" then
    if rest == "" then Print("uso: /ctes en <frase en inglés>") return end
    if not Data.Ensure("es") then Print("el paquete ChatTranslator_esES no está cargado.") return end
    local out, st = Engine.Translate(rest, "en", "es")
    if st.beforeRevision then Print("antes: " .. st.beforeRevision .. " (" .. table.concat(st.revision, ", ") .. ")") end
    Print("español: " .. out)
  elseif cmd == "prueba" or cmd == "test" or cmd == "teste" then
    if rest == "" then Print("uso: /ctes prueba <frase en español>") return end
    if not Data.Ensure("es") then Print("el paquete ChatTranslator_esES no está cargado.") return end
    local out, st = Engine.Translate(rest, "es", "en")
    for _, f in ipairs(st.spell or {}) do Print(string.format("  %s -> %s (%s)", f[1], f[2], f[3])) end
    Print("corregido: " .. tostring(st.corrected or rest))
    Print("inglés: " .. out)
  else
    Print("corrector " .. onOff(db.enabled) .. ", explicar siglas " .. onOff(db.siglas) .. ", revisión " .. onOff(db.revision))
    Print("/ctes on | off - activa/desactiva el corrector")
    Print("/ctes siglas - explicar siglas del juego (HC -> HC (heroico))")
    Print("/ctes prueba <frase> - muestra la corrección y la traducción")
    Print("/ctes revision - revisar el español traducido del inglés (dos espada -> dos espadas)")
    Print("/ctes en <frase> - traduce del inglés y muestra la revisión")
  end
end

if rawget(_G, "SlashCmdList") then
  SLASH_CTSPELLES1 = "/ctes"
  SlashCmdList.CTSPELLES = Slash
end
ns.Slash = Slash
