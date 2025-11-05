// This file provides the ability to define conditional rules on inputs to allow them to impact others
// e.g. if an option is selected in one field it then shows/hides other related fields, or if the
// selection of one field impacts the choices shown in another field
// Examples:
// Show OtherField when either of 2 values (if not hide)
// data: { dynamic_rules: {
//   target: '#training_override_name', action: 'show',
//   conditions: { type: 'exact_in', values: %w[2200936 1754749] }
// }}
// OR
// data: { dynamic_rules: {
//   target: '#training_override_name', action: 'show',
//   conditions: [
//     { type: 'exact', value: '2200936' },
//     { type: 'exact', value: '1754749' }
//   ],
//   combine: 'or'
// }}
// If using an AJAX response to make adjustments return a set of actions in JSON like
// actions: [
//   { target: '#select2Field', action: 'select2-update', new_choices: [], new_selection_length: 0,
// new_url: '/new/choices' },
//   { target: '#otherField', action: 'show' },
//   { target: '#anotherField', action: 'hide' }
// ]

(function($) {

  // Evaluates a single condition against a field value.
  // Can easily extend with different types to evaluate
  // @param condition(Object) {type:, value:, pattern:}
  // @param fieldValue(String)
  function evaluateCondition(condition, fieldValue) {
    switch(condition.type) {
      case 'exact':
        return fieldValue === condition.value;
      case 'no_match':
        return fieldValue !== condition.value;
      case 'exact_in':
        // Ensure that condition.values is an array.
        if (Array.isArray(condition.values)) {
          return condition.values.indexOf(fieldValue) !== -1;
        } else {
          console.error("For 'exact_in' condition, expected an array in condition.values");
          return false;
        }
      case 'contains':
        return fieldValue.indexOf(condition.value) !== -1;
      case 'regex':
        try {
          let regex = new RegExp(condition.pattern);
          return regex.test(fieldValue);
        } catch(e) {
          console.error("Invalid regex pattern: " + condition.pattern);
          return false;
        }
      default:
        return false;
    }
  }

  // Helper: toggles the visibility of an element's container based on the closest .form-group.
  // @param $el(Element) {type:, value:, pattern:}
  // @param shouldShow(Boolean)
  function toggleTarget($el, shouldShow) {
    let $container = $el.closest('.form-group').parent('div');
    if ($container.length)
      shouldShow ? $container.show() : $container.hide();
    else
      shouldShow ? $el.show() : $el.hide();
  }

  // Process a single action from an AJAX response
  // @param act(Object) Object that defines the rule to run e.g. { target: '#myID', action: 'show' }
  function processAjaxAction(act) {
    var $targets = $(act.target);
    switch (act.action) {
      case 'show':
        $targets.each(function() {
          toggleTarget($(this), true);
        });
        break;
      case 'hide':
        $targets.each(function() {
          toggleTarget($(this), false);
        });
        break;
      case 'select2-update':
        // If we have new choices load those into options (should only be if we have few)
        if (act.new_choices && Array.isArray(act.new_choices)) {
          $targets.each(function () {
            let $select = $(this);

            // Get currently selected value
            let currentValue = getValue($select);

            // If that came back null, look for an <option> that is both selected and disabled:
            // (This works even if .val() doesn't pick up a disabled <option>.)
            let $selOpt = $select.find('option:selected');
            let selectedValues = $selOpt.map(function () {
              return getValue($(this));
            }).get();

            if (currentValue === undefined || currentValue === null || currentValue === '') {
              currentValue = selectedValues ?? act.selected_choice;
            }

            // Clear existing options.
            $select.empty();

            // Append each new choice as an option.
            act.new_choices.forEach(function (choice) {
              $select.append($('<option>', {
                value: choice[1],
                text: choice[0],
                // Mark as selected if it matches
                // handle multi select with choices separated by comma
                selected: currentValue.includes(String(choice[1]))
              }));
            });

            // Remove Initialized to trigger DynamicRules after be updated
            $select.data('dynamicRulesInitialized', false);

          });
        }
        if (act.new_selection_length || act.new_selection_length === 0)
          $targets.attr('data-selection-length', act.new_selection_length).data('selection-length',
            act.new_selection_length);
        if (act.new_url)
          $targets.attr('data-autocomplete-url', act.new_url).data('autocomplete-url', act.new_url);
        if ($targets.hasClass('select2-hidden-accessible')) {
          $targets.select2('destroy');
          selectHandling($targets); // Re-initialise with the updated data
        }
        break;
      case 'radio-options-update':
        if (act.new_choices && Array.isArray(act.new_choices)) {
          $targets.each(function () {
            let $input = $(this);
            let $container = $input.closest('.control-wrapper.radio_buttons');
            let $radioWrapper = $container.find('.radio_buttons.input');

            if ($radioWrapper.length > 0) {
              // Pull details from the hidden input
              let hidden_input = $radioWrapper.find('input[type="hidden"]').first();
              let name = hidden_input.attr('name');
              let classes = hidden_input.attr('class');
              // Compile a string of data attributes to add to the new choice
              let data_attr = Object.entries(hidden_input.data()).map(function([key, val]) {
                // Convert from camelCase to kebab-case
                let attr_name = key.replace(/([A-Z])/g, '-$1').toLowerCase();
                // Ignore dynamic rules initialized attribute
                if (attr_name === 'dynamic-rules-initialized')
                  return '';

                // If an object/array, JSON‑stringify it; otherwise just String() it
                let valStr;
                if (val !== null && typeof val === 'object')
                  valStr = JSON.stringify(val).replace(/"/g, '&quot;');
                else
                  valStr = String(val).replace(/"/g, '&quot;');

                return ` data-${attr_name}="${valStr}"`;
              }).join('');
              // Get currently selected value
              let currentValue = act.selected_choice;

              $radioWrapper.find('span.radio').remove();

              act.new_choices.forEach(function (choice, index) {
                let value = choice[1];

                let selected = String(value) === String(currentValue)
                let labelText = choice[0];
                let id = `${name.replace(/[\[\]]+/g, '_')}${value}`;

                let $radio = $(`<span class="radio">
                    <label for="${id}">
                      <input class="${classes}" type="radio" value="${value}" name="${name}" id="${id}" ${data_attr}
                             ${selected ? 'checked' : ''}>
                      ${labelText}
                    </label>
                  </span>`);

                let $hint = $radioWrapper.find('.hint').first();
                // If a hint exists insert before it otherwise append
                if ($hint.length) {
                  $radio.insertBefore($hint);
                } else {
                  $radioWrapper.append($radio);
                }
                // Remove Initialized to trigger DynamicRules after be updated
                if (selected)
                  $input.data('dynamicRulesInitialized', false);
              });
            }
          });
        }
        break;
      case 'require':
        $targets.prop('required', true);
        if ($targets.siblings('label').find('abbr').length === 0)
          $targets.siblings('label').prepend('<abbr title="required">*</abbr>');
        break;
      case 'optional':
        $targets.prop('required', false);
        $targets.siblings('label').find('abbr').remove();
        break;
      case 'disable':
        $targets.prop('disabled', true);
        break;
      case 'enable':
        $targets.prop('disabled', false);
        break;
      case 'set-value':
        $targets.val(act.value);
        // Convert to string so we can cover 'true' (or anything else) vs 'false'
        let valueString = String(act.value).trim().toLowerCase();
        // Handle updating value on checkboxes which effects the checked property
        $targets.filter('[type="checkbox"]').each(function () {
          $(this).prop('checked', !(valueString === 'false' || !act.value));
        });
        break;
      case 'call-function':
        if (typeof window[act.function] === 'function') {
          let args = Array.isArray(act.args) ? act.args : [];
          window[act.function](...args);
        } else {
          console.warn(`Function ${act.function} is not defined`);
        }
        break;

      default:
        console.warn('Unknown ajax action:', act.action);
    }
  }

  // Process multiple AJAX actions
  // @param actions(Object[]) A collection of action objects
  function processAjaxActions(actions) {
    actions.forEach(function(act) {
      processAjaxAction(act);
    });
  }

  // Applies or reverses the action on the target based on overallMatch.
  // @param rule(Object) {target:, action:, url:}
  // @param overallMatch(Boolean)
  function applyOrReverseAction(rule, overallMatch) {
    let $targets = $(rule.target);

    switch (rule.action) {
      case 'show':
      case 'hide': {
        // For "show", we want to show when overallMatch is true.
        // For "hide", we want to show (i.e. reverse) when overallMatch is false.
        var shouldShow = (rule.action === 'show') ? overallMatch : !overallMatch;
        $targets.each(function() {
          toggleTarget($(this), shouldShow);
        });
        break;
      }
      case 'require':
        // When overallMatch is true, require; otherwise, not required.
        $targets.prop('required', overallMatch);
        break;
      case 'optional':
        // When overallMatch is true, remove required; otherwise, set required.
        $targets.prop('required', !overallMatch);
        break;
      case 'select2-update':
        if (overallMatch && rule.url)
          $targets.each(function() {
            // Update URL and re-init select2 if setup
            $(this).attr('data-autocomplete-url', rule.url);
            if ($(this).hasClass('select2-hidden-accessible'))
              $(this).select2('destroy').select2();
          });
        break;
      case 'set-value':
        var value = overallMatch ? rule.newValue : rule.oldValue
        $targets.val(value);
        break;
      case 'disable':
        $targets.prop('disabled', overallMatch);
        break;
      default:
        console.warn('Unknown action:', rule.action);
    }
  }

  // Get the value from an input, extra handling for case when a select and the selected option is disabled
  // @param $field(JQuery Element)
  function getValue($field) {
    let value = $field.val();
    if ($field.is(':checkbox')) {
      return $field.prop('checked') ? '1' : '0';
    }
    // If we've ended up with Null check if it's a Select which may have selected disabled option
    if (value === null) {
      let selectedIndex = $field.prop('selectedIndex');
      // Get the value from the option at the selected index.
      if (selectedIndex >= 0)
        value = $field.find('option').eq(selectedIndex).attr('value');
    }
    return value;
  }

  // Processes one rule. If rule.ajaxUrl is provided, an AJAX request is made
  // with the current field values and the server response is used to decide.
  // @param rule(Object) {fields:, trigger:, ajaxUrl:, ajaxMethod:, conditions:, combine:}
  function processRule(rule) {
    // Determine the fields to check.
    let fieldSelectors = [];
    if (rule.fields) {
      if (typeof rule.fields === 'string')
        fieldSelectors = rule.fields.split(',').map(function(s) { return s.trim(); });
      else if (Array.isArray(rule.fields))
        fieldSelectors = rule.fields;
    }
    // If no fields are defined, default to the trigger field.
    if (!fieldSelectors.length && rule.trigger)
      fieldSelectors = [rule.trigger];

    // Check for radio buttons and exit if none is checked
    if (fieldSelectors.length && $(fieldSelectors.join(',')).is('[type=radio]')) {
      let anyChecked = $(fieldSelectors.join(',')).filter(':checked').length > 0;
      if (!anyChecked) return;
    }

    // If ajaxUrl is defined, perform an AJAX request to determine the outcome.
    if (rule.ajaxUrl) {
      let requestData = {};
      // Gather values from all fields referenced by this rule.
      fieldSelectors.forEach(function(selector) {
        let $field = $(selector);
        let key = $field.attr('name') || $field.attr('id');
        if (key) {
          let object_prefix = key.match(/\[([^\]]+)\]$/);
          if (object_prefix && object_prefix[1])
            key = object_prefix[1];
          requestData[key] = getValue($field);
        }
      });
      $.ajax({
        url: rule.ajaxUrl,
        method: rule.ajaxMethod || 'GET',
        data: requestData,
        dataType: 'json'
      }).done(function(response) {
        // If the response includes an actions array, process each action.
        if (response.actions && Array.isArray(response.actions)) {
          processAjaxActions(response.actions);
        } else {
          // Fallback: use the "match" property to determine a single outcome.
          let overallMatch = !!response.match;
          if (overallMatch && response.newUrl)
            rule.url = response.newUrl;
          applyOrReverseAction(rule, overallMatch);
        }
      }).fail(function() {
        console.error('Ajax request failed for rule', rule);
      });
      return; // Exit after starting the AJAX call.
    }
    // Otherwise, evaluate local conditions.
    let conditions = Array.isArray(rule.conditions) ? rule.conditions : [rule.conditions];
    let combineWithOr = (rule.combine && rule.combine.toLowerCase() === 'or');
    let overallMatch = !combineWithOr;
    fieldSelectors.forEach(function(selector) {
      let $field = $(selector);
      let value = getValue($field);

      // All or some (if OR) conditions must be met for this field
      let fieldMatch = combineWithOr ?
          conditions.some(function(cond) { return evaluateCondition(cond, value); }) :
          conditions.every(function(cond) { return evaluateCondition(cond, value); });

      // Now combine across fields.
      overallMatch = combineWithOr ? overallMatch || fieldMatch : overallMatch && fieldMatch;
    });
    applyOrReverseAction(rule, overallMatch);
  }

  // Main plugin: process dynamic rules defined on an input via a data attribute.
  // The attribute data-dynamic-rules should contain a JSON object or array.
  $.fn.dynamicInputRules = function() {
    return this.each(function() {
      let $trigger = $(this);
      // Skip already-initialized elements.
      if ($trigger.data('dynamicRulesInitialized'))
        return;
      $trigger.data('dynamicRulesInitialized', true);

      let rawRules = $trigger.data('dynamic-rules'); // data-dynamic-rules
      let rules;
      try {
        rules = (typeof rawRules === 'string') ? JSON.parse(rawRules) : rawRules;
      } catch(e) {
        console.error('Invalid JSON in data-dynamic-rules for', $trigger);
        return;
      }
      // Ensure rules is an array.
      if (!Array.isArray(rules))
        rules = [rules];

      // Attach the trigger's selector (assumed to be an ID) to each rule.
      rules.forEach(function(rule) {
        rule.trigger = '#' + $trigger.attr('id');
      });

      // Gather all unique field selectors from the rules.
      let allSelectors = [];
      rules.forEach(function(rule) {
        let selectors = [];
        if (rule.fields) {
          if (typeof rule.fields === 'string')
            selectors = rule.fields.split(',').map(function(s) { return s.trim(); });
          else if (Array.isArray(rule.fields))
            selectors = rule.fields;
        } else {
          selectors = [rule.trigger];
        }
        selectors.forEach(function(sel) {
          if (sel && allSelectors.indexOf(sel) === -1)
            allSelectors.push(sel);
        });
      });

      // Bind change events to all the referenced fields so that the rule is re-evaluated.
      allSelectors.forEach(function(selector) {
        $(document).on('change.dynamicInputRules', selector, function() {
          rules.forEach(processRule);
        });
      });

      // Process the rules once on initialization.
      rules.forEach(processRule);
    });
  };

  // Auto-initialize: find all elements with data-dynamic-rules.
  $(document).ready(function(){
    $('[data-dynamic-rules]:not([data-dynamic-rules-initialized])').dynamicInputRules();
  });
  $(document).ajaxComplete(function () {
    $('[data-dynamic-rules]:not([data-dynamic-rules-initialized])').dynamicInputRules();
  });

})(jQuery);
