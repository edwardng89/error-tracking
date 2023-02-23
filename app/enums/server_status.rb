
class ServerStatus < ClassyEnum::Base
end

class ServerStatus::Online < ServerStatus
end

class ServerStatus::Offline < ServerStatus
end
