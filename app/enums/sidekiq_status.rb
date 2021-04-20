##
#
class SidekiqStatus < ClassyEnum::Base; end

##
#
class SidekiqStatus::Started < SidekiqStatus
  def text
    'STARTED'
  end
end
