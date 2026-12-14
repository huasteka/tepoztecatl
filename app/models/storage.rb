class Storage < ApplicationRecord
  has_many :children, class_name: 'Storage', foreign_key: :parent_id, autosave: true, :dependent => :destroy
  belongs_to :parent, class_name: 'Storage', optional: true
  has_many :stocks, dependent: :restrict_with_error

  validates_presence_of :name, :code
  validates_uniqueness_of :code
end
