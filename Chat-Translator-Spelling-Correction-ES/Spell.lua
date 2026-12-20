-- Chat-Translator-Spelling-Correction-ES - Spell.lua
-- Corrector ortográfico del español, en Lua 5.1 puro (sin API de WoW).
-- Recibe una palabra que el diccionario de Chat-Translator no conoce y devuelve la grafía correcta, o nil.
-- Solo acepta una corrección que exista en el propio diccionario del paquete ChatTranslator_esES (D), así que
-- nunca inventa palabras. Orden de los intentos, del más seguro al más arriesgado:
--   1. reglas fonéticas     "kiero" -> "quiero", "aser" -> "hacer", "nesesito" -> "necesito", "cansao" -> "cansado"
--   2. palabras pegadas     "aver" -> "a ver"
--   3. un error de tecleo (distancia de edición 1: letra de más, de menos, cambiada o invertida),
--      con preferencia por teclas vecinas en el teclado español: "nececito" -> "necesito"
-- Si dos palabras distintas empatan, no corrige nada.
local _, ns = ...
local Spell = {}
ns.Spell = Spell

local sub, find, gsub, gmatch, concat = string.sub, string.find, string.gsub, string.gmatch, table.concat

local CHAR = "[%z\1-\127\194-\244][\128-\191]*"

