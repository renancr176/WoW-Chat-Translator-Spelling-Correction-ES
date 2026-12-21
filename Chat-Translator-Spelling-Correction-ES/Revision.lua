-- Chat-Translator-Spelling-Correction-ES - Revision.lua
-- Revisión gramatical del español que sale de la traducción inglés -> español (lo que otro jugador escribió en
-- inglés y tú lees en español). Chat-Translator traduce palabra por palabra; aquí se corrigen los errores que
-- se repiten:
--   concordancia   "dos espada" -> "dos espadas", "los bichos están muy fuerte" -> "fuertes",
--                  "mi amigo están" -> "mis amigos están", "la hermandad está bueno" -> "buena"
--   colocación     "deberías no quedarse" -> "no deberías quedarte", "dónde el vendedor está" -> "dónde está el vendedor"
--   régimen        "unirse nuestro grupo" -> "unirte a nuestro grupo", "matar el jefe" -> "matar al jefe"
--   verbo          "van a invitación tú" -> "van a invitarte"
--   signos         "estás listo?" -> "¿estás listo?"
--   repetición     "el el tanque" -> "el tanque"
-- Género y plural vienen de las tablas del propio paquete ChatTranslator_esES (genderNoun, genderNounPl, genderAdj).
-- Revision.Apply(s, D, Utf8) -> texto revisado, lista con el nombre de las reglas usadas.
local _, ns = ...
local R = {}
ns.Revision = R

local find, gmatch, gsub, concat = string.find, string.gmatch, string.gsub, table.concat
local D, U                                        -- diccionario del paquete y Utf8 de Chat-Translator (Apply)

local function set(str)
  local t = {}
  for w in gmatch(str, "%S+") do t[w] = true end
  return t
end

---------------------------------------------------------------------------------------------------
-- Datos
---------------------------------------------------------------------------------------------------
-- determinantes: { masc sg, fem sg, masc pl, fem pl }
local DET_ROWS = {
  { "el", "la", "los", "las" }, { "un", "una", "unos", "unas" }, { "del", "de la", "de los", "de las" },
  { "al", "a la", "a los", "a las" }, { "este", "esta", "estos", "estas" }, { "ese", "esa", "esos", "esas" },
  { "aquel", "aquella", "aquellos", "aquellas" }, { "nuestro", "nuestra", "nuestros", "nuestras" },
  { "vuestro", "vuestra", "vuestros", "vuestras" }, { "otro", "otra", "otros", "otras" },
  { "mi", "mi", "mis", "mis" }, { "tu", "tu", "tus", "tus" }, { "su", "su", "sus", "sus" },
  { "primer", "primera", "primeros", "primeras" }, { "último", "última", "últimos", "últimas" },
}
local DET = {}
for _, row in ipairs(DET_ROWS) do for i, f in ipairs(row) do if not find(f, " ") then DET[f] = { row, i } end end end
local AMBIGUOUS = set("esta estas tu")             -- "estas loco" (estás), "tu mandas" (tú)
-- antes de "la/las/el" estas palabras indican pronombre: "no la encuentro", "te la vendo"
local BEFORE_PRON = set("me te se nos le les no si ya lo")

-- palabras del juego que faltan o vienen como "x" en la tabla del paquete
local EXTRA_GENDER = {
  espada = "f|espadas", raza = "f|razas", quest = "f|quests", raid = "f|raids", party = "f|partys",
  build = "f|builds", key = "f|keys", run = "f|runs", spec = "f|specs", tank = "m|tanks", healer = "m|healers",
  boss = "m|bosses", dps = "x|dps", elite = "x|elites", gente = "f|-", ayuda = "f|ayudas",
}
-- adjetivos invariables en género que faltan en la tabla del paquete
local EXTRA_ADJ = {}
for w, pl in pairs({
  ["fácil"] = "fáciles", ["difícil"] = "difíciles", fuerte = "fuertes", grande = "grandes", verde = "verdes",
  igual = "iguales", posible = "posibles", imposible = "imposibles", triste = "tristes", libre = "libres",
  genial = "geniales", ["útil"] = "útiles", ["inútil"] = "inútiles", mejor = "mejores", peor = "peores",
  feliz = "felices", disponible = "disponibles", increíble = "increíbles", horrible = "horribles",
  terrible = "terribles", importante = "importantes", débil = "débiles", ["ágil"] = "ágiles", azul = "azules",
  normal = "normales", especial = "especiales",
}) do EXTRA_ADJ[w] = { w, w, pl, pl }; EXTRA_ADJ[pl] = EXTRA_ADJ[w] end

