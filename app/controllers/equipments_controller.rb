class EquipmentsController < ApplicationController
  # GET /equipments
  # Filtro opcional: ?category=weapon|armor|adventuring-gear|tools|mounts-and-vehicles
  def index
    equipment = Equipment.order(:name)
    equipment = equipment.where(category: params[:category]) if params[:category].present?
    render json: equipment.map { |e| equipment_json(e) }
  end

  # GET /equipments/:id
  def show
    equipment = Equipment.find(params[:id])
    render json: equipment_json(equipment)
  rescue ActiveRecord::RecordNotFound
    render json: { error: "Equipamento não encontrado" }, status: :not_found
  end

  private

  def equipment_json(e)
    {
      id: e.id,
      name: e.name,
      category: e.category,
      cost: e.cost_quantity && { quantity: e.cost_quantity, unit: e.cost_unit },
      weight: e.weight,
      weapon: e.weapon? ? {
        category: e.weapon_category,
        range: e.weapon_range,
        damage_dice: e.damage_dice,
        damage_type: e.damage_type
      } : nil,
      armor: e.armor? ? {
        category: e.armor_category,
        base: e.armor_base,
        dex_bonus: e.armor_dex_bonus,
        max_dex_bonus: e.armor_max_dex_bonus,
        str_minimum: e.str_minimum,
        stealth_disadvantage: e.stealth_disadvantage
      } : nil
    }
  end
end
