class RenameEventsToProducts < ActiveRecord::Migration[8.1]
  def change
    rename_table :events, :products
    remove_column :products, :date, :datetime
    remove_column :products, :location, :string
    rename_column :products, :title, :name
    add_column :products, :price, :decimal, precision: 10, scale: 2, null: false
    add_column :products, :stock_quantity, :integer, default: 0
    add_column :products, :category, :string
    change_column_null :products, :name, false
  end
end
