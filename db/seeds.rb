# Stop seeds if any records exist in the database
# (excluding Devise users and internal tables)

ActiveRecord::Base.connection.tables.each do |table|
  klass = begin
    table.classify.constantize
  rescue StandardError
    nil
  end

  # Skip internal/system tables and Devise users
  next if klass.nil? ||
          table.in?(%w[schema_migrations ar_internal_metadata]) ||
          klass == User

  # Abort seeding if any other data already exists
  if klass.respond_to?(:any?) && klass.any?
    puts "  Table '#{table}' already has data — skipping seeds."
    return
  end
end

puts " Running database seeds..."

begin
  Tempest::Setting.find_or_create_by!(
    sender_address: "no-reply@mindvision.com.au"
  )
  puts " Tempest::Setting created or already exists."
rescue => e
  puts " Failed to create Tempest::Setting: #{e.message}"
end


begin
  user = User.where(email: "developer@mindvision.com.au").find_or_initialize_by(
    role: "super_user",
    first_name: "Mindvision",
    last_name: "Interactive"
  )

  # Use ENV password if provided, otherwise fallback to "password"
  user.password = ENV.fetch("ADMIN_PASSWORD", "password")
  user.password_confirmation = user.password

  user.save!(validate: false)

  puts " Developer user ready!"
  puts "   Email:    developer@mindvision.com.au"
  puts "   Password: #{user.password}"
  puts "   Role:     #{user.role}"
rescue => e
  puts " Failed to create developer user: #{e.message}"
end

ActiveRecord::Base.transaction do
  # -- Model seeds start --
  # Add more seeds here if needed
  # -- Model seeds end --
end

puts " Seeding complete!"
