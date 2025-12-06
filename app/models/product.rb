class Product < ApplicationRecord
  belongs_to :user
  has_many :order_items, dependent: :destroy
  has_many :orders, through: :order_items
  has_many :comments, dependent: :destroy

  validates :name, presence: true
  validates :description, presence: true
  validates :price, presence: true, numericality: { greater_than: 0 }
  validates :stock_quantity, presence: true, numericality: { greater_than_or_equal_to: 0 }
  validates :status, inclusion: { in: %w[pending approved rejected cancelled] }
  validates :category, presence: true

  scope :approved, -> { where(status: 'approved') }
  scope :available, -> { where('stock_quantity > 0') }
  scope :by_category, ->(category) { where(category: category) }

  def in_stock?
    stock_quantity > 0
  end

  def reduce_stock(quantity)
    update(stock_quantity: stock_quantity - quantity) if stock_quantity >= quantity
  end
end

