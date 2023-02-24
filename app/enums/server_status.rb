##
#
class ServerStatus < ClassyEnum::Base
end

##
#
class ServerStatus::Online < ServerStatus
  def text
    'ONLINE'
  end
end

##
#
class ServerStatus::Offline < ServerStatus
  def text
    'OFFLINE'
  end
end
