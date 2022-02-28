Mosaico.register_template('bulk-email', Rails.root.join('lib/templates/versafix'))
Mosaico::Engine.config.placeholder_backend = Mosaico::PlaceholderBackend.new
Mosaico::Engine.config.image_backend = Mosaico::ImageBackend.new
