class RenameEnrollmentsToOrders < ActiveRecord::Migration[8.1]
  def change
    rename_table :enrollments, :orders
    if index_exists?(:orders, [:user_id, :event_id])
      remove_index :orders, [:user_id, :event_id]
    end
    if foreign_key_exists?(:orders, :events)
      remove_foreign_key :orders, :events
    end
    remove_reference :orders, :event if column_exists?(:orders, :event_id)
    add_column :orders, :total_amount, :decimal, precision: 10, scale: 2, default: 0.0
    add_column :orders, :delivery_address, :text
  end
end
