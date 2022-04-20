//= require gnmenu

function menuCode() {
  if (document.getElementById('gn-menu') === null)
    return;

  new gnMenu( document.getElementById( 'gn-menu' ) );

  $('.options-nav li').hover(function () {
    $(this).children("ul").stop().delay(200).animate({height: "toggle", opacity: "toggle"}, 100);
  });

  $('input[type=checkbox]').each(function () {
    if (this.checked) {
      $(this).closest('.checkbox').find('span').addClass('mvi-active-checkbox');
    }
  });

  $("input[type='checkbox']").on("click", function () {
    $(this).closest('.checkbox').find('span').toggleClass('mvi-active-checkbox');
  });

  $('.btn').click(function() {
    let selectedButton = $(this);
    selectedButton.toggleClass('button--loading');

    //Fallback in case logic button doesn't clear the spinner
    setTimeout( function(){
      selectedButton.removeClass('button--loading');
    }, 60000);
  });
}

$(function(){
  let flag = 0;

  $('.share').on('click',function(){
    if(flag === 0)
    {
      $(this).siblings('.one').animate({
        top:'160px',
        left:'50%',
      },200);

      $(this).siblings('.two').delay(200).animate({
        top:'260px',
        left:'40%'
      },200);

      $(this).siblings('.three').delay(300).animate({
        top:'260px',
        left:'60%'
      },200);

      $('.one i, .two i, .three i').delay(500).fadeIn(200);
      flag = 1;
    }


    else{
      $('.one, .two, .three').animate({
        top:'300px',
        left:'50%'
      },200);

      $('.one i, .two i, .three i').delay(500).fadeOut(200);
      flag = 0;
    }
  });
});

function subMenuCode() {
  $('.submenu-header').click(function() {
    $(this).toggleClass('active-submenu');

    $(this).find('li').delay(50).each(function(i) {
      $(this).delay(25 * i).queue(function() {
        $(this).toggleClass('active-submenu-li');
      })
    })
  });
}

$(document).ready(function () {
  menuCode();
  subMenuCode();
});

$(document).ajaxComplete(function () {
  menuCode();
});
