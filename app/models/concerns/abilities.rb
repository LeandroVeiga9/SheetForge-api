# Lista canônica dos seis atributos de D&D 5e, usada como "enum" em string
# nas tabelas que referenciam um atributo (bônus de raça/subraça, salvamentos).
#
# Não é uma entidade editável: os valores que o jogador escolhe para o
# personagem ficam na ficha, não aqui.
module Abilities
  ALL = %w[str dex con int wis cha].freeze

  FULL_NAMES = {
    "str" => "Strength",
    "dex" => "Dexterity",
    "con" => "Constitution",
    "int" => "Intelligence",
    "wis" => "Wisdom",
    "cha" => "Charisma"
  }.freeze
end
