if ENV["S3_BUCKET"]
  Aws.config.update({region: ENV['S3_REGION'],
                     access_key_id: ENV['AWS_KEY'], secret_access_key: ENV['AWS_SECRET'] })
end

CarrierWave.configure do |config|
  if ENV["S3_BUCKET"]
    config.fog_provider = 'fog/aws'
    config.fog_credentials = {
      provider: 'AWS',
      aws_access_key_id: ENV['AWS_KEY'],
      aws_secret_access_key: ENV['AWS_SECRET'],
      region: ENV['S3_REGION'],
    }
    config.fog_directory = ENV['S3_BUCKET']
    config.storage = :fog
    config.fog_public = true # Allow Public access for emails and Landing page etc.
  else
    config.storage = :file
    config.root = "#{Rails.root}/public"
  end
end