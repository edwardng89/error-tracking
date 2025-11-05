# Use this setup block to configure all options available in SimpleForm.
SimpleForm.setup do |config|
  config.wrappers :checkbox, tag: 'div', class: 'input', error_class: 'has-error' do |b|
    b.use :html5
    b.use :placeholder
    b.use :input, class: 'boolean optional css-checkbox'
    b.use :label, class: 'css-label'

    b.use :error, wrap_with: { tag: 'span', class: 'help-block' }
    b.use :hint,  wrap_with: { tag: 'p', class: 'check-box-hint' }
  end
end

##
# Override SimpleForm radio_buttons so we get attributes on the hidden input for use in conditional_input.js
# Note here I tried a few ways to override this e.g. class_eval, SimpleForm config wrappers but only this
# was successful
# Be careful with version updates as this may not work with newer versions of SimpleForm
Rails.application.config.to_prepare do
  module SimpleForm
    module Inputs
      class CollectionRadioButtonsInput < CollectionInput
        # Override SimpleForm's collection to localize boolean radio labels using custom I18n keys
        def collection
          if (klass = object&.class)&.respond_to?(:columns_hash) &&
             klass.columns_hash[attribute_name.to_s]&.type == :boolean

            model_name = klass.name&.underscore
            attr_name = attribute_name.to_s

            [
              [I18n.t("boolean.#{model_name}.#{attr_name}.true", default: I18n.t('boolean.true')), true],
              [I18n.t("boolean.#{model_name}.#{attr_name}.false", default: I18n.t('boolean.false')), false]
            ]
          else
            super
          end
        end

        def input(wrapper_options = nil)
          label_method, value_method = detect_collection_methods
          merged_input_options = merge_wrapper_options(input_html_options, wrapper_options)
          # Note here we are also getting id and class but can't foresee issues with that
          opts = input_options.merge(include_hidden: false) # disable default hidden
          hidden_field = @builder.hidden_field(attribute_name, merged_input_options)
          radios = @builder.send(
            :"collection_#{input_type}", attribute_name, collection,
            value_method, label_method, opts, merged_input_options,
            &collection_block_for_nested_boolean_style
          )
          hidden_field + radios
        end
      end
    end
  end
end
