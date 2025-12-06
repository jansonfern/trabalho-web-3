class Order < ApplicationRecord
  belongs_to :user
  has_many :order_items, dependent: :destroy
  has_many :products, through: :order_items

  validates :status, inclusion: { in: %w[pending approved rejected cancelled completed] }
  validates :total_amount, presence: true, numericality: { greater_than_or_equal_to: 0 }

  scope :pending, -> { where(status: 'pending') }
  scope :approved, -> { where(status: 'approved') }
  scope :rejected, -> { where(status: 'rejected') }
  scope :completed, -> { where(status: 'completed') }

  def calculate_total
    order_items.sum { |item| item.price * item.quantity }
  end

  def update_total!
    update(total_amount: calculate_total)
  end
end

