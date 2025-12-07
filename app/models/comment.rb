class Comment < ApplicationRecord
  belongs_to :user
  belongs_to :product

  validates :content, presence: true, length: { minimum: 3, maximum: 1000 }
end

