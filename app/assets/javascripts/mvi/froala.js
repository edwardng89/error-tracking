// Function to retrieve the nearest scrollable parent
// @param $element (Element)
function getScrollableParent($element) {
  return $element.parents().filter(function() {
    return ['auto', 'scroll'].includes($(this).css('overflow-y'));
  }).first();
}

// Function to turn a jquery element back into a string selector
// @param $element (Element)
function getElementSelector($element) {
  // If the element has an ID, use that
  if ($element.attr('id'))
    return `#${$element.attr('id')}`;

  // Get the tag name and convert to lowercase
  let selector = $element.prop('tagName').toLowerCase();

  // Append classes, if any
  if ($element.attr('class')) {
    selector += '.' + $element.attr('class').split(' ').join('.');
  }

  return selector;
}

// Hack to fix popup positioning in full edit page (not to be confused with Froala Fullscreen)
function popupPosShift() {
  // Modal is fine, in full edit it appears the popup position is off based on scrollable Element
  // but if we adjust scrollable Element our toolbar position becomes unstable
  if (!getElementSelector(this.$sc).includes('modal')) {
    let currentTop = $('.fr-popup.fr-active').css('top');
    const scrollTop = this.$sc.scrollTop();

    if (currentTop !== 'auto') {
      // Set the new top position (current position - scroll distance)
      currentTop = parseInt(currentTop, 10) - scrollTop;
      $('.fr-popup.fr-active').css('top', currentTop + 'px');
      // In the fullscreen mode can still end up off the bottom of the view, catch and fix here
      const elemBottom = $('.fr-popup.fr-active').offset().top + $('.fr-popup.fr-active').outerHeight();
      const viewportHeight = window.innerHeight;
      if (elemBottom > viewportHeight) {
        $('.fr-popup.fr-active').css('top', currentTop - (elemBottom - viewportHeight) + 'px');
      }
    }
  }
}

