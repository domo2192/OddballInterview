class CreateMoods < ActiveRecord::Migration[7.2]
  def change
    create_table :moods do |t|
      t.references :user, null: false, foreign_key: true
      t.date :date
      t.integer :mood

      t.timestamps
    end

      add_index :moods, [:user_id, :date], unique: true
  end
end
