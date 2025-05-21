require 'sidekiq-scheduler'

##
# Handles Comm Triggers
class CommTriggerWorker
  include Sidekiq::Worker

  ##
  # Runs through the comm triggers and sends valid comms based on trigger rules to determine valid communication
  # to send at the correct times.
  # @param [integer] trigger_id
  # @param [boolean] preview
  def perform(trigger_id = nil, preview = false)
    triggers = trigger_id.present? ? CommTrigger.where(id: trigger_id) : CommTrigger.active(true)
    recipients = []

    triggers = triggers.where("last_checked IS NULL OR NOW() >= (last_checked + INTERVAL '20 minutes')") unless preview

    triggers.each do |trigger|
      source = trigger.anchor_model.safe_constantize

      return unless source.present?

      # Get the base collection of valid records from the rule then apply the scopes each trigger
      base_records = source.all

      scopes  = trigger.scopes.present? ? JSON.parse(trigger.scopes).reject(&:blank?) : []
      records = base_records

      scopes.each do |scope|
        records = records.send(scope.to_sym)
      end

      records = records.required_connections if records.respond_to?(:required_connections)

      if trigger.effective_from.present?
        # Changed from select to improve on N+1
        begin
          effective_records = records.where("#{trigger
            .anchor_date_field} IS NOT NULL AND #{trigger.anchor_date_field} >= ?",
                                            trigger.effective_from.in_time_zone.beginning_of_day)
          # forces call of query to check if above works, and correctly falls back to below when it doesn't
          effective_records.load
        rescue StandardError
          # fallback as known issue if anchor_date_field is not unique query will fail
          effective_records = records.select do |a|
            a.send(trigger.anchor_date_field.to_sym).present? && a
              .send(trigger.anchor_date_field.to_sym) >= trigger.effective_from.in_time_zone.beginning_of_day
          end
        end
      else
        effective_records = records
      end

      records = effective_records

      time_to_send = true

      if trigger.send_day.nil? || trigger.send_day.to_s != 'calendar_date'
        send_at = if trigger.time_to_send.present?
                    DateTime.current.change({ hour: trigger.time_to_send.hour.to_i,
                                              min: trigger.time_to_send.min.to_i })
                  else
                    DateTime.current
                  end

        if trigger.send_day.present?
          case trigger.send_day.to_s
          when 'first_of_month'
            send_at.change({ day: 1 })
          when 'fifteenth_of_month'
            send_at.change({ day: 15 })
          else
            next_of_day = Date.current + ((trigger.send_day.day_value - Date.current.wday) % 7)
            send_at.change({ day: next_of_day.day.to_i, month: next_of_day.month.to_i, year: next_of_day.year.to_i })
          end
        end

        time_to_send = send_at >= 10.minutes.ago && send_at <= 10.minutes.from_now if send_at.present?
      elsif trigger.send_day.to_s == 'calendar_date'
        time_to_send = trigger.calendar_time_to_send >= 10.minutes.ago && trigger.calendar_time_to_send <= 10.minutes.from_now
      end

      # Loop through the records filtered from the source model based on initial trigger rules
      records.each do |record|
        disqualified = false
        date_source     = trigger.anchor_date_field
        timing          = trigger.timing.to_s
        interval        = trigger.interval
        interval_qty    = trigger.qty

        # FIXME: direct to is handle in dispatch methods, this logic here can likely be improved in the future
        send_to = record.user

        if trigger.receiver_local_time && (send_to.respond_to?(:timezone) && send_to.timezone.present?)
          Time.zone = send_to.timezone
        end

        # FIXME: add this handling when concept of unsubscribed added to the devise model
        # next if template.allow_unsubscribe && send_to.

        comm = Comm.new(user: send_to, comm_trigger: trigger, trigger_record: record, recipient: send_to)

        # If trigger set to check for existing look to see if we already have a letter matching that
        # which we are trying to create
        existing_comms = Comm.where(user: send_to, comm_trigger: trigger, trigger_record: record)

        # Do not send if receiver already has a comm that disqualifies it
        if trigger.disqualifying_comms.any?
          disqualified = send_to.comms.where(comm_template_id: trigger.disqualifying_comm_ids).any?
        end

        next if disqualified

        # Don't proceed further if we already have an previously sent comm
        next if trigger.allow_repeats == false && existing_comms.present?

        # Has received a comm within the days between interval
        # FIXME can possibly scope out before loop
        if trigger.mindaysbetweencomms.present? && existing_comms.present? && Date.current < (
          existing_comms.order(created_at: :desc).first.created_at.to_date + trigger
            .mindaysbetweencomms.to_i.days)

          next
        end

        templates = trigger.comm_templates.active_template.in_order(:sort_order).pluck(:id)

        next unless templates.any?

        if existing_comms.present?
          last_template_id = existing_comms.order(created_at: :desc).first.comm_template_id
          position_index = templates.index(last_template_id)

          if last_template_id == templates.last
            next_position = templates.first if trigger.repeat_variation.to_s == 'repeat_on_last'
          else
            next_position = templates[position_index + 1]
          end
        else
          next_position = templates.first
        end

        next unless next_position.present?

        template = CommTemplate.find_by(id: next_position)
        comm.comm_template_id = next_position
        current_template = CommTemplate.find_by(id: next_position)
        date = record.send(date_source.to_sym) if date_source.present?

        # Use the sending rules to check if record meets the requirements of the trigger to be
        # sent
        begin
          send_comm = case timing
                      when 'immediate_when_set'
                        true
                      when 'on_anchor_date'
                        date.to_date == Date.current
                      when 'n_after_anchor_date'
                        ((date + interval_qty.send(interval.to_sym)) <= DateTime.current.in_time_zone)
                      when 'n_before_anchor_date'
                        (DateTime.current.in_time_zone >= (date - interval_qty.send(interval.to_sym)))
                      else
                        false
                      end
        rescue StandardError
          send_comm = false
        end

        # Preview Recipients information
        if preview && send_comm
          direct_addresses = nil
          direct = template.direct_to

          direct_addresses = direct.receiver(comm) if direct.present?
          recipients.push({ receiver: send_to, direct_to: template.direct_to, direct_email: direct_addresses })
        end

        next unless send_comm && !preview && time_to_send

        # Don't call attachment method until now as some letters will be generating the attachment
        # in the method call directly above
        attachment = template.comm_attachments.present? ? template.comm_attachments.map(&:file) : []
        comm.save
        comm.dispatch(attachment, trigger.id)

        next unless current_template.comm_templates.present?

        current_template.comm_templates.includes(:comm_attachments).each do |additional_template|
          additional_attachments = additional_template.comm_attachments.present? ? additional_template.comm_attachments.map(&:file) : []
          additional_comm = additional_template.comms.create(user: send_to, comm_trigger: trigger,
                                                             trigger_record_id: record.id)
          additional_comm.dispatch(additional_attachments, trigger.id)
        end
      end

      trigger.update(last_checked: DateTime.current.in_time_zone) unless preview
    end

    recipients if preview
  end
end
