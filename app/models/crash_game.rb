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
    enum status: { pending: 0, active: 1, finished: 2 }

    before_create :assign_seeds_and_commitment
    before_create :generate_crash_multiplier
    before_create :set_crash_time

    def self.secret_for_round(company_id, round_number)
        key = MasterSecret.get_master_secret(company_id)
        OpenSSL::HMAC.hexdigest("SHA256", key, round_number.to_s)
    end

    def self.commitment(prev_secret, current_secret)
        Digest::SHA256.hexdigest("#{prev_secret}#{current_secret}")
    end

    def crash_time_seconds
        return 0 unless crash_time
        [ (crash_time - Time.current).to_i, 0 ].max
    end

    private

    def assign_seeds_and_commitment
      # Derive this round's secret from master secret + round number
      self.server_seed = self.class.secret_for_round(company_id, round_number)

      # Get previous round's secret (or empty for round 0)
      prev_secret =
        if round_number.to_i > 0
          self.class.secret_for_round(company_id, round_number - 1)
        else
          "" # for the very first round, if you want a defined commitment
        end

      # Commitment for this round ties prev+current
      self.seed_hash = self.class.commitment(prev_secret, server_seed)
    end

    # Provably fair crash multiplier (Bustabit math)
    def generate_crash_multiplier
      house_edge = 0.01
      bias_factor = 1.05
      game_seed_string = "#{server_seed}-#{round_number}"
      game_hash_raw = Digest::SHA256.hexdigest(game_seed_string)

      num_32_bit_for_formula = game_hash_raw[0..7].to_i(16)

      num_32_bit_for_formula = 1 if num_32_bit_for_formula == 0
      if num_32_bit_for_formula % 33 == 0
        self.crash_multiplier = 1.00
        return
      end

      fair_multiplier = ((2**32).to_f / (num_32_bit_for_formula + 1)) * (1.0 - house_edge)
      self.crash_multiplier = [ fair_multiplier, 1.00 ].max
      biased_multiplier = ((fair_multiplier - 1) / bias_factor) + 1
      self.crash_multiplier = biased_multiplier.round(2)

      Rails.logger.info "Crash calculation: num=#{num_32_bit_for_formula}, final=#{self.crash_multiplier}"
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
