-- Pruebas de Chat-Translator-Spelling-Correction-ES fuera del juego (Lua 5.1 / LuaJIT).
-- Ejecutar: python tests/runlua.py tests/test.lua <carpeta de ChatTranslator-0.9.5> <carpeta de este proyecto> [show]
-- arg[3] = "show" muestra también la traducción SIN el corrector, para comparar.
local ctRoot, projRoot, mode = arg[1], arg[2], arg[3]
local ADDON = "Chat-Translator-Spelling-Correction-ES"

local function run(path, ...)
  local f, err = loadfile(path)
  if not f then error(err) end
  return f(...)
end
local function loadToc(dir, name, ns)
  for line in io.open(dir .. "/" .. name .. ".toc"):read("*a"):gmatch("[^\r\n]+") do
    if not line:find("^#") and line:find("%.lua%s*$") then
      run(dir .. "/" .. line:gsub("\\", "/"):gsub("%s+$", ""), name, ns)
    end
  end
end

-- 1. Chat-Translator (motor) y el paquete es, en el orden de los .toc
local ns = {}
for _, file in ipairs({ "Core/Namespace.lua", "Locales/Locale.lua", "Core/Utf8.lua", "Core/Script.lua", "Core/Engine.lua" }) do
  run(ctRoot .. "/ChatTranslator/" .. file, "ChatTranslator", ns)
end
ChatTranslator.Print = print
local D = ChatTranslator.Data.Get and nil
loadToc(ctRoot .. "/ChatTranslator_esES", "ChatTranslator_esES", {})

-- antes de cargar el addon: qué conoce ya el paquete
D = ChatTranslator.Data.Get("es")
local snap = { slang = {}, lemmas = {}, forms = {}, phrases = {} }
for t in pairs(snap) do for k, v in pairs(D[t]) do snap[t][k] = v end end
local function knownBefore(k) return snap.slang[k] or snap.lemmas[k] or snap.forms[k] end
local function phraseBefore(k) return snap.phrases[k] end

-- 2. Este addon
local mine = {}
loadToc(projRoot .. "/" .. ADDON, ADDON, mine)

local Engine = ChatTranslator.Engine
local pass, fail = 0, 0

