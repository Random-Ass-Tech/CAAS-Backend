module ProvablyFairRandom
  extend ActiveSupport::Concern

  # Generate a secret for a specific round using HMAC
  def self.secret_for_round(company_id, round_number)
    key = MasterSecret.get_master_secret(company_id)
    OpenSSL::HMAC.hexdigest("SHA256", key, round_number.to_s)
  end

  # Create a commitment hash from previous and current secrets
  def self.commitment(prev_secret, current_secret)
    Digest::SHA256.hexdigest("#{prev_secret}#{current_secret}")
  end

  # Generate a crash multiplier using Bustabit math
  def self.generate_crash_multiplier(seed_string, house_edge: 0.01, bias_factor: 1.05)
    game_hash_raw = Digest::SHA256.hexdigest(seed_string)
    num_32_bit_for_formula = game_hash_raw[0..7].to_i(16)
    num_32_bit_for_formula = 1 if num_32_bit_for_formula == 0

    # Handle edge case where random number is divisible by 33
    return 1.00 if num_32_bit_for_formula % 33 == 0

    # Calculate fair multiplier
    fair_multiplier = ((2**32).to_f / (num_32_bit_for_formula + 1)) * (1.0 - house_edge)
    fair_multiplier = [fair_multiplier, 1.00].max

    # Apply bias factor
    biased_multiplier = ((fair_multiplier - 1) / bias_factor) + 1
    biased_multiplier.round(2)
  end
end
