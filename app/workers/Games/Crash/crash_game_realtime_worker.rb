class Games::Crash::CrashGameRealtimeWorker
  include Sidekiq::Worker

  def perform(game_id)
    game = CrashGame.find_by(id: game_id)
    return unless game&.active?

    # Initialize broadcast service
    broadcast_service = GameBroadcastService.new('crash', game.company_id, game.id)

    # Calculate crash duration
    crash_duration = calculate_crash_duration(game.crash_multiplier)
    start_time = game.start_time
    end_time = start_time + crash_duration.seconds

    # Send updates every 100ms until crash
    update_interval = 0.1 # 100ms

    while Time.current < end_time
      current_multiplier = calculate_current_multiplier(start_time, Time.current)

      # Broadcast multiplier update
      broadcast_service.broadcast_crash_multiplier_update(
        current_multiplier,
        (Time.current - start_time).to_f
      )

      sleep(update_interval)
    end

    # Send final crash message
    broadcast_service.broadcast_crash_end(
      game.crash_multiplier,
      game.server_seed,
      get_prev_server_seed(game),
      game.seed_hash
    )
  end

  private

  def calculate_crash_duration(crash_multiplier)
    return 0.0 if crash_multiplier.to_f <= 1.0

    growth_rate = 0.07
    Math.log(crash_multiplier.to_f) / growth_rate
  end

  def calculate_current_multiplier(start_time, current_time)
    growth_rate = 0.07
    time_elapsed = (current_time - start_time).to_f

    if time_elapsed <= 0
      1.00
    else
      Math.exp(growth_rate * time_elapsed).round(2)
    end
  end

  def get_prev_server_seed(game)
    if game.round_number > 0
      ProvablyFairRandom.secret_for_round(game.company_id, game.round_number - 1)
    else
      ""
    end
  end
end
