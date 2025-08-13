class CreateFoodLogs < ActiveRecord::Migration[7.1]
  def change
    create_table :food_logs do |t|
      t.references :user, null: false, foreign_key: true
      t.string :meal_type
      t.string :food_name
      t.integer :calories
      t.decimal :protein
      t.datetime :logged_at

      t.timestamps
    end
  end
end
