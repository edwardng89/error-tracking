class TempestDecorator < Draper::Decorator
  ##
  # Display a shortened version of the period for the Event
  # @return (String)
  def calendar_date
    standard_format = 'calendar_display'
    starts_at_format = "#{standard_format}#{'_no_time' if respond_to?(:starts_at) &&
      starts_at == starts_at&.midnight}".to_sym
    if respond_to?(:ends_at) && ends_at&.present?

      ends_at_format = "#{standard_format}#{'_no_time' if ends_at == ends_at.midnight}".to_sym

      # Avoid duplicating data in the end date
      # e.g. Sat, 31 Mar 2018 10:00am - 7:00pm (same day)
      # Fri, 30 Mar 2018 10:00am - Sat, 31 Mar 7:00pm (same month)
      # Sat, 31 Mar 2018 10:00am - Sun, 1 Apr 7:00pm 2018 (same year)
      finish = if ends_at == starts_at || (ends_at.to_date == starts_at&.to_date && ends_at == ends_at.midnight)
                 ''
               # if we are on the same day then only show end time (we know it exists since we checked above)
               elsif ends_at.to_date == starts_at&.to_date
                 " - #{ends_at.strftime(Time::DATE_FORMATS[ends_at_format][/%-?[lIH].*/, 0])}"
               elsif ends_at.year == starts_at&.year # if we are on the same year then avoid duplicating year
                 " - #{ends_at.strftime(Time::DATE_FORMATS[ends_at_format].gsub(/\s*%-?[yYC]/, ''))}"
               else
                 " - #{ends_at.to_s(ends_at_format)}"
               end
    end
    start = respond_to?(:starts_at) ? starts_at&.to_s(starts_at_format) : ''

    "#{start}#{finish}"
  end

  ##
  # @return (String) The datetime of creation plus the #to_s value of the creator
  def created
    str = []
    str << object.created_at if object.respond_to?(:created_at) && object.created_at.present?

    if object.respond_to?(:creator) && object.creator
      str << 'by'
      str << object.creator
    end

    str.join(' ').strip.html_safe
  end

  ##
  # @return (String) The datetime of last update plus the #to_s value of the updater
  def updated
    str = []
    str << object.updated_at if object.respond_to?(:updated_at) && object.updated_at.present?

    if object.respond_to?(:updater) && object.updater
      str << 'by'
      str << object.updater
    end

    str.join(' ').strip.html_safe
  end

  def full_name
    [first_name, last_name].reject(&:blank?).join(' ')
  end

  def given_names
    first_name << (middle_name.present? ? ', ' + middle_name : '')
  end

  ##
  # Default display_name based on class name consider Tempest/Yuldi Projects
  # @return (String)
  def display_name
    object.respond_to?(:display_name) ? object.display_name : object.class.name.titleize
  end

  ##
  # Friendly filename based on the class and any extras
  # @param classname [String]
  # @param extras [String]
  # @return (String)
  def self.xls_filename(classname, extras = nil)
    filename = "#{Date.current.to_formatted_s(:xls)}_#{classname.classify.constantize.new
                                                                .decorate.display_name}"
    filename << "_#{extras}" if extras
    filename
  end
end