local function check(text, from, to, want, wantNot)
  local out, st = Engine.Translate(text, from, to)
  local low = out:lower()
  local ok = true
  for _, w in ipairs(want or {}) do if not low:find(w:lower(), 1, true) then ok = false end end
  for _, w in ipairs(wantNot or {}) do if low:find(w:lower(), 1, true) then ok = false end end
  if ok then pass = pass + 1 else fail = fail + 1 end
  local fixes = {}
  for _, f in ipairs(st.spell or {}) do fixes[#fixes + 1] = f[1] .. ">" .. f[2] end
  print(string.format("%s %-36s -> %s%s", ok and "ok  " or "FALLO", text, out,
    #fixes > 0 and ("   {" .. table.concat(fixes, ", ") .. "}") or ""))
  if mode == "show" then
    mine.DB().enabled = false
    local before = Engine.Translate(text, from, to)
    mine.DB().enabled = true
    Engine.Translate(text, from, to)
    print(string.format("      %-36s    sin corrector: %s", "", before))
  end
end
-- el addon no cambia nada: la traducción con y sin él es la misma
local function same(text, from, to)
  mine.DB().enabled = false
  local before = Engine.Translate(text, from or "es", to or "en")
  mine.DB().enabled = true
  local out = Engine.Translate(text, from or "es", to or "en")
  local good = out == before
  if good then pass = pass + 1 else fail = fail + 1 end
  print(string.format("%s %-36s -> %s%s", good and "ok  " or "FALLO", text, out, good and "" or ("   (sin corrector: " .. before .. ")")))
end
local function ok(cond, msg)
  if cond then pass = pass + 1 else fail = fail + 1 end
  print((cond and "ok   " or "FALLO ") .. msg)
end

print("== Español -> inglés: errores de tecleo y fonéticos ==")
check("kiero ir a la mazmorra", "es", "en", { "want", "dungeon" }, { "kiero" })
check("tmb kiero ir", "es", "en", { "want" }, { "kiero" })
check("nesesito un tanke", "es", "en", { "need", "tank" }, { "nesesito" })
check("nececito oro", "es", "en", { "need", "gold" }, { "nececito" })
check("no se aser esta mision", "es", "en", { "do this quest" }, { "aser" })
check("q aces?", "es", "en", { "what are you doing" }, { "ace" })
check("toy cansao, mñn sigo", "es", "en", { "tired", "tomorrow" }, { "cansao" })
check("ola a todos", "es", "en", { "hi" })
check("vien echo", "es", "en", nil, { "vien" })
check("es la verda", "es", "en", nil, { "verda" })
check("nos vamo ya", "es", "en", nil, { "vamo" })
check("el tanke no save pulear", "es", "en", { "pull" }, { "pulear" })

print("\n== Abreviaturas y contexto ==")
check("haber si podemos matar al jefe", "es", "en", { "let's see if", "kill the boss" }, { "have if", "to the" })
check("tenemos q matar al boss", "es", "en", { "have to kill the boss" }, { "that kill" })
check("lo q quieras", "es", "en", { "whatever you want" })
check("es q no puedo", "es", "en", { "the thing is" })
check("hay q esperar", "es", "en", { "wait" }, { "there is that" })
check("ay que esperar", "es", "en", { "wait" }, { "ay" })
check("ay no", "es", "en", nil, { "there is" })
check("osea no se", "es", "en", { "I mean" }, { "osseous" })
check("nose donde esta", "es", "en", { "don't know" }, { "nose" })
check("talvez mñn", "es", "en", { "maybe" })
check("boy a la banda", "es", "en", { "raid" }, { "boy" })
check("otra ves wipe", "es", "en", { "again" })
check("ya e jugado eso", "es", "en", { "I have" }, { " and " })
check("ya q estas aqui", "es", "en", { "since" }, { "already that" })
check("x q no me invitas?", "es", "en", { "why" }, { "for that" })

print("\n== Jerga del juego y la 'a' personal ==")
check("voy a kickear al hunter", "es", "en", { "kick the hunter" }, { "kickear", "to the" })
check("lo kickeamos", "es", "en", { "kick" }, { "kickeamos" })
check("estoy jugando de healer", "es", "en", { "playing as" }, { "playing of" })
check("cura al tanque", "es", "en", { "heal the tank" }, { "healer to" })
check("ayuda al tanque", "es", "en", { "help the tank" }, { "to the" })
check("invita al mago", "es", "en", { "invite the mage" }, { "to the" })
check("invitame al grupo", "es", "en", { "to the group" })
check("no te preocupes", "es", "en", { "don't worry" })
check("me echaron del grupo", "es", "en", { "kicked" })

print("\n== Inglés -> español (lo que lee el jugador) ==")
check("need a bres", "en", "es", { "resurrección en combate" })
check("lf tank for hc", "en", "es", { "HC (heroico)" })
check("pug group", "en", "es", { "grupo aleatorio" })
check("weekly vault", "en", "es", { "Gran Cámara" }, { "abovedar" })
check("wipe again", "en", "es", { "murió todo el grupo" })
check("dot him", "en", "es", { "DoT" }, { "puntear" })
check("kick the caster", "en", "es", { "interrumpe" })
check("keystone +10", "en", "es", { "piedra angular" })

-- revisión del español traducido del inglés: resultado exacto
local function exact(text, want)
  local out = Engine.Translate(text, "en", "es")
  local good = out == want
  if good then pass = pass + 1 else fail = fail + 1 end
  print(string.format("%s %-36s -> %s%s", good and "ok  " or "FALLO", text, out, good and "" or ("   (esperado: " .. want .. ")")))
end
print("\n== Inglés -> español: revisión gramatical ==")
exact("he has two swords", "él tiene dos espadas")
exact("the mobs are very strong", "los bichos están muy fuertes")
exact("my friend are waiting for me", "mis amigos están esperándome")
exact("the guild is good", "la hermandad está buena")
exact("the quests are easy", "las misiones están fáciles")
exact("my sword is broken", "mi espada está rota")
exact("our raid is ready", "nuestra banda está lista")
exact("she is very tired", "ella está muy cansada")
exact("they are very tired", "están muy cansados")
exact("you should not stand in the fire", "no deberías quedarte en el fuego")
exact("do you want to join our group?", "¿quieres unirte a nuestro grupo?")
exact("I want to join your guild", "Quiero unirme a tu hermandad")
exact("they will invite you later", "van a invitarte luego")
exact("we are going to kill the boss now", "vamos a matar al jefe ahora")
exact("I don't know where the vendor is", "No sé dónde está el vendedor")
exact("where is the flight master?", "¿dónde está el maestro de vuelo?")
exact("thanks for the help!", "¡gracias por la ayuda!")
ok(mine.Revision.Apply("gracias por el ayuda", D, ChatTranslator.Utf8) == "gracias por la ayuda", "revisión: el ayuda -> la ayuda")
ok(mine.Revision.Apply("el agua está fría", D, ChatTranslator.Utf8) == "el agua está fría", "revisión: el agua queda igual")
-- y lo que ya está bien queda igual
exact("I need a healer for the dungeon", "Necesito un sanador para la mazmorra")
exact("I have three potions", "Tengo tres pociones")
exact("the boss is dead", "el jefe está muerto")
exact("the tank died again", "el tanque murió otra vez")

-- español correcto: la revisión no puede tocarlo
local R, untouched = mine.Revision, 0
local goodEs = {
  "mis bolsas están llenas", "no la encuentro", "te la vendo", "si la compras", "tu mandas", "estas loco",
  "debería unirse", "dejar caer tu teléfono", "unirse al grupo", "el agua está fría", "¿estás listo?",
  "¡gracias!", "tres personas", "es buenos días aquí", "hazlo tú mismo", "qué hacer tú",
}
for _, s in ipairs(goodEs) do
  local o = R.Apply(s, D, ChatTranslator.Utf8)
  if o ~= s then print("tocó  " .. s .. " -> " .. o) else untouched = untouched + 1 end
end
ok(untouched == #goodEs, "ninguna de las " .. #goodEs .. " frases correctas cambió")

-- apagando solo la revisión
mine.DB().revision = false
exact("he has two swords", "él tiene dos espada")
mine.DB().revision = true

print("\n== Sin cambios donde no hay error ==")
same("quiero ir a la mazmorra")
same("no te preocupes")
same("gracias por la ayuda")
same("Arthas murió otra vez")
same("I want to go")
same("necesito un tanque para la llave")
same("invita al grupo")
same("vamos a la banda")
same("hola, alguien para la mítica?")
same("buenas noches a todos")
same("es que no puedo")

print("\n== Datos ==")
local dup = {}
for k in pairs(mine.CORRECTIONS) do
  if knownBefore(k) then dup[#dup + 1] = k end
end
ok(#dup == 0, "Corrections.lua no repite palabras que el paquete ya conoce" .. (#dup > 0 and (": " .. table.concat(dup, ", ")) or ""))
local dup2 = {}
for k in pairs(mine.ES_SLANG) do if knownBefore(k) then dup2[#dup2 + 1] = k end end
ok(#dup2 == 0, "Espanol.lua no repite verbos que el paquete ya conoce" .. (#dup2 > 0 and (": " .. table.concat(dup2, ", ")) or ""))
local dup3 = {}
for k in pairs(mine.ES_PHRASES) do if phraseBefore(k) then dup3[#dup3 + 1] = k end end
ok(#dup3 == 0, "Espanol.lua no repite frases del paquete" .. (#dup3 > 0 and (": " .. table.concat(dup3, ", ")) or ""))

-- /ctes off deshace todo
mine.DB().enabled = false
local off = Engine.Translate("kiero ir", "es", "en")
ok(off:find("kiero") ~= nil, "/ctes off vuelve a la traducción original: " .. off)
mine.DB().enabled = true

local t0 = os.clock()
for _ = 1, 200 do Engine.Translate("kiero ir a la mazmorra con el tanke", "es", "en") end
print(string.format("\ntiempo: %.2f ms por línea", (os.clock() - t0) * 1000 / 200))
print(string.format("\n%d ok, %d fallos", pass, fail))
