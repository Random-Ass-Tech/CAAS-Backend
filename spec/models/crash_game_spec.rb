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
require 'rails_helper'

RSpec.describe CrashGame, type: :model do
  pending "add some examples to (or delete) #{__FILE__}"
end
