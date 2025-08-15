# == Schema Information
#
# Table name: master_secrets
#
#  id            :bigint           not null, primary key
#  master_secret :string           not null
#  game_type     :string           not null
#  created_at    :datetime         not null
#  updated_at    :datetime         not null
#  company_id    :bigint           not null
#
# Indexes
#
#  index_master_secrets_on_company_id  (company_id)
#
class MasterSecret < ApplicationRecord
  belongs_to :company

  def self.get_master_secret(company_id)
    master_secret = MasterSecret.find_by(company_id: company_id)
    master_secret.master_secret
  end
end
