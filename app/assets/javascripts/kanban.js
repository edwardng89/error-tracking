function updateKanban() {
  // Both .kanban_column and .kanban-entry-container included, couldn't get container to cover all td
  let kanban_column = '.kanban_column, .kanban-extra-items, .kanban-entry-container';
  let kanban_body = $('.kanban_body');
  $(kanban_column).sortable({
    connectWith: kanban_column,
    update: function (event, ui) {
      let new_value = ui.item.prev().parent().attr('id').toString(); // FIXME: Feels inaccurate
      let object_id = ui.item[0].id;
      let url = object_id.toString();
      let kanban_group = kanban_body.data('kanban_group');
      let model = kanban_body.data('model');
      let data = '{ "' + model + '":{ "' + kanban_group + '":"' + new_value + '"} }';
      $.ajax({
        type: 'PUT',
        beforeSend: function (xhr) {
          xhr.setRequestHeader('X-CSRF-Token',
              $('meta[name="csrf-token"]').attr('content'))
        },
        url: url,
        data: JSON.parse(data),
        error: function (hhr) {
          $('#myModal .modal-content').html(hhr.responseText);
          $('#myModal').modal('show');
        }
      });
    }
  });
};

$.fn.attachDragger = function () {
  var attachment = false, lastPosition, position, difference;
  $($(this).selector).on("mousedown mouseup mousemove", function (e) {

    var mouseClass = 0;
    if (e.type == "mousedown") {
      mouseClass = $(e.target).parent().attr('class') || 0;
    }

    if (!mouseClass) {
      if (e.type == "mousedown") attachment = true, lastPosition = [e.clientX, e.clientY];
      if (e.type == "mouseup") attachment = false;

      if (e.type == "mousemove" && attachment == true) {
        position = [e.clientX, e.clientY];
        difference = [(position[0] - lastPosition[0]), (position[1] - lastPosition[1])];
        $(this).scrollLeft($(this).scrollLeft() - difference[0]);
        $(this).scrollTop($(this).scrollTop() - difference[1]);
        lastPosition = [e.clientX, e.clientY];
      }
    }
  });

  $(window).on("mouseup", function () {
    attachment = false;
  });
};
