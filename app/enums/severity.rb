##
# Level of importance or impact of this application error
class Severity < ClassyEnum::Base
end

##
# Informational notice or non-critical event.
class Severity::Info < Severity
  def text
    'Info'
  end
end

##
# Indicates potential issues that need attention
class Severity::Warning < Severity
  def text
    'Warning'
  end
end

##
# Represents a severe or system-breaking error.
class Severity::Critical < Severity
  def text
    'Critical'
  end
end
