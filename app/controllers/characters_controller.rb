class CharactersController < ApplicationController
  include Authenticatable
  include CharacterSerialization

  before_action :authenticate_user!
  before_action :set_character, only: %i[show update destroy update_state rest]

  # GET /characters
  def index
    characters = current_user.characters.order(:name)
    render json: characters.map { |c| character_json(c) }
  end

  # GET /characters/:id
  def show
    render json: character_json(@character)
  end

  # POST /characters
  def create
    character = current_user.characters.new(character_params)

    if character.save
      populate_starting_equipment(character)
      add_chosen_equipment(character)
      render json: character_json(character), status: :created
    else
      render json: { errors: character.errors.full_messages }, status: :unprocessable_content
    end
  end

  # PATCH/PUT /characters/:id
  def update
    if @character.update(character_params)
      render json: character_json(@character)
    else
      render json: { errors: @character.errors.full_messages }, status: :unprocessable_content
    end
  end

  # PATCH /characters/:id/state
  # Atualiza o estado da ficha (HP atual/temp, death saves). Valida APENAS o
  # estado (teto de HP, range de death saves) — não revalida as escolhas de
  # criação (perícias, idiomas, features), que já foram validadas no create.
  def update_state
    @character.assign_attributes(state_params)

    @character.errors.clear
    @character.send(:state_values_valid)
    @character.send(:spent_values_valid)
    if @character.errors.empty? && @character.save(validate: false)
      render json: character_json(@character)
    else
      render json: { errors: @character.errors.full_messages }, status: :unprocessable_content
    end
  end

  # POST /characters/:id/rest   { type: "short" | "long" }
  # Descanso: recupera recursos de classe e espaços de magia gastos.
  # - short: recursos com recarga em descanso curto (Ki, Surto de Ação, ...) e,
  #   no Warlock, os espaços de magia;
  # - long: tudo.
  def rest
    unless @character.take_rest(params[:type])
      render json: { errors: [ "tipo de descanso inválido (use short ou long)" ] }, status: :unprocessable_content
      return
    end

    @character.save!(validate: false)
    render json: character_json(@character)
  end

  # DELETE /characters/:id
  def destroy
    @character.destroy
    head :no_content
  end

  private

  # Escopa ao usuário logado: um usuário nunca acessa personagem de outro.
  def set_character
    @character = current_user.characters.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    render json: { error: "Personagem não encontrado" }, status: :not_found
  end

  # Params do estado da ficha (HP atual/temp, death saves, gasto de recursos e
  # de espaços de magia). Os gastos chegam como hash { "nome/nível" => inteiro }.
  def state_params
    permitted = params.permit(
      :current_hp, :temp_hp, :death_save_successes, :death_save_failures,
      :copper, :silver, :gold,
      resources_spent: {}, spell_slots_spent: {}
    )
    %i[resources_spent spell_slots_spent].each do |key|
      permitted[key] = permitted[key].to_h if permitted.key?(key)
    end
    permitted
  end

  def character_params
    permitted = params.permit(
      :name, :level, :ability_score_method,
      :race_id, :subrace_id, :character_class_id, :subclass_id,
      :background_id, :alignment_id,
      :strength, :dexterity, :constitution, :intelligence, :wisdom, :charisma,
      :asi_strength, :asi_dexterity, :asi_constitution,
      :asi_intelligence, :asi_wisdom, :asi_charisma,
      :avatar,
      spell_ids: [], feat_ids: [], skill_ids: [], language_ids: [], proficiency_ids: [],
      feature_option_ids: []
    )
    # A associação de ferramentas/instrumentos escolhidos usa a chave
    # chosen_proficiency_ids; o cliente envia proficiency_ids.
    if permitted.key?(:proficiency_ids)
      permitted[:chosen_proficiency_ids] = permitted.delete(:proficiency_ids)
    end
    # As escolhas de feature usam chosen_feature_option_ids; o cliente envia
    # feature_option_ids.
    if permitted.key?(:feature_option_ids)
      permitted[:chosen_feature_option_ids] = permitted.delete(:feature_option_ids)
    end
    permitted
  end

  # Preenche o inventário inicial com o equipamento fixo da classe (apenas na
  # criação e se o personagem ainda não tiver itens).
  def populate_starting_equipment(character)
    return if character.character_items.exists?

    character.character_class.class_starting_equipments.includes(:equipment).each do |se|
      character.character_items.create(equipment: se.equipment, quantity: se.quantity, equipped: false)
    end
  end

  # Adiciona itens escolhidos pelo usuário (equipment_ids). Se o item já existe
  # no inventário (ex.: veio do equipamento inicial), incrementa a quantidade.
  def add_chosen_equipment(character)
    ids = params[:equipment_ids]
    return if ids.blank?

    Array(ids).map(&:to_i).uniq.each do |equipment_id|
      next unless Equipment.exists?(equipment_id)

      item = character.character_items.find_or_initialize_by(equipment_id: equipment_id)
      item.quantity = item.persisted? ? item.quantity + 1 : 1
      item.save
    end
  end
end
