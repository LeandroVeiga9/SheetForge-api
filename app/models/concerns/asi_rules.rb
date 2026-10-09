# Regras de Ability Score Improvement (ASI) do D&D 5e.
#
# Em certos níveis de classe o personagem recebe um incremento de atributo
# (ASI), que vale +2 pontos para distribuir. Aqui tratamos o ASI como um
# "pote" de pontos (nº de ASIs × 2) distribuíveis entre os atributos,
# respeitando o teto de 20 por atributo.
#
# Feats (que podem substituir um ASI) estão fora de escopo.
module AsiRules
  module_function

  # Teto de cada atributo após aplicar bônus/ASI.
  ABILITY_CAP = 20

  # Cada ASI concede este número de pontos para distribuir.
  POINTS_PER_ASI = 2

  # Níveis de ASI padrão da maioria das classes.
  DEFAULT_ASI_LEVELS = [ 4, 8, 12, 16, 19 ].freeze

  # Classes com níveis de ASI adicionais (nome => níveis extras).
  EXTRA_ASI_LEVELS = {
    "Fighter" => [ 6, 14 ],
    "Rogue"   => [ 10 ]
  }.freeze

  # Lista de níveis em que a classe ganha ASI.
  def asi_levels_for(class_name)
    (DEFAULT_ASI_LEVELS + EXTRA_ASI_LEVELS.fetch(class_name, [])).sort
  end

  # Quantidade de ASIs concedidos até (e incluindo) o nível informado.
  def asi_count(class_name, level)
    asi_levels_for(class_name).count { |lvl| level >= lvl }
  end

  # Total de pontos extras disponíveis para distribuir no nível informado.
  def extra_points(class_name, level)
    asi_count(class_name, level) * POINTS_PER_ASI
  end
end
