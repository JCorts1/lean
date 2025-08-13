class User < ApplicationRecord
  has_secure_password
  
  validates :email, presence: true, uniqueness: true
  validates :name, presence: true
  
  has_many :goals, dependent: :destroy
  has_many :food_logs, dependent: :destroy
end
