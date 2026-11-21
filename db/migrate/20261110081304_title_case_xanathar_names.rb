class TitleCaseXanatharNames < ActiveRecord::Migration[8.1]
  # Os nomes de subclasses e features do Guia de Xanathar vieram do PCGen em
  # CAIXA ALTA ("DIVINE SOUL"). Esta migration renomeia NO LUGAR (preserva ids e
  # FKs de personagens) para Title Case ("Divine Soul"). Siglas (STR, CON, ...)
  # não são tocadas: só nomes com palavra/frase em caixa alta.
  #
  # Mantenha o mesmo algoritmo em db/seed_data/xanathar_subclasses.json (já
  # corrigido) para que bancos novos nasçam corretos.

  SMALL_WORDS = %w[of the and to in on a an at for by with from or].freeze
  # Nome todo em caixa alta (com ao menos 2 letras maiúsculas seguidas).
  UPPERCASE_SQL = "name = upper(name) AND name ~ '[A-Z]{2}'".freeze
  # Correções pontuais de typos/grafias da fonte.
  OVERRIDES = {
    "FEROGIOUS CHARGER" => "Ferocious Charger",
    "MAGICUSER'S NEMESIS" => "Magic-User's Nemesis"
  }.freeze

  class MigrationSubclass < ActiveRecord::Base
    self.table_name = "subclasses"
  end

  class MigrationFeature < ActiveRecord::Base
    self.table_name = "features"
  end

  def up
    MigrationSubclass.where(UPPERCASE_SQL).find_each do |sc|
      new_name = title_case(sc.name)
      next if new_name.nil? || new_name == sc.name

      if MigrationSubclass.where(name: new_name).where.not(id: sc.id).exists?
        say "Subclasse '#{new_name}' já existe; mantendo '#{sc.name}'"
        next
      end
      sc.update_columns(name: new_name, updated_at: Time.current)
    end

    MigrationFeature.where(UPPERCASE_SQL).find_each do |ft|
      new_name = title_case(ft.name)
      next if new_name.nil? || new_name == ft.name

      clash = MigrationFeature.where(
        name: new_name, character_class_id: ft.character_class_id, subclass_id: ft.subclass_id
      ).where.not(id: ft.id).exists?
      if clash
        say "Feature '#{new_name}' já existe nesta classe/subclasse; mantendo '#{ft.name}'"
        next
      end
      ft.update_columns(name: new_name, updated_at: Time.current)
    end
  end

  def down
    # Cosmético e sem perda de dados: não restauramos a caixa alta.
  end

  private

  # Title Case estilo D&D: preposições/artigos em minúsculo (exceto na 1ª
  # palavra), hífen e apóstrofo tratados ("EVER-READY" -> "Ever-Ready",
  # "HUNTER'S" -> "Hunter's"). Retorna nil para siglas (1 termo com até 3 letras).
  def title_case(name)
    return OVERRIDES[name] if OVERRIDES.key?(name)
    return nil if !name.include?(" ") && name.length <= 3

    name.downcase.split(" ").each_with_index.map { |word, i|
      next word if i.positive? && SMALL_WORDS.include?(word)

      word.split("-", -1).map(&:capitalize).join("-")
    }.join(" ")
  end
end
