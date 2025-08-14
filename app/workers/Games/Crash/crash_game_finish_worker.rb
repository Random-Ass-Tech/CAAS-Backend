class Games::Crash::CrashGameFinishWorker
    include Sidekiq::Worker

    def perform(game_id)
      game = CrashGame.find_by(id: game_id)
      return unless game&.active?

      game.update!(status: :finished, crash_time: Time.current)

      # Start next game immediately after current finishes
      Games::Crash::CrashGameWorker.perform_async(game.company_id)
    end
end
