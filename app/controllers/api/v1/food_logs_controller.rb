class Api::V1::FoodLogsController < ApplicationController
  before_action :require_authentication
  before_action :set_food_log, only: [:show, :update, :destroy]

  def index
    date = params[:date] ? Date.parse(params[:date]) : Date.current
    food_logs = current_user.food_logs.for_date(date)
    
    # Calculate daily totals
    daily_calories = food_logs.sum(:calories)
    daily_protein = food_logs.sum(:protein)
    
    # Get user's goals for progress calculation
    current_goal = current_user.goals.last
    
    render json: {
      food_logs: food_logs.map { |log| food_log_data(log) },
      daily_totals: {
        calories: daily_calories,
        protein: daily_protein
      },
      goals: current_goal ? goal_data(current_goal) : nil,
      progress: current_goal ? calculate_progress(daily_calories, daily_protein, current_goal) : nil
    }
  end

  def show
    render json: { food_log: food_log_data(@food_log) }
  end

  def create
    food_log = current_user.food_logs.build(food_log_params)
    food_log.logged_at ||= Time.current
    
    if food_log.save
      render json: { food_log: food_log_data(food_log) }, status: :created
    else
      render json: { errors: food_log.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def update
    if @food_log.update(food_log_params)
      render json: { food_log: food_log_data(@food_log) }
    else
      render json: { errors: @food_log.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def destroy
    @food_log.destroy
    head :no_content
  end

  private

  def set_food_log
    @food_log = current_user.food_logs.find(params[:id])
  end

  def food_log_params
    params.require(:food_log).permit(:meal_type, :food_name, :calories, :protein, :logged_at)
  end

  def food_log_data(food_log)
    {
      id: food_log.id,
      meal_type: food_log.meal_type,
      food_name: food_log.food_name,
      calories: food_log.calories,
      protein: food_log.protein,
      logged_at: food_log.logged_at,
      user_id: food_log.user_id
    }
  end

  def goal_data(goal)
    {
      id: goal.id,
      daily_calories: goal.daily_calories,
      daily_protein: goal.daily_protein
    }
  end

  def calculate_progress(daily_calories, daily_protein, goal)
    calorie_percentage = (daily_calories.to_f / goal.daily_calories * 100).round(1)
    protein_percentage = (daily_protein.to_f / goal.daily_protein * 100).round(1)
    
    {
      calories: {
        remaining: goal.daily_calories - daily_calories,
        percentage: calorie_percentage,
        status: progress_status(calorie_percentage)
      },
      protein: {
        remaining: goal.daily_protein - daily_protein,
        percentage: protein_percentage,
        status: progress_status(protein_percentage)
      }
    }
  end

  def progress_status(percentage)
    case percentage
    when 0..50
      'danger'  # Red - too far from goal
    when 51..80
      'warning' # Yellow - getting closer
    when 81..100
      'success' # Green - reached goal
    else
      'exceeded' # Blue with neon - exceeded goal
    end
  end
end
