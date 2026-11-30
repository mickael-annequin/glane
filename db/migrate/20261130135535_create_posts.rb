class CreatePosts < ActiveRecord::Migration[8.1]
  def change
    create_table :posts do |t|
      t.string :name
      t.string :detail
      t.string :category
      t.integer :quantity
      t.string :unit
      t.date :limit_date
      t.string :other
      t.references :user, null: false, foreign_key: true

      t.timestamps
    end
  end
end
