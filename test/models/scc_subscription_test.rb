require 'test_plugin_helper'

class SccSubscriptionTest < ActiveSupport::TestCase
  def setup
    @account = scc_accounts(:one)
  end

  def create_subscription(attrs = {})
    @account.scc_subscriptions.create!({ scc_id: 1, name: 'SLES', status: 'ACTIVE',
                                         regcode: 'TEST-REGCODE', system_limit: 10, systems_count: 2,
                                         product_classes: ['SLES'] }.merge(attrs))
  end

  test 'stores the regcode encrypted' do
    SccSubscription.any_instance.stubs(:encryption_key).returns('25d224dd383e92a7e0c82b8bf7c985e815f34cf5')
    subscription = create_subscription

    assert_equal 'TEST-REGCODE', subscription.reload.regcode
    raw = SccSubscription.connection.select_value("SELECT regcode FROM scc_subscriptions WHERE id = #{subscription.id}")
    assert_not_equal 'TEST-REGCODE', raw
  end

  test 'scc_id is unique per account' do
    create_subscription
    duplicate = @account.scc_subscriptions.new(scc_id: 1)

    assert_not duplicate.valid?
    assert scc_accounts(:two).scc_subscriptions.new(scc_id: 1).valid?
  end

  test 'product_classes is stored as a list' do
    assert_equal ['SLES'], create_subscription.reload.product_classes
  end

  test 'active only lists active subscriptions' do
    active = create_subscription(scc_id: 1, status: 'ACTIVE')
    create_subscription(scc_id: 2, status: 'EXPIRED')

    assert_equal [active], @account.scc_subscriptions.active.to_a
  end

  test 'free_systems? is true for unlimited or not yet full subscriptions' do
    assert SccSubscription.new(system_limit: -1, systems_count: 500).free_systems?
    assert SccSubscription.new(system_limit: 10, systems_count: 2).free_systems?
    assert_not SccSubscription.new(system_limit: 10, systems_count: 10).free_systems?
  end

  test 'links the products it covers' do
    subscription = create_subscription
    subscription.scc_products << scc_products(:one)

    assert_includes scc_products(:one).reload.scc_subscriptions, subscription
  end

  test 'is removed together with its account' do
    create_subscription

    assert_difference('SccSubscription.count', -1) { @account.destroy }
  end
end
