class Language < ApplicationRecord
  has_and_belongs_to_many :races, join_table: "races_languages"

  validates :name, presence: true, uniqueness: true
end
