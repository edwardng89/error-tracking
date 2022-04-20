  ##
  # 
class SidekiqStatus < ClassyEnum::Base
end

  ##
  # 
class SidekiqStatus::Running < SidekiqStatus
  
    def text
      'RUNNING'
    end
  
  
end
  ##
  # 
class SidekiqStatus::Stopped < SidekiqStatus
  
    def text
      'STOPPED'
    end
  
  
end
