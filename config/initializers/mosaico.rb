Mosaico.register_template('versafix', Rails.root.join('lib/templates/versafix'))

Rails.application.reloader.to_prepare do
  Mosaico::Engine.config.placeholder_backend = Mosaico::PlaceholderBackend.new
  Mosaico::Engine.config.image_backend = Mosaico::ImageBackend.new
end
