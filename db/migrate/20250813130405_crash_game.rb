class CrashGame < ActiveRecord::Migration[8.0]
  def change
    create_table :crash_games do |t|
      t.references :company, null: false, foreign_key: true, index: true
      t.integer :round_number
      t.datetime :start_time, null: false
      t.datetime :crash_time
      t.decimal :crash_multiplier, precision: 10, scale: 4
      t.text :server_seed
      t.text :seed_hash, null: false
      t.integer :status, null: false, default: 0

      t.timestamps
    end
  end
end
