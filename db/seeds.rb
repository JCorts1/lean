# Sample seed data for Lean application

# Create a test user
user = User.find_or_create_by!(email: 'test@example.com') do |u|
  u.name = 'Test User'
  u.password = 'password123'
  u.password_confirmation = 'password123'
end

# Create goals for the user
goal = Goal.find_or_create_by!(user: user) do |g|
  g.daily_calories = 2000
  g.daily_protein = 150
end

# Create some sample food logs for today
today = Date.current

# Breakfast
FoodLog.find_or_create_by!(
  user: user,
  meal_type: 'breakfast',
  food_name: 'Oatmeal with Berries'
) do |f|
  f.calories = 350
  f.protein = 12.0
  f.logged_at = today.beginning_of_day + 8.hours
end

FoodLog.find_or_create_by!(
  user: user,
  meal_type: 'breakfast',
  food_name: 'Greek Yogurt'
) do |f|
  f.calories = 150
  f.protein = 15.0
  f.logged_at = today.beginning_of_day + 8.5.hours
end

# Lunch
FoodLog.find_or_create_by!(
  user: user,
  meal_type: 'lunch',
  food_name: 'Grilled Chicken Salad'
) do |f|
  f.calories = 450
  f.protein = 35.0
  f.logged_at = today.beginning_of_day + 13.hours
end

# Pre-workout
FoodLog.find_or_create_by!(
  user: user,
  meal_type: 'preworkout',
  food_name: 'Banana'
) do |f|
  f.calories = 105
  f.protein = 1.3
  f.logged_at = today.beginning_of_day + 16.hours
end

# Post-workout
FoodLog.find_or_create_by!(
  user: user,
  meal_type: 'postworkout',
  food_name: 'Protein Shake'
) do |f|
  f.calories = 200
  f.protein = 25.0
  f.logged_at = today.beginning_of_day + 18.hours
end

# Dinner
FoodLog.find_or_create_by!(
  user: user,
  meal_type: 'dinner',
  food_name: 'Salmon with Quinoa'
) do |f|
  f.calories = 550
  f.protein = 40.0
  f.logged_at = today.beginning_of_day + 19.hours
end

# Snacks
FoodLog.find_or_create_by!(
  user: user,
  meal_type: 'snacks',
  food_name: 'Almonds'
) do |f|
  f.calories = 160
  f.protein = 6.0
  f.logged_at = today.beginning_of_day + 15.hours
end

puts "Seed data created successfully!"
puts "Test user: test@example.com / password123"
puts "Goals: #{goal.daily_calories} calories, #{goal.daily_protein}g protein"
puts "Sample food logs created for today"
