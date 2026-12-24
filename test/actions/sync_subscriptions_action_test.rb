require 'test_plugin_helper'

class SyncSubscriptionsActionTest < ActiveSupport::TestCase
  include Dynflow::Testing

  TEST_ENCRYPTION_KEY = '25d224dd383e92a7e0c82b8bf7c985e815f34cf5'.freeze

  def setup
    ::Actions::SccManager::SyncSubscriptions.any_instance.stubs(:encryption_key).returns(TEST_ENCRYPTION_KEY)
    SccSubscription.any_instance.stubs(:encryption_key).returns(TEST_ENCRYPTION_KEY)

    @account = scc_accounts(:one)
    @product = scc_products(:one)
    @account.scc_products << @product
    @scc_answer = [{ 'id' => 42, 'name' => 'SLES Subscription', 'type' => 'FULL', 'status' => 'ACTIVE',
                     'regcode' => 'SECRET-REGCODE', 'system_limit' => 10, 'systems_count' => 1,
                     'product_classes' => ['SLES'], 'product_ids' => [@product.scc_id],
                     'systems' => [{ 'login' => 'SCC_abc', 'password' => 'system-secret' }] }]
  end

  def run_phase
    ::SccManager.stubs(:get_scc_data).returns(@scc_answer)
    action = create_action(::Actions::SccManager::SyncSubscriptions)
    action.stubs(:action_subject)
    run_action(plan_action(action, @account))
  end

  def run_sync
    action = run_phase
    action.finalize
    action
  end

  test 'saves the subscriptions and links their products' do
    run_sync

    subscription = @account.scc_subscriptions.find_by!(scc_id: 42)
    assert_equal 'SECRET-REGCODE', subscription.regcode
    assert_equal ['SLES'], subscription.product_classes
    assert_equal [@product], subscription.scc_products.to_a
  end

  test 'updates an existing subscription instead of adding a second one' do
    @account.scc_subscriptions.create!(scc_id: 42, name: 'Old name', status: 'EXPIRED')

    assert_no_difference('SccSubscription.count') { run_sync }
    assert_equal 'ACTIVE', @account.scc_subscriptions.find_by!(scc_id: 42).status
  end

  test 'removes subscriptions SCC no longer returns' do
    @account.scc_subscriptions.create!(scc_id: 99, name: 'Old')

    run_sync

    assert_not @account.scc_subscriptions.exists?(scc_id: 99)
  end

  test 'keeps no regcode or system password readable in the task output' do
    action = run_phase
    output = action.output.to_json

    assert_not_includes output, 'SECRET-REGCODE'
    assert_not_includes output, 'system-secret'
    assert_equal ['SCC_abc'], action.output[:data].first['system_logins']
  end
end
