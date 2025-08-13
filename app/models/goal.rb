class Goal < ApplicationRecord
  belongs_to :user
  
  validates :daily_calories, presence: true, numericality: { greater_than: 0 }
  validates :daily_protein, presence: true, numericality: { greater_than: 0 }
end
