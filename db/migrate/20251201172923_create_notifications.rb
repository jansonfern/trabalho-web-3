class CreateNotifications < ActiveRecord::Migration[8.1]
  def change
    create_table :notifications do |t|
      t.string :title, null: false
      t.text :message, null: false
      t.references :user, null: false, foreign_key: true
      t.boolean :read, default: false
      t.string :notification_type, null: false

      t.timestamps
    end
  end
end
