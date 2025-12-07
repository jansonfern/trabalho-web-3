class UpdateCommentsForProducts < ActiveRecord::Migration[8.1]
  def change
    if foreign_key_exists?(:comments, :events)
      remove_foreign_key :comments, :events
    end
    remove_reference :comments, :event if column_exists?(:comments, :event_id)
    add_reference :comments, :product, null: false, foreign_key: true
  end
end
