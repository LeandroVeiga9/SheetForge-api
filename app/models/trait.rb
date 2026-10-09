class Trait < ApplicationRecord
  has_and_belongs_to_many :races, join_table: "races_traits"

  validates :name, presence: true, uniqueness: true
end
