# Points the flight foreign keys at the airports table and sends development
# emails to the browser with letter_opener.
path = Dir["db/migrate/*_create_flights.rb"].first or abort("flights migration missing")
text = File.read(path)
%w[departure_airport arrival_airport].each do |name|
  text.sub!("t.references :#{name}, null: false, foreign_key: true",
            "t.references :#{name}, null: false, foreign_key: { to_table: :airports }") or abort("#{name} not found")
end
File.write(path, text)

dev = "config/environments/development.rb"
text = File.read(dev)
text.sub!(/\nend\s*\z/, <<~RUBY) or abort("development.rb end not found")

  # Open emails in the browser instead of sending them.
  config.action_mailer.delivery_method = :letter_opener
  config.action_mailer.perform_deliveries = true
end
RUBY
File.write(dev, text)
