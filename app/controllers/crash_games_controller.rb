class CrashGamesController < ApplicationController
  before_action :set_crash_game, only: %i[ show update destroy ]

  # GET /crash_games
  def index
    @crash_games = CrashGame.all

    render json: @crash_games
  end

  # GET /crash_games/1
  def show
    render json: @crash_game
  end

  # POST /crash_games
  def create
    @crash_game = CrashGame.new(crash_game_params)

    if @crash_game.save
      render json: @crash_game, status: :created, location: @crash_game
    else
      render json: @crash_game.errors, status: :unprocessable_entity
    end
  end

  # PATCH/PUT /crash_games/1
  def update
    if @crash_game.update(crash_game_params)
      render json: @crash_game
    else
      render json: @crash_game.errors, status: :unprocessable_entity
    end
  end

  # DELETE /crash_games/1
  def destroy
    @crash_game.destroy!
  end

  private
    # Use callbacks to share common setup or constraints between actions.
    def set_crash_game
      @crash_game = CrashGame.find(params.expect(:id))
    end

    # Only allow a list of trusted parameters through.
    def crash_game_params
      params.fetch(:crash_game, {})
    end
end
