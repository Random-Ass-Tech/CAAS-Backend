class GameChannel < ApplicationCable::Channel
  def subscribed
    # Extract game type and ID from parameters
    @game_type = params[:game_type] # e.g., 'crash', 'dice', 'roulette'
    @game_id = params[:game_id]
    @company_id = params[:company_id]

    # Validate access to the game
    return reject unless can_access_game?

    # Stream from the specific game channel
    stream_from game_channel_name

    # Send initial game status
    send_game_status
  end

  def unsubscribed
    # Any cleanup when client disconnects
    Rails.logger.info "User #{current_user} disconnected from #{game_channel_name}"
  end

  def receive(data)
    # Handle any messages from the client
    # For most games, clients don't send messages, but you can handle them here
    Rails.logger.info "GameChannel received: #{data.inspect}"
    Rails.logger.info "Data class: #{data.class}"
    Rails.logger.info "Data keys: #{data.keys}" if data.respond_to?(:keys)

    case data['action_perform']
    when 'ping'
      Rails.logger.info "Processing ping request"
      transmit({ type: 'pong', timestamp: Time.current.to_i })
    when 'get_status'
      Rails.logger.info "Processing get_status request"
      send_game_status
    else
      Rails.logger.warn "Unknown action received: #{data['action_perform']}"
      Rails.logger.warn "Available keys: #{data.keys}" if data.respond_to?(:keys)
      transmit({ type: 'error', message: "Unknown action: #{data}" })
    end
  end

  private

  def game_channel_name
    "game_#{@game_type}_#{@company_id}_#{@game_id}"
  end

  def can_access_game?
    # Add your game access validation logic here
    # For example, check if user has access to this company/game
    return true # For now, allow all access
  end

  def send_game_status
    game = find_current_game
    return unless game

    transmit({
      type: 'game_status',
      game_type: @game_type,
      game_id: @game_id,
      company_id: @company_id,
      status: game.status,
      seed_hash: game.seed_hash,
      start_time: game.start_time,
      # Add game-specific data
      **game_specific_data(game)
    })
  end

  def find_current_game
    case @game_type
    when 'crash'
      CrashGame.find_by(id: @game_id, company_id: @company_id)
    when 'dice'
      # DiceGame.find_by(id: @game_id, company_id: @company_id)
      nil # Placeholder for future games
    when 'roulette'
      # RouletteGame.find_by(id: @game_id, company_id: @company_id)
      nil # Placeholder for future games
    else
      Rails.logger.error "Unknown game type: #{@game_type}"
      nil
    end
  end

  def game_specific_data(game)
    case @game_type
    when 'crash'
      {
        crash_multiplier: game.status == 'finished' ? game.crash_multiplier : nil,
        crash_time: game.crash_time
      }
    when 'dice'
      {
        dice_result: game.status == 'finished' ? game.dice_result : nil
      }
    when 'roulette'
      {
        roulette_number: game.status == 'finished' ? game.roulette_number : nil
      }
    else
      {}
    end
  end
end
