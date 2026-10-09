# Regras mecânicas de distribuição de atributos base (D&D 5e).
#
# Valida apenas os valores BASE escolhidos pelo jogador, ANTES de aplicar
# bônus de raça/classe (que são somados depois pelo motor de regras).
module AbilityScoreRules
  METHODS = %w[standard_array point_buy manual].freeze

  # Standard Array: conjunto fixo de valores a distribuir entre os 6 atributos.
  STANDARD_ARRAY = [ 15, 14, 13, 12, 10, 8 ].freeze

  # Point Buy: cada atributo vai de 8 a 15 e o custo total deve ser 27.
  POINT_BUY_MIN = 8
  POINT_BUY_MAX = 15
  POINT_BUY_BUDGET = 27
  POINT_BUY_COST = {
    8 => 0, 9 => 1, 10 => 2, 11 => 3,
    12 => 4, 13 => 5, 14 => 7, 15 => 9
  }.freeze

  # Manual/rolagem: apenas limites de sanidade por atributo.
  MANUAL_MIN = 3
  MANUAL_MAX = 18

  module_function

  # Retorna uma lista de mensagens de erro (vazia se válido).
  def validate(method, scores)
    case method
    when "standard_array" then validate_standard_array(scores)
    when "point_buy"      then validate_point_buy(scores)
    when "manual"         then validate_manual(scores)
    else [ "método de distribuição inválido" ]
    end
  end

  def validate_standard_array(scores)
    if scores.sort == STANDARD_ARRAY.sort
      []
    else
      [ "os atributos devem usar exatamente os valores do Standard Array #{STANDARD_ARRAY}" ]
    end
  end

  def validate_point_buy(scores)
    errors = []
    out_of_range = scores.reject { |v| v.between?(POINT_BUY_MIN, POINT_BUY_MAX) }
    unless out_of_range.empty?
      errors << "no Point Buy cada atributo deve ficar entre #{POINT_BUY_MIN} e #{POINT_BUY_MAX}"
      return errors
    end

    total = scores.sum { |v| POINT_BUY_COST[v] }
    if total != POINT_BUY_BUDGET
      errors << "no Point Buy o custo total deve ser #{POINT_BUY_BUDGET} (gasto: #{total})"
    end
    errors
  end

  def validate_manual(scores)
    if scores.all? { |v| v.between?(MANUAL_MIN, MANUAL_MAX) }
      []
    else
      [ "cada atributo deve ficar entre #{MANUAL_MIN} e #{MANUAL_MAX}" ]
    end
  end
end
