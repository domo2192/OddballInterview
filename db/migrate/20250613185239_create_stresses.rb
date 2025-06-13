class CreateStresses < ActiveRecord::Migration[7.2]
  def change
    create_table :stresses do |t|
      t.references :user, null: false, foreign_key: true
      t.date :date
      t.integer :stress

      t.timestamps
    end
  end
end
