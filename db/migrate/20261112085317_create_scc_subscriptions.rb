class CreateSccSubscriptions < ActiveRecord::Migration[7.0]
  def change
    create_table :scc_subscriptions do |t|
      t.references :scc_account, null: false, foreign_key: { on_delete: :cascade }
      t.integer :scc_id, null: false
      t.string :name
      t.string :subscription_type
      t.string :status
      t.datetime :starts_at
      t.datetime :expires_at
      t.integer :system_limit
      t.integer :systems_count
      t.integer :virtual_count
      t.text :regcode
      t.text :product_classes
      t.timestamps
    end
    add_index :scc_subscriptions, [:scc_account_id, :scc_id], unique: true

    create_table :scc_products_scc_subscriptions, id: false do |t| # rubocop:disable Rails/CreateTableWithTimestamps
      t.references :scc_product, null: false, foreign_key: { on_delete: :cascade }
      t.references :scc_subscription, null: false, foreign_key: { on_delete: :cascade }
    end
    add_index :scc_products_scc_subscriptions, [:scc_product_id, :scc_subscription_id],
      unique: true, name: 'index_scc_products_scc_subscriptions_unique'
  end
end
