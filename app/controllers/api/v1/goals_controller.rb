class Api::V1::GoalsController < ApplicationController
  before_action :require_authentication
  before_action :set_goal, only: [:show, :update, :destroy]

  def index
    goals = current_user.goals
    render json: { goals: goals.map { |goal| goal_data(goal) } }
  end

  def show
    render json: { goal: goal_data(@goal) }
  end

  def create
    goal = current_user.goals.build(goal_params)
    
    if goal.save
      render json: { goal: goal_data(goal) }, status: :created
    else
      render json: { errors: goal.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def update
    if @goal.update(goal_params)
      render json: { goal: goal_data(@goal) }
    else
      render json: { errors: @goal.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def destroy
    @goal.destroy
    head :no_content
  end

  private

  def set_goal
    @goal = current_user.goals.find(params[:id])
  end

  def goal_params
    params.require(:goal).permit(:daily_calories, :daily_protein)
  end

  def goal_data(goal)
    {
      id: goal.id,
      daily_calories: goal.daily_calories,
      daily_protein: goal.daily_protein,
      user_id: goal.user_id,
      created_at: goal.created_at,
      updated_at: goal.updated_at
    }
  end
end