local NUM = set("dos tres cuatro cinco seis siete ocho nueve diez once doce quince veinte treinta cien mil varios varias")
local PLURAL_VERB = set("están son quedan quedaron estaban eran fueron serán estarán parecen siguen")
local SING_VERB = set("está es queda quedó estaba era fue será estará parece sigue")
local INTENS = set("muy bien tan más super algo bastante menos poco demasiado")
local FEM_PRON = set("ella ellas")
local MASC_PRON = set("él ellos")
local PLURAL_PRON = set("ellos ellas ustedes nosotros vosotros")
local SING_PRON = set("tú usted yo eso esto aquello todo él ella gente")
local OF = set("de del")
local NOT_ADJ = set("todo toda todos todas izquierda derecha")

local MODAL = set("debería deberías debería deberíamos deberían debe debes debemos deben debía debías debían")
-- verbos que llevan el infinitivo: persona del pronombre reflexivo / enclítico
local PERSON = {}
for w in gmatch("quiero puedo debo necesito voy tengo intento", "%S+") do PERSON[w] = "me" end
for w in gmatch("quieres puedes debes deberías necesitas vas tienes intentas sabes", "%S+") do PERSON[w] = "te" end
for w in gmatch("queremos podemos debemos deberíamos necesitamos vamos tenemos intentamos sabemos", "%S+") do PERSON[w] = "nos" end
local LINK = set("a que no")                     -- "voy a", "tengo que", "deberías no"
local AUX = set([[
va van voy vamos vas puede puedes pueden podemos puedo quiere quieres quieren quiero queremos debe debes deben
debería deberías deberían intenta intentan iba iban
]])
-- sustantivo que el traductor puso en lugar del verbo ("they will invite" -> "van a invitación")
local NOUN2VERB = {
  ["invitación"] = "invitar", ayuda = "ayudar", compra = "comprar", venta = "vender", uso = "usar", cura = "curar",
  espera = "esperar", vuelta = "volver", pelea = "pelear", lucha = "luchar",
}
-- pronombre sujeto que el traductor dejó como objeto después del infinitivo ("invitar tú")
-- "tener tú hecho" (have you done) no es "tenerte": estos verbos no reciben el pronombre
local NO_CLITIC = set("tener haber ser estar hacer")
local AFTER_PRON_STOP = set("mismo misma mismos mismas solo sola")
local OBJ2CLITIC = { ["tú"] = "te", ti = "te", yo = "me", ["mí"] = "me", nosotros = "nos" }
-- "a" personal: verbo + el/la + persona
local A_VERBS = set([[
matar mata matan matamos matad maté mató mataron ayudar ayuda ayudan ayudamos curar cura curan curamos
invitar invita invitan invitamos esperar espera esperan esperamos llamar llama llaman llamamos buscar busca
buscan buscamos proteger protege protegen protegemos tauntear resucitar resucita
]])
local PERSON_NOUN = set([[
jefe jefes tanque tanques sanador sanadores healer healers tank tanks mago magos jugador jugadores líder
amigo amigos compañero compañeros chico chicos guerrero guerreros cazador cazadores sacerdote sacerdotes
pícaro pícaros paladín paladines chamán chamanes brujo brujos druida druidas monje monjes boss bosses
dragón dragones rey reina mob mobs bicho bichos enemigo enemigos caster casters
]])
local UNIR = set("unirse unirte unirme unirnos unir")
local WH = set("dónde qué cuándo cómo quién quiénes cuál")
local DEDUPE = set("el la los las un una de del en para que a al")

