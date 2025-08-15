class UpdateTheColumnType < ActiveRecord::Migration[7.1]
  def change
    # Remove the old integer column
    remove_column :master_secrets, :company_id, :integer

    # Add the new foreign key reference
    add_reference :master_secrets, :company, null: false, foreign_key: true
  end
end
