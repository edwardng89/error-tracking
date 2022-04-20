# Stop Seeds if any records exist in the database.
# Note: This isn't ideal in the fact that if data is created in migrations then this would fail
ActiveRecord::Base.connection.tables.each do |table|
  table = table.classify.constantize rescue nil
  if table && table.respond_to?(:any?)
    return if table.any?
  end
end

# If something fails prefer to start again based on the above code to avoid re-runs
ActiveRecord::Base.transaction do
  user = User.where(email: 'developer@mindvision.com.au').find_or_initialize_by(
    role: 'super_user', first_name: 'Mindvision', last_name: 'Interactive')
  user.password = ENV['ADMIN_PASSWORD']
  user.password_confirmation = ENV['ADMIN_PASSWORD']
  user.save!(validate: false)

  # -- Model seeds start --
  # -- Model seeds end --
end
