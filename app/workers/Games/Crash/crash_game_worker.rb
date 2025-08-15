class Games::Crash::CrashGameWorker
  include Sidekiq::Worker

  def perform(company_id)
    last_round = CrashGame.where(company_id: company_id).maximum(:round_number) || 0

    game = CrashGame.create!(
        company_id: company_id,
        round_number: last_round + 1,
        start_time: Time.current,
        status: :pending,
      )

      # Schedule the next game after 15 seconds
      Games::Crash::CrashGameRoundStartWorker.perform_in(15.seconds, game.id)
  end
end
