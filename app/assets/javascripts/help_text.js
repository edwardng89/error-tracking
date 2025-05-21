var HelpText = {
  ModalContent: {
    Container: null,
    Body: null,
    LoadingIndicator: null,
  },
  Link: {
    Init: null,
    Index: null,
    NewTab: null,
    New: null,
    NewGeneral: null,
  },
  Source: {
    Index: null,
    Show: null,
    New: null,
    NewGeneral: null,
  },

  //
  // Sets up listeners.
  init: function() {
    HelpText.ModalContent.Container = $('#help-text-modal');
    HelpText.ModalContent.Body = $('.help-text--modal--body--content');
    HelpText.ModalContent.LoadingIndicator = $('.help-text--modal--body--loading-indicator');
    HelpText.Link.Init = $('#help-text-link');
    HelpText.Link.Index = $('.help-text--modal--link-index');
    HelpText.Link.New = $('.help-text--modal--link-new');
    HelpText.Link.NewGeneral = $('.help-text--modal--link-new-general');
    HelpText.Source.Index = HelpText.Link.Init.data('help-index-url');
    HelpText.Source.Show = HelpText.Link.Init.data('help-url');
    HelpText.Source.New = HelpText.Link.Init.data('help-new-url');
    HelpText.Source.NewGeneral = HelpText.Link.Init.data('help-new-general-url');

    HelpText.Link.Init.click(HelpText.openHelp);
    HelpText.Link.Index.click(HelpText.loadIndex);
    HelpText.Link.New.click(HelpText.loadNew);
    HelpText.Link.NewGeneral.click(HelpText.loadNewGeneral);

    HelpText.ModalContent.Container.on('click', '.js-help-text-nav-link', HelpText.linkClicked);
    HelpText.ModalContent.Container.on('click', '.help-text--show-form--links a',
      HelpText.showFormNavClicked);
    HelpText.ModalContent.Container.on('submit', 'form', HelpText.submitForm);
  },

  //
  // Call the loadContent function with the URL set to the help source.
  openHelp: function(e) {
    e.preventDefault();
    HelpText.loadContent(HelpText.Source.Show);
  },

  //
  // Called when the user clicks a link with a class of '.js-help-text-nav-link'.
  // Calls the loadContent function with the link's location.
  linkClicked: function(e) {
    e.preventDefault();
    var linkSource = $(this).attr('href');
    HelpText.loadContent(linkSource);
  },

  //
  // Called when the user clicks on an 'Edit' or 'Show' button within the show form.
  // Toggles all content with '.js-show' and '.js-edit' classes.
  showFormNavClicked: function(e) {
    e.preventDefault();
    var link = $(this);
    if (link.hasClass('js-edit-link')) {
      HelpText.ModalContent.Body.find('.js-show').hide();
      HelpText.ModalContent.Body.find('.js-edit').show();
    } else if (link.hasClass('js-show-link')) {
      HelpText.ModalContent.Body.find('.js-show').show();
      HelpText.ModalContent.Body.find('.js-edit').hide();
    }
  },

  //
  // Calls the loadContent function with the help index URL.
  loadIndex: function(e) {
    e.preventDefault();
    HelpText.loadContent(HelpText.Source.Index);

    setTimeout( function(){
      $('.button--loading').removeClass('button--loading');
    }, 100);
  },

  loadNew: function(e) {
    e.preventDefault();
    HelpText.loadContent(HelpText.Source.New);

    setTimeout( function(){
      $('.button--loading').removeClass('button--loading');
    }, 100);
  },

  loadNewGeneral: function(e) {
    e.preventDefault();
    HelpText.loadContent(HelpText.Source.NewGeneral);

    setTimeout( function(){
      $('.button--loading').removeClass('button--loading');
    }, 100);
  },
  //
  // Takes in a URL and loads the content inside the modal.
  // Also shows the modal if not already shown.
  loadContent: function(contentSource) {
    HelpText.ModalContent.Container.data('current-url', contentSource);
    HelpText.ModalContent.LoadingIndicator.show();
    $.get(contentSource, {context: 'modal'}, function(content) {
      HelpText.ModalContent.Body.html(content);
      HelpText.hideEditElements();
      HelpText.ModalContent.Container.modal('show');
      HelpText.ModalContent.LoadingIndicator.fadeOut();
    });
  },

  //
  // Called after the content is loaded into the modal via loadContent.
  // If the content is a show-form, this function hides all elements with a class of '.js-edit'.
  hideEditElements: function() {
    var showForm = HelpText.ModalContent.Body.find('.help-text--show-form');
    if (showForm.length) {
      showForm.find('.js-edit').hide();
    }
  },

  //
  // When the user clicks the 'Save' button on a show-form, this function is called.
  // It handles POSTing the form to the server and loads the newly-updated content if successful,
  // and shows an error if not.
  submitForm: function(e) {
    e.preventDefault();
    var form = $(this);

    var submitButton = form.find('.help-text--show-form--submit');
    var errorMessage = form.find('.form-error');
    errorMessage.html('');
    submitButton.attr('disabled', true);
    $.ajax({
      type: "POST",
      url: form.attr('action'),
      data: form.serialize(),

      statusCode: {
        200: function(data, textStatus, xhr) {
          HelpText.loadContent(HelpText.ModalContent.Container.data('current-url'));
        }
      },

      success: function(xhr) {
        HelpText.loadContent(HelpText.ModalContent.Container.data('current-url'));
      },

      // catch any other errors
      error: function(xhr) {
        submitButton.attr('disabled', false);
        errorMessage.html('An error occurred while saving. Please try again.');
      }
    });
  },
};