local function chars(w)
  local t = {}
  for c in gmatch(w, CHAR) do t[#t + 1] = c end
  return t
end

---------------------------------------------------------------------------------------------------
-- Diccionario
---------------------------------------------------------------------------------------------------

-- La clave real de la palabra en el paquete (con tildes), o nil. "tambien" -> "también" por D.folded.
local function realKey(D, w, Utf8)
  if w == "" then return nil end
  if D.slang[w] or D.lemmas[w] or D.forms[w] then return w end
  local f = D.folded and D.folded[Utf8.StripAccents(w)]
  if f and (D.slang[f] or D.lemmas[f] or D.forms[f]) then return f end
  return nil
end
Spell.RealKey = realKey

-- Peso de una clave: jerga del juego (tabla hecha a mano) > entrada > forma conjugada.
local function weight(D, k)
  if D.slang[k] then return 3 end
  if D.lemmas[k] then return 2 end
  return 1
end

---------------------------------------------------------------------------------------------------
-- 1. Reglas fonéticas: errores que se cometen porque la palabra "suena igual".
-- { de, para, dónde }: dónde = "any" (cualquier aparición), "start" (inicio) o "end" (final).
---------------------------------------------------------------------------------------------------
local PHONETIC = {
  { "k", "qu", "any" }, { "k", "c", "any" },          -- kiero, kasa
  { "q", "qu", "any" },                               -- qiero
  { "", "h", "start" },                               -- ola, acer, aber, ablar
  { "h", "", "any" },                                 -- hechar, ahun
  { "b", "v", "any" }, { "v", "b", "any" },           -- vien -> bien, saver -> saber
  { "s", "c", "any" }, { "c", "s", "any" },           -- nesesito, dise, nececito
  { "s", "z", "any" }, { "z", "s", "any" },           -- sapato, cazi
  { "c", "z", "any" }, { "z", "c", "any" },           -- vez/vec, hazer
  { "y", "ll", "any" }, { "ll", "y", "any" },         -- yamar, cayate
  { "i", "y", "end" }, { "y", "i", "end" },           -- hoi, mui
  { "j", "g", "any" }, { "g", "j", "any" },           -- jente, elegir
  { "g", "gu", "any" }, { "gu", "g", "any" },         -- sige -> sigue, gerra -> guerra
  { "s", "x", "any" },                                -- esplicar -> explicar
  { "rr", "r", "any" }, { "r", "rr", "any" },         -- perro/pero no: solo si existe
  { "ao", "ado", "end" }, { "aos", "ados", "end" },   -- cansao, pasao, preparaos
  { "io", "ido", "end" },                             -- perdio -> perdido
  { "", "s", "end" },                                 -- vamo -> vamos, ademá -> además
  { "", "d", "end" },                                 -- verda -> verdad, uste -> usted
  { "n", "m", "any" }, { "m", "n", "any" },           -- tanbien, canpo
  { "n", "ñ", "any" }, { "ni", "ñ", "any" },          -- manana, senior
  { "w", "bu", "start" }, { "w", "hu", "start" },     -- wena -> buena, wevo -> huevo
}

-- Todas las palabras que salen de w cambiando UNA aparición de `from` por `to`, y también todas a la vez.
local function replaceEach(w, from, to, out)
  local pos = 1
  local any = false
  while true do
    local s, e = find(w, from, pos, true)
    if not s then break end
    out[#out + 1] = sub(w, 1, s - 1) .. to .. sub(w, e + 1)
    any = true
    pos = s + 1
  end
  if any then
    local all = gsub(w, gsub(from, "%p", "%%%0"), (gsub(to, "%%", "%%%%")))
    out[#out + 1] = all
  end
end

local function phoneticCandidates(w)
  local out = {}
  for _, r in ipairs(PHONETIC) do
    local from, to, where = r[1], r[2], r[3]
    if where == "start" then
      if from == "" then out[#out + 1] = to .. w
      elseif sub(w, 1, #from) == from then out[#out + 1] = to .. sub(w, #from + 1) end
    elseif where == "end" then
      if #w > #from and sub(w, -#from) == from then out[#out + 1] = sub(w, 1, #w - #from) .. to end
    else
      replaceEach(w, from, to, out)
    end
  end
  return out
end

-- Dos reglas seguidas ("kiero" + otra): las candidatas de la primera pasan otra vez por las reglas.
-- Solo para palabras de 5 letras o más, para no convertirlo en una lotería.
local function phonetic(D, w, Utf8)
  local first = phoneticCandidates(w)
  local best, bestW = nil, 0
  for _, c in ipairs(first) do
    local k = realKey(D, c, Utf8)
    if k and k ~= w then
      local wt = weight(D, k)
      if wt > bestW then best, bestW = k, wt end
    end
  end
  if best then return best, 1 end
  if #w < 5 then return nil end
  for _, c in ipairs(first) do
    for _, c2 in ipairs(phoneticCandidates(c)) do
      local k = realKey(D, c2, Utf8)
      if k and k ~= w and weight(D, k) >= 2 then return k, 2 end
    end
  end
  return nil
end

---------------------------------------------------------------------------------------------------
-- 2. Palabras pegadas. Acepta la división solo cuando las dos partes forman una frase conocida del paquete
-- ("a ver", "o sea", "tal vez").
---------------------------------------------------------------------------------------------------
local function leftVariants(a)
  local v = { a }
  if sub(a, -1) == "m" then v[#v + 1] = sub(a, 1, -2) .. "n" end     -- "em serio" -> "en serio"
  return v
end

local function rightVariants(b)
  local v = { b }
  if sub(b, 1, 2) == "rr" then v[#v + 1] = sub(b, 2) end              -- "de rrepente" -> "de repente"
  return v
end

local function split(D, w, Utf8)
  local cs = chars(w)
  local n = #cs
  if n < 5 then return nil end
  for i = 1, n - 1 do
    local a0, b0 = concat(cs, "", 1, i), concat(cs, "", i + 1, n)
    for _, a in ipairs(leftVariants(a0)) do
      for _, b in ipairs(rightVariants(b0)) do
        local ka, kb = realKey(D, a, Utf8), realKey(D, b, Utf8)
        local phrase = (ka or a) .. " " .. (kb or b)
        -- solo una frase que el paquete conoce: dos palabras cualesquiera se equivocan demasiado
        if D.phrases[phrase] then return phrase end
      end
    end
  end
  return nil
end

---------------------------------------------------------------------------------------------------
-- 3. Distancia de edición 1 (Damerau): borrar, invertir, cambiar o insertar una letra.
---------------------------------------------------------------------------------------------------
local ALPHABET = chars("abcdefghijklmnopqrstuvwxyzñáéíóúü")

-- Teclas vecinas en el teclado español (cambiar una tecla por la de al lado es el error de tecleo más común).
local ROWS = { "qwertyuiop", "asdfghjklñ", "zxcvbnm" }
local NEAR = {}
do
  local pos = {}
  for r, row in ipairs(ROWS) do
    local cs = chars(row)
    for c, ch in ipairs(cs) do pos[ch] = { r, c } end
  end
  for a, pa in pairs(pos) do
    NEAR[a] = {}
    for b, pb in pairs(pos) do
      if a ~= b and math.abs(pa[1] - pb[1]) <= 1 and math.abs(pa[2] - pb[2]) <= 1 then NEAR[a][b] = true end
    end
  end
end

-- Pesos de la puntuación (ajustados con tests/stress.lua). Una corrección solo se acepta cuando la mejor candidata
-- tiene al menos `margin` puntos más que la segunda: en la duda, la palabra queda como se escribió.
Spell.W = {
  weight = 3,          -- x peso de la clave (jerga 3, entrada 2, forma 1)
  repeatDel = 5,       -- borrar una letra repetida sin querer ("graciass")
  transpose = 4,       -- invertir dos letras vecinas ("qiuero")
  nearSub = 4,         -- cambiar por una tecla vecina ("mazmprra")
  insert = 3,          -- letra olvidada ("mazmora")
  delete = 1,          -- letra de más
  farSub = 0,          -- cambiar por una tecla lejana
  first = 0,           -- descuento por error en la primera letra (0: medido, no ayudó)
  margin = 2,
}

local function edits(w)
  local W = Spell.W
  local cs = chars(w)
  local n = #cs
  local out = {}            -- { palabra, bonus de la operación }
  for i = 1, n do                                                       -- borrar (letra de más)
    local b = (cs[i] == cs[i - 1] or cs[i] == cs[i + 1]) and W.repeatDel or W.delete
    if i == 1 then b = b - W.first end
    out[#out + 1] = { concat(cs, "", 1, i - 1) .. concat(cs, "", i + 1, n), b }
  end
  for i = 1, n - 1 do                                                   -- invertir dos vecinas
    local t = { unpack(cs) }
    t[i], t[i + 1] = t[i + 1], t[i]
    out[#out + 1] = { concat(t), W.transpose - (i == 1 and W.first or 0) }
  end
  for i = 1, n do                                                       -- cambiar una letra
    local pre, post = concat(cs, "", 1, i - 1), concat(cs, "", i + 1, n)
    for _, ch in ipairs(ALPHABET) do
      if ch ~= cs[i] then
        local near = NEAR[cs[i]] and NEAR[cs[i]][ch]
        local b = near and W.nearSub or W.farSub
        if i == 1 then b = b - W.first end
        out[#out + 1] = { pre .. ch .. post, b }
      end
    end
  end
  for i = 0, n do                                                       -- insertar (letra olvidada)
    local pre, post = concat(cs, "", 1, i), concat(cs, "", i + 1, n)
    local b = W.insert - (i == 0 and W.first or 0)
    for _, ch in ipairs(ALPHABET) do out[#out + 1] = { pre .. ch .. post, b } end
  end
  return out
end

local function editDistance1(D, w, Utf8)
  local W = Spell.W
  local scores = {}
  for _, e in ipairs(edits(w)) do
    local k = realKey(D, e[1], Utf8)
    if k and k ~= w then
      local wt = weight(D, k)
      if wt >= 2 or #w >= 6 then                     -- una forma conjugada solo en palabra larga
        local s = wt * W.weight + e[2]
        if not scores[k] or s > scores[k] then scores[k] = s end
      end
    end
  end
  local best, bestS, second = nil, -math.huge, -math.huge
  for k, s in pairs(scores) do
    if s > bestS then best, second, bestS = k, bestS, s
    elseif s > second then second = s end
  end
  if best and bestS - second >= W.margin then return best end
  return nil                                         -- empate o casi: mejor no corregir
end

---------------------------------------------------------------------------------------------------
-- Correct(word, D, Utf8) -> corrección, cómo | nil. `word` ya normalizada (minúsculas).
---------------------------------------------------------------------------------------------------
function Spell.Correct(w, D, Utf8)
  if type(w) ~= "string" or w == "" then return nil end
  local n = Utf8.Len(w)
  if n < 3 or n > 20 then return nil end
  local p, round = phonetic(D, w, Utf8)
  local e = n >= 4 and editDistance1(D, w, Utf8) or nil
  -- las dos encontraron palabras distintas: gana la de más peso en el diccionario ("cudado": "cuidado" por
  -- tecleo antes que "sudado" por la regla c -> s); la fonética de dos pasos solo si el tecleo no encontró nada
  if p and e and p ~= e and (round == 2 or weight(D, e) > weight(D, p)) then return e, "tecleo" end
  if p then return p, "fonetica" end
  local c = split(D, w, Utf8)
  if c then return c, "pegada" end
  if e then return e, "tecleo" end
  return nil
end

return Spell
