class Games::Crash::CrashGameRoundStartWorker
    include Sidekiq::Worker

    def perform(game_id)
      game = CrashGame.find_by(id: game_id)
      return unless game&.pending?

      game.update!(status: :active)

      # When the game finishes, trigger the NEXT round
      Games::Crash::CrashGameFinishWorker.perform_in(game.crash_time_seconds, game.id)
    end
end