function froalaSetup() {
  const froala_elements = $('.froala');
  // Adjusts form for handling froala when froala element is on the page
  // Note this is used on each project because each project has Email Templates
  let field, object_id, scroll_elem, froala_z_index;
  if (froala_elements.length) {
    field = froala_elements[0].id;
    object_id = froala_elements.closest('form').attr('id').replace(/[^0-9]/g, '');

    // Below works great for sticky toolbar, however in a full edit page the popups appear lower than they
    // should where-as in modal it's fine, the code below might be useful going forward to find a solution
    // but I couldn't find an element that solved it for both
    // scroll_elem = froala_elements.closest('#myModal').length ? '#myModal' : '#page-wrapper';
    scroll_elem = getElementSelector(getScrollableParent(froala_elements.first()));

    // Grab the Modal index if it exists or default to 1055 to work with .site-footer
    // froala_z_index = 1060;
    // let modal_element = document.querySelector('.modal');
    // if (modal_element) {
    //   const bs_z = parseInt(getComputedStyle(modal_element).getPropertyValue('--bs-modal-zindex').trim());
    //   if (bs_z) {
    //     froala_z_index = 5 + bs_z;
    //   }
    // }
  }

  // FIXME: see below for explanation on Codox issue
  //const codox = new Codox();

  // Custom Buttons for Tables so can adjust inline style
  FroalaEditor.DefineIcon('adv_table', { NAME: 'cog', SVG_KEY: 'cogs' });
  FroalaEditor.RegisterCommand('adv_table', {
    title: 'Advanced Table options',
    type: 'dropdown',
    focus: false,
    undo: false,
    refreshAfterCallback: true,
    options: {
      'toggleBorder': 'Table Borders',
      'toggleCellPadding': 'Table Cell Padding',
      'width100%': 'Table 100%',
      'width640': 'Table 640px',
      'cellPadding': 'Cell Padding 0'
    },
    callback: function (cmd, val) {
      switch (val) {
        case 'toggleBorder': this.$el.find('.fr-selected-cell').closest('table').each(function () {
          $(this).attr('border', ($(this).attr('border') == '0') ? '' : '0');
          // $(this).css('border-width', (this.style.borderWidth == '0px') ? '' : '0');
        });
          break;
        case 'toggleCellPadding': this.$el.find('.fr-selected-cell').closest('table').each(function () {
          $(this).attr('cellpadding', ($(this).attr('cellpadding') == '8px') ? '' : '8px');
        });
          break;
        case 'width100%': this.$el.find('.fr-selected-cell').closest('table').each(function () {
          $(this).css('width', (this.style.width == '100%') ? '' : '100%');
        });
          break;
        case 'width640': this.$el.find('.fr-selected-cell').closest('table').each(function () {
          $(this).css('width', (this.style.width == '640px') ? '' : '640px');
        });
          break;
        case 'cellPadding': this.$el.find('.fr-selected-cell').each(function () {
          $(this).css('padding', (this.style.padding == '0px') ? '' : '0px');
        });
          break;
      }
    }
  });

  let froala_defaults = {
    // FIXME: dislike key being here, even ENV will be visible though so don't gain security
    key: 'GPD2tA17A1A1A3C2D1sGXh1WWTDSGXYOUKc1KINLe1OC1c1D-17D2E2F2A1E4G1C3B8C7E6==',
    // Image uploader & size handling
    imageUploadURL: '/froala_assets/upload_attachment.json',
    imageUploadMethod: 'POST',
    imageManagerLoadURL: '/froala_assets/attachment_gallery.json',
    imageManagerLoadMethod: 'GET',
    imageManagerDeleteURL: '/froala_assets/delete_attachment.json',
    imageManagerDeleteMethod: 'DELETE',
    filesManagerUploadURL: '/froala_assets/upload_attachment.json',
    fileUploadURL: '/froala_assets/upload_attachment.json',
    pastePlain: true,
    imageMaxSize: 1024 * 1024 * 20,
    imageUploadParams: {
      field: field,
      object_id: object_id
    },
    toolbarSticky: true, // toolbarStickyOffset: 60, // Didn't help, left gaps and moved initial content down
    // Note for this I needed it at one stage but not anymore, expect the scrollableContainer has solved
    // Modal appears to get zIndex of 1055 so we calculate that above
    // zIndex: froala_z_index,
    scrollableContainer: scroll_elem,
    // Toolbar definition
    toolbarButtons: {
      // Key represents the more button from the toolbar.
      moreText: {
        // List of buttons used in the group.
        buttons: ['bold', 'italic', 'underline', 'strikeThrough', 'subscript', 'superscript', 'fontFamily',
          'fontSize', 'textColor', 'backgroundColor', 'inlineClass', 'inlineStyle', 'clearFormatting'],

        // Alignment of the group in the toolbar.
        align: 'left',

        // By default, 3 buttons are shown in the main toolbar. The rest of them are available when using the more button.
        buttonsVisible: 3
      },

      moreParagraph: {
        buttons: ['alignLeft', 'alignCenter', 'formatOLSimple', 'alignRight', 'alignJustify', 'formatOL',
          'formatUL', 'paragraphFormat', 'paragraphStyle', 'lineHeight', 'outdent', 'indent', 'quote'],
        align: 'left',
        buttonsVisible: 3
      },

      moreRich: {
        buttons: ['insertLink', 'insertImage', 'insertVideo', 'insertTable', 'emoticons', 'fontAwesome',
          'specialCharacters', 'embedly', 'insertHR'],// , 'insertFiles' taken out due to click/drag issue
        align: 'left',
        buttonsVisible: 2
      },

      moreMisc: {
        buttons: ['undo', 'redo', 'fullscreen', 'html', 'print', 'getPDF', 'spellChecker', 'selectAll', 'help'],
        align: 'right',
        buttonsVisible: 4
      }
    },
    inlineStyles: {
      'Big Red': 'font-size: 125%; color: red;', // Example, will be added to the selected element e.g. p,span
    },
    // Note that these need to be replicated wherever content is displayed
    inlineClasses: {
      'fr_highlighted': 'Highlighted', // See froala.css for style definition to match
    },
    paragraphStyles: {
      fr_grey: 'Grey', // See froala.css for style definition to match
      fr_bordered: 'Bordered', // See froala.css for style definition to match
      fr_spaced: 'Spaced', // See froala.css for style definition to match
      fr_uppercase: 'Uppercase' // See froala.css for style definition to match
    },
    tableCellStyles: {
      fr_highlighted: 'Highlighted', // See froala.css for style definition to match
    },
    // Note that these need to be replicated wherever content is displayed
    tableStyles: {
      fr_dashed_borders: 'Dashed Borders', // See froala.css for style definition to match
      fr_alt_rows: 'Alternate rows',
    },
    tableEditButtons: ['tableHeader', 'tableRemove', 'tableRows', 'tableColumns', 'tableStyle', 'adv_table', '-',
      'tableCells', 'tableCellBackground', 'tableCellVerticalAlign', 'tableCellHorizontalAlign', 'tableCellStyle'],
    videoResponsive: true,
    fontFamily: {
      "'Open Sans',sans-serif": 'Open Sans', // Make sure Fonts are included in layout for admin and usage
      "'Raleway',sans-serif": 'Raleway'
    },
    fontFamilySelection: true,
    attribution: false, // Remove Powered By Froala
    events: {
      // This is terrible, have to reference each popup rather than a global event, likely more
      'popups.show.image.edit': popupPosShift,
      'popups.show.image.size': popupPosShift,
      'popups.show.image.insert': popupPosShift,
      'popups.show.image.alt': popupPosShift,
      'popups.show.link.insert': popupPosShift,
      'popups.show.table.edit': popupPosShift,
      'popups.show.table.colors': popupPosShift,
      // useful to find popup ids because Froala don't give access to that info
      // 'initialized': function () {
      //   this.popups.onShow = (popupId) => {
      //     console.log ('Popup shown: ', popupId);
      //     console.log(popupId);
      //   }
      // }
    },
    //linkAttributes: { target: '_blank' }, An attempt at defaulting links to open in new tab
    //imagePasteProcess: true Tried this for fixing pasting image from mail but didn't help
    //pluginsEnabled: [], Specifying only those we use didn't help with load or reduce size by enough and we
    // use most
    // Implementing Codox Live Editing
    // FIXME: there is an issue when using Codox with image upload (same in Froala's demo), images upload
    //  but then disappear, we suspect something to do with the way Codox is reloading the content
    // events: {
    //   //setting up on initialization event
    //   'initialized': function() {
    //     // Codox configuration
    //     let config = {
    //       'app'      : 'froala',
    //       'docId'    : appTitle + '-' + object_id,
    //       'username' : username,
    //       'editor'   : editor,
    //       'apiKey'   : '42b9235b-3cf0-43ab-9c3c-093f10581c0b', //replace this
    //     };
    //
    //     codox.init(config);
    //   }
    // }
  };

  // Note deliberately avoiding a deep merge with $.extend(true, so can overwrite defaults
  // To overwrite any of the above per project simply define let froala_app_options = { };
  let froala_options = typeof froala_app_options != "undefined" ? { ...froala_defaults, ...froala_app_options } : froala_defaults;
  // TODO: add data attribute handling to be able to adjust per instance
  const editor = new FroalaEditor('.froala', froala_options);

  const froala_inputs = froala_elements.closest('.input');

  // froala_inputs.resizable({
  //   containment: '.mvi-form-content',
  //   minWidth: 400
  // });
  //
  // froala_inputs.resize(function () {
  //   $(this).find('.fr-wrapper').css('height', parseInt($(this).css('height')) - 90);
  // });
}