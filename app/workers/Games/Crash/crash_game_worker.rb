class Games::Crash::CrashGameWorker
  include Sidekiq::Worker

  ROUND_INTERVAL = 15.seconds # Total time between games
  PENDING_DELAY  = 5.seconds  # How long it stays in "pending" before starting

  def perform(company_id)
    last_round = CrashGame.where(company_id: company_id).maximum(:round_number) || 0

    CrashGame.create!(
        company_id: company_id,
        round_number: last_round + 1,
        start_time: Time.current,
        status: :pending,
      )

      # Schedule the next game after 15 seconds
      Games::Crash::CrashGameRoundStartWorker.perform_in(15.seconds, company_id)
  end
end
