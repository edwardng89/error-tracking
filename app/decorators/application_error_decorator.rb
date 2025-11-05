class ApplicationErrorDecorator < ApplicationDecorator
  delegate_all
  # Methods Start
  # Methods End

  ##
  # @return [Hash] A hash of data we want in the XLSX export
  def as_xls
    {
      # Columns Start
      'First Occurrence' => first_occurrence_at,
      'Last Occurence' => last_occurrence_at,
      'Notified At' => notified_at,
      'Occurrences Count' => occurrences_count,
      'Omega Task ID' => omega_task_id,
      'Severity' => severity
      # Columns End
    }
  end
end
