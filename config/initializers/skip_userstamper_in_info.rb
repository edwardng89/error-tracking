# Skip with_stamper in Rails::InfoController so we can still search etc. there
Rails.application.config.to_prepare do
  Rails::InfoController.skip_callback(:process_action, :around, :with_stamper, raise: false)
end
