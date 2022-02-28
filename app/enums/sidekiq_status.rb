##
#
class SidekiqStatus < ClassyEnum::Base
end

##
#
class SidekiqStatus::Started < SidekiqStatus
  def text
    'STARTED'
  end
end

##
#
class SidekiqStatus::Stopped < SidekiqStatus
  def text
    'STOPPED'
  end
end
