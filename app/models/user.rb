class User < ApplicationRecord
  has_secure_password

  belongs_to :role
  has_many :products, dependent: :destroy
  has_many :orders, dependent: :destroy
  has_many :comments, dependent: :destroy
  has_many :notifications, dependent: :destroy

  validates :name, presence: true
  validates :email, presence: true, uniqueness: true, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :password, length: { minimum: 6 }, if: -> { new_record? || !password.nil? }

  # Helper methods for role checking
  def admin?
    role.name == 'admin'
  end

  def manager?
    role.name == 'manager'
  end

  def customer?
    role.name == 'customer'
  end
end

