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
#  status           :Integer           not null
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
    before_create :generate_seed_data
    before_create :generate_crash_multiplier

    def self.master_secret_for_company(company_id)
        CrashMasterSecret.find_by!(company_id: company_id).master_secret
    end

    def self.secret_for_round(company_id, round_number)
        key = master_secret_for_company(company_id)
        OpenSSL::HMAC.hexdigest("SHA256", key, round_number.to_s)
    end

    def self.commitment(prev_secret, current_secret)
        Digest::SHA256.hexdigest("#{prev_secret}#{current_secret}")
    end

    private

    def assign_seeds_and_commitment
        # Derive this round's secret from master secret + round number
        self.server_seed = self.class.secret_for_round(round_number)

        # Get previous round's secret (or empty for round 0)
        prev_secret =
          if round_number.to_i > 0
            self.class.secret_for_round(round_number - 1)
          else
            "" # for the very first round, if you want a defined commitment
          end

        # Commitment for this round ties prev+current
        self.seed_hash = self.class.commitment(prev_secret, server_seed)
    end

    # Provably fair crash multiplier (Bustabit math)
    def generate_crash_multiplier
        house_edge = 0.01 # 1% edge

        # Step 1: Hash server seed
        hash = Digest::SHA256.hexdigest(server_seed)
        num = hash.to_i(16)

        # Step 2: Bustabit special case (3% chance to bust instantly at 1.00x)
        if num % 33 == 0
        self.crash_multiplier = 1.00
        return
        end

        # Step 3: Formula
        e = ((2**32) / ((num >> 17) + 1)).floor * (1 - house_edge)
        self.crash_multiplier = (e / 100.0).round(2)
    end
end
