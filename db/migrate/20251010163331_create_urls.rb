class CreateUrls < ActiveRecord::Migration[8.0]
  def change
    create_table :urls do |t|
      t.references :user, null: false, foreign_key: true
      t.text :original_url
      t.string :short_code
      t.integer :visits
      t.string :title
      t.datetime :expires_at

      t.timestamps
    end
    add_index :urls, :short_code
  end
end
