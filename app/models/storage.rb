class Storage < ApplicationRecord
  belongs_to :parent, class_name: "Storage", optional: true
  has_many :children, class_name: "Storage", foreign_key: :parent_id, inverse_of: :parent, dependent: :destroy
  has_many :stocks, dependent: :restrict_with_error

  validates :name, presence: true
  validates :code, presence: true, uniqueness: true
end
