class Notification < ApplicationRecord
  belongs_to :user

  validates :title, presence: true
  validates :message, presence: true
  validates :notification_type, inclusion: { in: %w[order_created order_approved order_rejected order_completed product_approved product_rejected comment_created] }

  scope :unread, -> { where(read: false) }
  scope :read, -> { where(read: true) }

  def mark_as_read!
    update(read: true)
  end
end

