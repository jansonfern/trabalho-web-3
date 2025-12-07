class CreateEvents < ActiveRecord::Migration[8.1]
  def change
    create_table :events do |t|
      t.string :title, null: false
      t.text :description
      t.datetime :date, null: false
      t.string :location
      t.references :user, null: false, foreign_key: true
      t.string :status, default: 'pending'

      t.timestamps
    end
  end
end
