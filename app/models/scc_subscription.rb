class SccSubscription < ApplicationRecord
  include Encryptable

  encrypts :regcode

  belongs_to :scc_account
  has_one :organization, through: :scc_account
  has_and_belongs_to_many :scc_products, join_table: :scc_products_scc_subscriptions

  serialize :product_classes, Array

  validates :scc_id, presence: true, uniqueness: { scope: :scc_account_id }

  scope :active, -> { where(status: 'ACTIVE') }

  # SCC uses -1 for "unlimited"
  def free_systems?
    system_limit == -1 || systems_count.to_i < system_limit.to_i
  end
end
