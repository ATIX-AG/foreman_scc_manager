module Actions
  module SccManager
    class SyncSubscriptions < Actions::EntryAction
      include EncryptValue

      def plan(scc_account)
        action_subject(scc_account)
        plan_self(id: scc_account.id,
          base_url: scc_account.base_url,
          login: scc_account.login,
          password: encrypt_field(scc_account.password))
      end

      def run
        subscriptions = ::SccManager.get_scc_data(input.fetch(:base_url),
          '/connect/organizations/subscriptions',
          input.fetch(:login),
          decrypt_field(input.fetch(:password)))
        output[:data] = subscriptions.map { |subscription| keep_needed_fields(subscription) }
      rescue StandardError => e
        ::Foreman::Logging.logger('foreman_scc_manager').error "Error while synchronizing SCC subscriptions: #{e}"
        error! e.to_s
      end

      def finalize
        # this is only executed if 'run' succeeds
        subscriptions = output.fetch(:data).map do |subscription|
          subscription.merge('regcode' => decrypt_field(subscription['regcode']))
        end
        SccAccount.find(input.fetch(:id)).update_scc_subscriptions(subscriptions)
      end

      def rescue_strategy
        Dynflow::Action::Rescue::Fail
      end

      def humanized_name
        _('Sync SUSE subscriptions (Subscriptions)')
      end

      def humanized_output
        output.dup.update(data: 'Trimmed')
      end

      private

      def keep_needed_fields(subscription)
        subscription.slice('id', 'name', 'type', 'status', 'starts_at', 'expires_at',
          'system_limit', 'systems_count', 'virtual_count', 'product_classes', 'product_ids')
                    .merge('regcode' => encrypt_field(subscription['regcode']),
                      'system_logins' => (subscription['systems'] || []).map { |system| system['login'] })
      end
    end
  end
end
