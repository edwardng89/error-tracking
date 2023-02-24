##
# SignatureUploader Image Uploader -
class SignatureUploader < BaseUploader
  include CarrierWave::MiniMagick

  def extension_whitelist
    %w[jpg jpeg png]
  end

  # -- Uploader methods start --
  # -- Uploader methods end --

  version :thumb do
    process resize_to_fill: [100, 100]
  end
end
