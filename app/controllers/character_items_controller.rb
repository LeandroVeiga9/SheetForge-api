class CharacterItemsController < ApplicationController
  include Authenticatable
  include CharacterSerialization

  before_action :authenticate_user!
  before_action :set_character

  # POST /characters/:character_id/items  { equipment_id, quantity? }
  # Adiciona um item ao inventário. Se já existir, incrementa a quantidade.
  def create
    equipment = Equipment.find_by(id: params[:equipment_id])
    return render json: { error: "Equipamento não encontrado" }, status: :not_found unless equipment

    qty = [ params[:quantity].to_i, 1 ].max
    item = @character.character_items.find_or_initialize_by(equipment: equipment)
    item.quantity = item.persisted? ? item.quantity + qty : qty

    if item.save
      render json: character_json(@character), status: :created
    else
      render json: { errors: item.errors.full_messages }, status: :unprocessable_content
    end
  end

  # PATCH /characters/:character_id/items/:id  { quantity?, equipped? }
  # `:id` é o equipment_id do item no inventário.
  def update
    item = @character.character_items.find_by(equipment_id: params[:id])
    return render json: { error: "Item não encontrado" }, status: :not_found unless item

    item.quantity = params[:quantity].to_i if params.key?(:quantity)
    item.equipped = ActiveModel::Type::Boolean.new.cast(params[:equipped]) if params.key?(:equipped)

    # Quantidade <= 0 remove o item.
    if item.quantity.to_i <= 0
      item.destroy
      return render json: character_json(@character)
    end

    if item.save
      render json: character_json(@character)
    else
      render json: { errors: item.errors.full_messages }, status: :unprocessable_content
    end
  end

  # DELETE /characters/:character_id/items/:id  (:id = equipment_id)
  def destroy
    item = @character.character_items.find_by(equipment_id: params[:id])
    item&.destroy
    render json: character_json(@character)
  end

  private

  def set_character
    @character = current_user.characters.find(params[:character_id])
  rescue ActiveRecord::RecordNotFound
    render json: { error: "Personagem não encontrado" }, status: :not_found
  end
end
