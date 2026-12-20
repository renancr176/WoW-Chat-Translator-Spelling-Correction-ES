-- Chat-Translator-Spelling-Correction-ES - Data/Espanol.lua
-- Palabras y expresiones españolas (es -> en) que el paquete ChatTranslator_esES no tiene o traduce fuera del
-- contexto del juego. Entran en el diccionario del paquete cuando se carga (Core.lua) y salen con /ctes off.
-- ES_SLANG:   palabra normalizada (minúsculas, con tilde) -> inglés. Basta el infinitivo de un verbo: el Morph del
--             paquete reconoce las formas ("kickeamos", "puleaste", "trolleando").
-- ES_PHRASES: palabras separadas por un espacio -> inglés
local _, ns = ...

ns.ES_SLANG = {
  -- verbos del juego hechos del inglés que el paquete no tiene
  ["kickear"] = "kick", ["kikear"] = "kick", ["kickea"] = "kick",
  ["pulear"] = "pull",
  ["hilear"] = "heal",
  ["ressear"] = "res", ["resear"] = "res", ["rezear"] = "res",
  ["rushear"] = "rush",
  ["trollear"] = "troll",
  ["afkear"] = "go AFK",
  ["dispelear"] = "dispel",
  ["tauntear"] = "taunt", ["tauntar"] = "taunt",
  ["estunear"] = "stun",
}

ns.ES_PHRASES = {
  -- "jugar de healer" es jugar como healer, no "play of healer"
  ["jugar de"] = "play as", ["jugando de"] = "playing as", ["juega de"] = "plays as", ["juegas de"] = "you play as",
  ["juegan de"] = "they play as", ["jugamos de"] = "we play as",
  -- "cura al tanque": el verbo, no el sustantivo ("healer to the tank")
  ["cura al"] = "heal the", ["cura a la"] = "heal the", ["curar al"] = "heal the", ["curar a la"] = "heal the",
  ["cura a"] = "heal",
  -- conectores que el paquete lee palabra por palabra
  ["ya que"] = "since",
  ["más que nada"] = "mainly", ["mas que nada"] = "mainly",
}
