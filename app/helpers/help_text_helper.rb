##
# Helper for {HelpText}
module HelpTextHelper
  def render_tree(help_texts)
    s = '<ul>'

    help_texts.each do |ht|
      s << '<li>'
      s <<
        link_to(polymorphic_path([ht]), class: 'js-help-text-nav-link') do
          ht.name
        end.html_safe
      s << '</li>'

      s << render_tree(ht.children) if ht.children.any?
    end

    s << '</ul>'
    s.html_safe
  end
end
