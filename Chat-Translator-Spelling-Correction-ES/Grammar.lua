-- Chat-Translator-Spelling-Correction-ES - Grammar.lua
-- Arreglos del inglés que salen del español traducido palabra por palabra.
-- (La gramática inglesa en general la corrige el addon Chat-Translator-Output-Grammar-Correction; aquí solo
-- van errores que vienen de construcciones propias del español.)
--
-- 1. La "a" personal: "matar al jefe" -> "kill to the boss" -> "kill the boss".
--    Solo con verbos que llevan objeto directo y un objeto que es persona o enemigo; "invite to the group" queda.
local _, ns = ...
local Grammar = {}
ns.Grammar = Grammar

local gsub, lower, find = string.gsub, string.lower, string.find

local function set(str)
  local t = {}
  for w in string.gmatch(str, "%S+") do t[w] = true end
  return t
end

local VERBS = set([[
kill kills killed killing help helps helped helping heal heals healed healing invite invites invited inviting
kick kicks kicked kicking res ress rez revive revives revived reviving follow follows followed following
see sees saw seen seeing call calls called calling ask asks asked asking protect protects protected protecting
taunt taunts taunted taunting focus focuses focused focusing attack attacks attacked attacking interrupt
interrupts interrupted interrupting stun stuns stunned stunning carry carries carried carrying save saves saved
saving need needs needed needing love loves loved loving hate hates hated hating know knows knew knowing meet
meets met meeting pull pulls pulled pulling kite kites kited kiting tell tells told telling find finds found
finding leave leaves left leaving wait
]])
-- "wait to the tank" -> "wait for the tank"
local DET = set("the my your his her our their this that these those")
local PERSON = set([[
boss bosses tank tanks healer healers heal mage mages hunter hunters priest priests warrior warriors rogue rogues
druid druids paladin paladins shaman shamans warlock warlocks monk monks evoker evokers dk dh dps player players
guy guys mob mobs add adds people leader enemy enemies npc dragon horde alliance friend friends kid caster casters
pet pets lock pally pala sham
]])
local OBJ = set("him her them me us")

local PLAY = set("play plays played playing")
local ROLE = set("tank healer dps mage hunter priest warrior rogue druid paladin shaman warlock monk evoker dk dh support")

-- Divide la línea en palabras y lo que hay entre ellas; las reglas miran la palabra siguiente.
function Grammar.PostFix(s)
  if type(s) ~= "string" or not (find(s, " to ", 1, true) or find(s, " of ", 1, true)) then return s end
  local parts = {}                                   -- alterna: separador, palabra, separador, palabra...
  local pos = 1
  for a, w, b in string.gmatch(s, "()([%a']+)()") do
    parts[#parts + 1] = string.sub(s, pos, a - 1)
    parts[#parts + 1] = w
    pos = b
  end
  local tail = string.sub(s, pos)
  local n = #parts
  local function word(i) return parts[i] and lower(parts[i]) end
  -- la palabra i y la siguiente están separadas solo por un espacio
  local function joined(i) return parts[i + 1] == " " end
  for i = 2, n, 2 do
    local v, x = word(i), word(i + 2)
    if x == "to" and VERBS[v] and joined(i) and joined(i + 2) then
      local d, nx = word(i + 4), word(i + 6)
      -- "kill to the boss" -> "kill the boss"; "help to him" -> "help him"
      if OBJ[d] or (DET[d] and joined(i + 4) and PERSON[nx]) then
        if v == "wait" then parts[i + 2] = "for" else parts[i + 2] = ""; parts[i + 3] = "" end
      end
    elseif x == "of" and PLAY[v] and joined(i) and joined(i + 2) and ROLE[word(i + 4)] then
      parts[i + 2] = "as"                            -- "playing of healer" -> "playing as healer"
    end
  end
  return table.concat(parts) .. tail
end

return Grammar
