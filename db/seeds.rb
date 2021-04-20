user = User.where(email: 'developer@mindvision.com.au').find_or_initialize_by(
    role: 'super_user', first_name: 'Mindvision', last_name: 'Interactive')
user.password = ENV['ADMIN_PASSWORD']
user.password_confirmation = ENV['ADMIN_PASSWORD']
user.save!(validate: false)

# This comes after we try to create a User.
# Stop Seeds if any records exist in the database.
ActiveRecord::Base.connection.tables.each do |table|
  table = table.classify.constantize rescue nil
  if table
    table.any?
    return
  end
end

# -- Model seeds start --
# -- Model seeds end --
