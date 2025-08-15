# == Schema Information
#
# Table name: crash_games
#
#  id               :bigint           not null, primary key
#  company_id       :bigint           not null
#  round_number     :integer
#  start_time       :datetime         not null
#  crash_time       :datetime
#  crash_multiplier :decimal(10, 4)
#  server_seed      :text
#  seed_hash        :text             not null
#  status           :integer          not null
#  created_at       :datetime         not null
#  updated_at       :datetime         not null
#
# Indexes
#
#  index_crash_games_on_company_id  (company_id)
#
class CrashGame < ApplicationRecord
    include ProvablyFairRandom

    enum status: { pending: 0, active: 1, finished: 2 }

    before_create :assign_seeds_and_commitment
    before_create :generate_crash_multiplier
    before_create :set_crash_time

    def crash_time_seconds
        return 0 unless crash_time
        [ (crash_time - Time.current).to_i, 0 ].max
    end

    private

    def assign_seeds_and_commitment
      # Derive this round's secret from master secret + round number
      self.server_seed = ProvablyFairRandom.secret_for_round(company_id, round_number)

      # Get previous round's secret (or empty for round 0)
      prev_secret =
        if round_number.to_i > 0
          ProvablyFairRandom.secret_for_round(company_id, round_number - 1)
        else
          "" # for the very first round, if you want a defined commitment
        end

      # Commitment for this round ties prev+current
      self.seed_hash = ProvablyFairRandom.commitment(prev_secret, server_seed)
    end

    # Provably fair crash multiplier (Bustabit math)
    def generate_crash_multiplier
      game_seed_string = "#{server_seed}-#{round_number}"
      self.crash_multiplier = ProvablyFairRandom.generate_crash_multiplier(game_seed_string)

      Rails.logger.info "Crash calculation: final=#{self.crash_multiplier}"
    end

    def set_crash_time
      return unless crash_multiplier
      self.start_time ||= Time.current
      growth_rate = 0.07
      seconds_until_crash =
    if crash_multiplier.to_f <= 1.0
      0.0
    else
      Math.log(crash_multiplier.to_f) / growth_rate
    end
      self.crash_time = start_time + seconds_until_crash.seconds
    end
end
