class Games::Crash::CrashGameRoundStartWorker
    include Sidekiq::Worker

    def perform(game_id)
      game = CrashGame.find_by(id: game_id)
      return unless game&.pending?

      game.update!(status: :active)

      # Initialize broadcast service and publish game start
      broadcast_service = GameBroadcastService.new('crash', game.company_id, game.id)
      broadcast_service.broadcast_game_start

      # Start real-time updates immediately
      Games::Crash::CrashGameRealtimeWorker.perform_async(game_id)

      # When the game finishes, trigger the NEXT round
      Games::Crash::CrashGameFinishWorker.perform_in(game.crash_time_seconds, game.id)
    end
end