$(document).ready(function() {
  HelpText.init();

  if ($('#help-text-modal').hasClass('pinned')){
    $('#help-text-link').click();
  }

  $('.help-menu-link').on('click',function(e){
    $('#help-text-link').click();
  });

  $('.direct-help-text-link').on('click',function(e){
    HelpText.Source.Show = $(this).data('help-url');
    $('#help-text-link').click();
  });

  $('.minimize-help').on('click',function(e){
    e.preventDefault();
    $('.help-modal').css('position', 'fixed');
    $('.help-modal').css('bottom', '0');
    $('.help-modal').css('right', '0');
    $('.help-modal').css('left', 'unset');
    $('.help-modal').css('top', 'unset');

    $('.help-modal-content').css('width', 343);
    $('.help-modal-content').css('height', 400);
  });

  $(".help-modal").draggable({
    handle: ".modal-header",
    containment: '#wrapper'
  });
  var dragTimer;
  $('.help-modal').on('drag', function(e) {

    if ($('.help-modal').css('position') != 'absolute') {

      clearTimeout(dragTimer);
      dragTimer = setTimeout(function() {
        var left = $('.help-modal').css('left');
        var top = $('.help-modal').css('top');
        url = '/help_texts/save_help_modal_attributes'
        $.ajax({
          url: url,
          data: {left: left, top: top},
          type: 'POST',
          success: function() {
          }
        });
      }, 500);

    }
  });

  var resizeTimer;
  $('.help-modal-content').on('resize', function(e) {
    clearTimeout(resizeTimer);
    resizeTimer = setTimeout(function() {

      var width = $('.help-modal-content').css('width');
      var height = $('.help-modal-content').css('height');
      url = '/help_texts/save_help_modal_attributes'
      $.ajax({
        url: url,
        data: {width: width, height: height},
        type: 'POST',
        success: function() {
        }
      });
    }, 500);
  });

  // $('.help-modal-content').resizable({
  //   minHeight: 100,
  //   minWidth: 100,
  // });

  $('.help-modal-content').resizable({
    minWidth: 10,
    minHeight: 10,
    handles: 'se',
  })

  var launch = function () {
    $modal.modal();
  }


  $('.pin-help').on('click', function(e) {

    var object = $(this);
    var pinned = false;

    if (object.hasClass('pinned')){
      object.removeClass('pinned');
      pinned = false;
    } else {
      object.addClass('pinned');
      pinned = true;
    }
    url = '/help_texts/save_help_modal_attributes'
    $.ajax({
      url: url,
      data: { pinned: pinned },
      type: 'POST',
    });

    setTimeout( function(){
      $('.button--loading').removeClass('button--loading');
    }, 100);
  });
});

$(document).ajaxComplete(function() {

  $('.help-text--modal--link-new').on('click', function (e) {
    e.preventDefault();
    HelpText.loadContent(HelpText.Source.New);
  });

  $('.help-text--modal--link-new-general').on('click', function (e) {
    e.preventDefault();
    HelpText.loadContent(HelpText.Source.NewGeneral);
  });

  $(".submit-help-text-btn").on('click', function (e)  {

    e.preventDefault();

    var form = $("#help-text-create");
    var url = form.attr('action');

    $.ajax({
      type: "POST",
      url: url,
      data: form.serialize(),
      success: function(data)
      {
        e.preventDefault();
        HelpText.loadContent(HelpText.Source.Show);
      }
    });
  });

});