---------------------------------------------------------------------------------------------------
-- Palabras
---------------------------------------------------------------------------------------------------
local NOT_WORD = { ["¿"] = true, ["¡"] = true, ["«"] = true, ["»"] = true, ["…"] = true, ["–"] = true, ["—"] = true }

local function parse(s)
  local parts, cur, inWord = {}, {}, false
  local function flush() parts[#parts + 1] = concat(cur); cur = {} end
  for c in gmatch(s, "[%z\1-\127\194-\244][\128-\191]*") do
    local isWord = find(c, "^[%w]$") ~= nil or (#c > 1 and not NOT_WORD[c])
    if c == "-" and inWord then isWord = true end
    if isWord ~= inWord then flush(); inWord = isWord end
    cur[#cur + 1] = c
  end
  flush()
  if inWord then parts[#parts + 1] = "" end
  local words = {}
  for i = 2, #parts, 2 do
    local sep = parts[i - 1]
    words[#words + 1] = {
      i = i, t = parts[i], l = U.Lower(parts[i]),
      cb = #words == 0 or find(sep, "[^ ]") ~= nil,
      sb = #words == 0 or find(sep, "[%.!%?]") ~= nil,
    }
  end
  return { parts = parts, words = words }
end

local function nextW(ctx, j)
  local w = ctx.words[j + 1]
  if w and not w.cb then return w end
end

local function cased(orig, rep)
  if #orig > 1 and not find(orig, "%l") and find(orig, "%u") then return string.upper(rep) end
  if U.IsUpperFirst(orig) then return U.UpperFirst(rep) end
  return rep
end
local function setW(ctx, j, rep)
  local w = ctx.words[j]
  ctx.parts[w.i] = cased(w.t, rep)
  ctx.dirty = true
end
local function removeW(ctx, j)
  local w = ctx.words[j]
  if w.sb and U.IsUpperFirst(w.t) and ctx.words[j + 1] then
    local n = ctx.words[j + 1]
    ctx.parts[n.i] = U.UpperFirst(ctx.parts[n.i])
  end
  ctx.parts[w.i] = ""
  if ctx.parts[w.i + 1] == " " then ctx.parts[w.i + 1] = "" elseif ctx.parts[w.i - 1] == " " then ctx.parts[w.i - 1] = "" end
  ctx.dirty = true
end
local function swapW(ctx, j, k)
  local a, b = ctx.words[j], ctx.words[k]
  local up = a.sb and U.IsUpperFirst(a.t)
  ctx.parts[a.i] = up and U.UpperFirst(b.l) or b.t
  ctx.parts[b.i] = up and a.l or a.t
  ctx.dirty = true
end
local function insertBefore(ctx, j, add)
  local w = ctx.words[j]
  if w.sb and U.IsUpperFirst(w.t) then
    ctx.parts[w.i] = U.UpperFirst(add) .. " " .. w.l
  else
    ctx.parts[w.i] = add .. " " .. ctx.parts[w.i]
  end
  ctx.dirty = true
end

---------------------------------------------------------------------------------------------------
-- Género y número
---------------------------------------------------------------------------------------------------
local function noun(w)
  local row = EXTRA_GENDER[w] or (D.genderNoun and D.genderNoun[w])
  local sg = D.genderNounPl and D.genderNounPl[w]
  if row and not sg and find(w, "s$") and row:match("|(.+)$") == w then   -- plural que a tabela guarda como singular
    local base = w:sub(1, -2)
    local r2 = EXTRA_GENDER[base] or (D.genderNoun and D.genderNoun[base])
    if r2 then return r2:match("^(%a)|"), "pl", base, w end
  end
  if row and not (sg and row:match("|(.+)$") == w) then        -- "bolsas" = "m|bolsas" en la tabla: es plural
    local g, pl = row:match("^(%a)|(.+)$")
    if pl == "-" then pl = nil end
    return g, "sg", w, pl
  end
  if sg then
    local r = EXTRA_GENDER[sg] or (D.genderNoun and D.genderNoun[sg])
    if r then return r:match("^(%a)|"), "pl", sg, w end
  end
  for k, r in pairs(EXTRA_GENDER) do
    local g, pl = r:match("^(%a)|(.+)$")
    if pl == w then return g, "pl", k, w end
  end
end

local function usableNoun(w)
  local g, n, sg, pl = noun(w)
  if not g or g == "x" then return nil end
  if find(sg, "[aei]r$") and D.lemmas and D.lemmas[sg] and not EXTRA_GENDER[sg] then return nil end
  return g, n, sg, pl
end

local function index(g, n) return (g == "f" and 2 or 1) + (n == "pl" and 2 or 0) end

local adjIndex = setmetatable({}, { __mode = "k" })
local function adjRow(w)
  if EXTRA_ADJ[w] then return EXTRA_ADJ[w] end
  local idx = adjIndex[D]
  if not idx then
    idx = {}
    for _, r in pairs(D.genderAdj or {}) do
      local t = {}
      for f in gmatch(r, "[^|]+") do t[#t + 1] = f end
      if #t == 4 then for _, f in ipairs(t) do if not idx[f] then idx[f] = t end end end
    end
    adjIndex[D] = idx
  end
  return idx[w]
end

local function isInfinitive(w)
  return #w >= 4 and find(w, "[aei]r$") ~= nil and D.lemmas ~= nil and D.lemmas[w] ~= nil
end

-- "el agua", "un arma": femenino con a tónica lleva "el"/"un"
-- (só os que têm a tônica no "a" inicial: "la ayuda", "la arena" continuam com "la")
local STRESSED_A = set([[
agua alma arma ala área águila aula ave asa ancla arca arpa hacha hambre habla haba hada hampa ama asma
]])
local function stressedA(w) return STRESSED_A[w] == true end

---------------------------------------------------------------------------------------------------
-- Reglas
---------------------------------------------------------------------------------------------------
local RULES = {}
local function rule(name, fn) RULES[#RULES + 1] = { name = name, fn = fn } end

rule("repetida", function(ctx)
  for j = 2, #ctx.words do
    local w = ctx.words[j]
    if not w.cb and DEDUPE[w.l] and ctx.words[j - 1].l == w.l then removeW(ctx, j); return end
  end
end)

-- "deberías no quedarte" -> "no deberías quedarte"
rule("negacion", function(ctx)
  for j = 1, #ctx.words do
    local n = nextW(ctx, j)
    if n and n.l == "no" and MODAL[ctx.words[j].l] then swapW(ctx, j, j + 1); return end
  end
end)

-- "van a invitación" -> "van a invitar", "puedes ayuda" -> "puedes ayudar"
rule("verbo", function(ctx)
  for j = 1, #ctx.words do
    local w, n = ctx.words[j], nextW(ctx, j)
    if n and n.l == "a" and (w.l == "va" or w.l == "van" or w.l == "voy" or w.l == "vamos" or w.l == "vas") then
      j, n = j + 1, nextW(ctx, j + 1)
    elseif not AUX[w.l] then
      n = nil
    end
    if n and NOUN2VERB[n.l] then setW(ctx, j + 1, NOUN2VERB[n.l]); return end
  end
end)

-- "invitar tú" -> "invitarte"
rule("enclitico", function(ctx)
  for j = 1, #ctx.words do
    local w, n = ctx.words[j], nextW(ctx, j)
    local after = n and nextW(ctx, j + 1)
    local verbAfter = after and (find(after.l, "[ai]do$") or find(after.l, "[ai]ste$") or find(after.l, "[ae]s$") and D.forms and D.forms[after.l])
    -- "qué resucitar tú" vino de una pregunta ("what do you..."): no es objeto
    local wh = false
    for q = j - 1, 1, -1 do
      if WH[ctx.words[q].l] then wh = true break end
      if ctx.words[q].cb then break end
    end
    if n and not wh and OBJ2CLITIC[n.l] and isInfinitive(w.l) and not NO_CLITIC[w.l]
      and not (after and (AFTER_PRON_STOP[after.l] or verbAfter)) then
      ctx.parts[w.i] = ctx.parts[w.i] .. OBJ2CLITIC[n.l]
      removeW(ctx, j + 1)
      return
    end
  end
end)

-- "deberías quedarse" -> "deberías quedarte", "quiero unirse" -> "quiero unirme"
rule("reflexivo", function(ctx)
  for j = 1, #ctx.words do
    local p = PERSON[ctx.words[j].l]
    if p then
      local k = j + 1
      while ctx.words[k] and not ctx.words[k].cb and LINK[ctx.words[k].l] do k = k + 1 end
      local v = ctx.words[k]
      if v and not v.cb and k > j and find(v.l, "[aei]rse$") then
        setW(ctx, k, (gsub(v.l, "se$", p)))
        return
      end
    end
  end
end)

-- "unirte nuestro grupo" -> "unirte a nuestro grupo", "unirse el grupo" -> "unirse al grupo"
rule("regimen", function(ctx)
  for j = 1, #ctx.words do
    local n = nextW(ctx, j)
    if n and UNIR[ctx.words[j].l] and DET[n.l] and n.l ~= "al" and n.l ~= "del" and nextW(ctx, j + 1) then
      if n.l == "el" then setW(ctx, j + 1, "al") else insertBefore(ctx, j + 1, "a") end
      return
    end
  end
end)

-- "matar el jefe" -> "matar al jefe"
rule("a-personal", function(ctx)
  for j = 1, #ctx.words do
    local d, p = nextW(ctx, j), nextW(ctx, j + 1)
    if d and p and A_VERBS[ctx.words[j].l] and PERSON_NOUN[p.l] then
      if d.l == "el" then setW(ctx, j + 1, "al"); return end
      if d.l == "la" or d.l == "los" or d.l == "las" then insertBefore(ctx, j + 1, "a"); return end
    end
  end
end)

-- "dos espada" -> "dos espadas"
rule("numeral", function(ctx)
  for j = 1, #ctx.words do
    local w, n = ctx.words[j], nextW(ctx, j)
    local isNum = NUM[w.l] or (find(w.l, "^%d+$") and tonumber(w.l) and tonumber(w.l) >= 2)
    if n and isNum then
      local g, num, _, pl = noun(n.l)
      if g and num == "sg" and pl then setW(ctx, j + 1, pl); return end
    end
  end
end)

-- "la jefe" -> "el jefe", "esta tanque" -> "este tanque"
rule("determinante", function(ctx)
  for j = 1, #ctx.words do
    local w, n = ctx.words[j], nextW(ctx, j)
    local d = DET[w.l]
    local p = ctx.words[j - 1]
    if d and p and not w.cb and BEFORE_PRON[p.l] then d = nil end
    if d and n and not AMBIGUOUS[w.l] and not DET[n.l] then
      local g, num = usableNoun(n.l)
      local n2 = nextW(ctx, j + 1)
      if g and adjRow(n.l) and n2 and usableNoun(n2.l) then g = nil end
      if g and d[2] > 2 then num = "pl" end
      if g == "f" and num == "sg" and stressedA(n.l) then g = nil end
      if g then
        local want = d[1][index(g, num)]
        -- "la" con un verbo detrás puede ser pronombre: solo se cambia hacia "el" si sigue un sustantivo claro
        if want ~= w.l and not find(want, " ") and not (w.l == "el" and num == "pl") then
          setW(ctx, j, want); return
        end
      end
    end
  end
end)

-- "mi amigo están" -> "mis amigos están"
rule("sujeto", function(ctx)
  for j = 1, #ctx.words do
    local w, n = ctx.words[j], nextW(ctx, j)
    local d = DET[w.l]
    if w.cb and d and n and d[2] <= 2 then
      local v = nextW(ctx, j + 1)
      local g, num, _, pl = usableNoun(n.l)
      if v and g and num == "sg" and PLURAL_VERB[v.l] and pl and not find(d[1][d[2] + 2], " ") then
        setW(ctx, j, d[1][d[2] + 2])
        setW(ctx, j + 1, pl)
        return
      end
    end
  end
end)

-- "los bichos están muy fuerte" -> "fuertes", "la hermandad está bueno" -> "buena"
rule("predicativo", function(ctx)
  for j = 1, #ctx.words do
    local v = ctx.words[j]
    local plural = PLURAL_VERB[v.l]
    if plural or SING_VERB[v.l] then
      local k = j + 1
      local a = nextW(ctx, j)
      if a and INTENS[a.l] then a = nextW(ctx, k); k = k + 1 end
      local row = a and not NOT_ADJ[a.l] and adjRow(a.l)
      local na = row and nextW(ctx, k)
      if na and usableNoun(na.l) then row = nil end            -- "es buenos días": adjetivo del sustantivo
      if row then
        local g
        local s = j - 1
        while s >= 1 do
          local sw = ctx.words[s]
          if plural and SING_PRON[sw.l] then g = false break end
          if sw.l == "gente" then g = false break end
          local sg = usableNoun(sw.l)
          local p1, p2 = ctx.words[s - 1], ctx.words[s - 2]
          local deCompl = (p1 and OF[p1.l]) or (p1 and DET[p1.l] and p2 and p2.l == "de")
          if sg and not deCompl then g = sg break end
          if FEM_PRON[sw.l] then g = "f" break end
          if MASC_PRON[sw.l] then g = "m" break end
          if sw.cb then break end
          s = s - 1
        end
        if g == nil then
          for i, f in ipairs(row) do if f == a.l then g = (i % 2 == 0) and "f" or "m" end end
        end
        if g then
          local want = row[index(g, plural and "pl" or "sg")]
          if want and want ~= a.l then setW(ctx, k, want); return end
        end
      end
    end
  end
end)

-- "dónde el vendedor está?" -> "dónde está el vendedor?"
rule("interrogativa", function(ctx)
  for j = 1, #ctx.words do
    local d, n, v = nextW(ctx, j), nextW(ctx, j + 1), nextW(ctx, j + 2)
    if WH[ctx.words[j].l] and d and n and v and DET[d.l] and usableNoun(n.l)
      and (SING_VERB[v.l] or PLURAL_VERB[v.l]) and not nextW(ctx, j + 3) then
      local verb = ctx.parts[v.i]
      ctx.parts[v.i] = ctx.parts[n.i]
      ctx.parts[n.i] = ctx.parts[d.i]
      ctx.parts[d.i] = verb
      ctx.dirty = true
      return
    end
  end
end)

R.RULES = RULES

-- "estás listo?" -> "¿estás listo?", "gracias!" -> "¡gracias!"
local function openMarks(s)
  if find(s, "|", 1, true) then return s end               -- enlaces y colores del juego: no se toca
  local out, pos = {}, 1
  for body, marks, space in gmatch(s, "([^%.!%?]*)([%.!%?]*)(%s*)") do
    if body == "" and marks == "" and space == "" then break end
    local open
    if find(marks, "?", 1, true) and not find(body, "¿", 1, true) then open = "¿"
    elseif find(marks, "^!") and not find(body, "¡", 1, true) then open = "¡" end
    if open and find(body, "%S") then
      local lead, rest = body:match("^(%s*)(.*)$")
      if find(rest, "^[%w\192-\244]") then body = lead .. open .. rest end
    end
    out[#out + 1] = body .. marks .. space
  end
  return concat(out)
end
R.OpenMarks = openMarks

---------------------------------------------------------------------------------------------------
-- Aplicar
---------------------------------------------------------------------------------------------------
local MAX_STEPS = 30

function R.Apply(s, Dict, Utf8)
  if type(s) ~= "string" or s == "" or type(Dict) ~= "table" then return s, {} end
  D, U = Dict, Utf8
  local applied, steps = {}, 0
  for _, r in ipairs(RULES) do
    local again = true
    while again and steps < MAX_STEPS do
      again = false
      local ctx = parse(s)
      r.fn(ctx)
      if ctx.dirty then
        local s2 = concat(ctx.parts)
        if s2 ~= s then
          s = s2
          steps = steps + 1
          if applied[#applied] ~= r.name then applied[#applied + 1] = r.name end
          again = true
        end
      end
    end
  end
  local s2 = openMarks(s)
  if s2 ~= s then s = s2; applied[#applied + 1] = "signos" end
  return s, applied
end

return R
