class FoodLog < ApplicationRecord
  belongs_to :user
  
  MEAL_TYPES = %w[breakfast lunch dinner preworkout postworkout snacks].freeze
  
  validates :meal_type, presence: true, inclusion: { in: MEAL_TYPES }
  validates :food_name, presence: true
  validates :calories, presence: true, numericality: { greater_than_or_equal_to: 0 }
  validates :protein, presence: true, numericality: { greater_than_or_equal_to: 0 }
  validates :logged_at, presence: true
  
  scope :for_date, ->(date) { where(logged_at: date.beginning_of_day..date.end_of_day) }
  scope :by_meal_type, ->(type) { where(meal_type: type) }
end
