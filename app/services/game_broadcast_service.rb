class GameBroadcastService
  def initialize(game_type, company_id, game_id)
    @game_type = game_type
    @company_id = company_id
    @game_id = game_id
    @channel_name = "game_#{game_type}_#{company_id}_#{game_id}"
  end

  # Broadcast game start event
  def broadcast_game_start
    ActionCable.server.broadcast(@channel_name, {
      type: 'game_start',
      game_type: @game_type,
      game_id: @game_id,
      company_id: @company_id,
      start_time: Time.current.iso8601,
      timestamp: Time.current.to_i
    })
  end

  # Broadcast game status update
  def broadcast_status_update(status, additional_data = {})
    ActionCable.server.broadcast(@channel_name, {
      type: 'status_update',
      game_type: @game_type,
      game_id: @game_id,
      company_id: @company_id,
      status: status,
      timestamp: Time.current.to_i,
      **additional_data
    })
  end

  # Broadcast real-time updates (like multiplier for crash games)
  def broadcast_realtime_update(data)
    ActionCable.server.broadcast(@channel_name, {
      type: 'realtime_update',
      game_type: @game_type,
      game_id: @game_id,
      company_id: @company_id,
      timestamp: Time.current.to_i,
      **data
    })
  end

  # Broadcast game end with results
  def broadcast_game_end(game_data)
    ActionCable.server.broadcast(@channel_name, {
      type: 'game_end',
      game_type: @game_type,
      game_id: @game_id,
      company_id: @company_id,
      timestamp: Time.current.to_i,
      **game_data
    })
  end

  # Game-specific broadcast methods
  def broadcast_crash_multiplier_update(current_multiplier, time_elapsed)
    broadcast_realtime_update({
      current_multiplier: current_multiplier,
      time_elapsed: time_elapsed
    })
  end

  def broadcast_crash_end(crash_multiplier, server_seed, prev_server_seed, seed_hash)
    broadcast_game_end({
      crash_multiplier: crash_multiplier,
      server_seed: server_seed,
      prev_server_seed: prev_server_seed,
      seed_hash: seed_hash
    })
  end
end
