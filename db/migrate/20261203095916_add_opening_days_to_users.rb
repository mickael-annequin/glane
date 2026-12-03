class AddOpeningDaysToUsers < ActiveRecord::Migration[8.1]
  def change
    add_column :users, :opening_days, :integer, array: true, default: []
  end
end
