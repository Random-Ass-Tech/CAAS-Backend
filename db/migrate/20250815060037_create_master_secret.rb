class CreateMasterSecret < ActiveRecord::Migration[7.1]
  def change
    create_table :master_secrets do |t|
      t.string :master_secret, null: false
      t.string :game_type, null: false
      t.integer :company_id, null: false

      t.timestamps
    end
  end
end
