module UserSortable
  extend ActiveSupport::Concern

  included do
    class_attribute :sort_scopes
    class_attribute :default_sort_option

    ActiveRecord::Relation.send :include, RelationExt
  end

  module RelationExt
    attr_accessor :last_user_sort_key
    attr_accessor :last_user_direction

    def last_user_sort
      if last_user_sort_key
        [
          last_user_sort_key,
          if respond_to?(:reverse_order_value)
            (last_user_direction != reverse_order_value)
          else
            false
          end
        ]
      end
    end
  end

  module ClassMethods
    def sort_option(name, scope_body = nil, options = nil)
      if Hash === scope_body && options.nil?
        scope_body, options = nil, scope_body
      end
      options ||= {}

      case scope_body
      when nil
        block = -> { order(name) }
      when String, Symbol
        block = -> { order(scope_body) }
      when Array
        block = -> { order(*scope_body) }
      when Proc
        block = scope_body
      else
        raise ArgumentError,
              "Don't know how to use #{scope_body.class} as a scope_body"
      end

      if options[:default] || self.default_sort_option.nil?
        self.default_sort_option = name.to_s
      end

      # Use merge, instead of #[]=, so we do the right thing if we're in
      # a subclass; we mustn't trample our parent's sort_scopes.
      self.sort_scopes = (sort_scopes || {}).merge(name.to_s => block)
    end

    def valid_sort_option?(name)
      sort_scopes && (name.nil? || sort_scopes.key?(name.to_s))
    end

    def in_order(name = nil)
      if sort_scopes.nil?
        klass = respond_to?(:model_name) ? model_name : self.name
        raise "No sort_option defined for #{klass}"
      end

      name = default_sort_option if name.blank?

      if s = sort_scopes[name.to_s]
        if result = instance_exec(&s)
          result.extend(RelationExt) unless RelationExt === result
          result.last_user_sort_key = name
          if result.respond_to?(:reverse_order_value)
            result.last_user_direction = result.reverse_order_value
          end
        end
        result
      else
        raise "Unknown sort_option: #{name.inspect}"
      end
    end
  end
end
