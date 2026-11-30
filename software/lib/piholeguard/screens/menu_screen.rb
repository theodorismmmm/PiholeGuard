module PiHoleGuard
  module Screens
    module MenuScreen
      ROW = 13

      module_function

      def draw(c, menu, app)
        Header.draw(c, menu.title, app)
        menu.visible_items.each_with_index do |(item, index), row|
          y = 12 + row * ROW
          selected = index == menu.selected
          color = selected ? 0 : 1
          c.round_rect(0, y, 123, y + ROW - 1, fill: 1, radius: 3) if selected
          x = 3
          if menu.icons && (icon = Icons.for_menu(item.label))
            Icons.public_send(icon, c, 3, y, color: color)
            x = 19
          end
          c.text(x, y + 2, item.label, font: Font::MEDIUM, color: color)
          value = item.value ? item.value.call : (item.action ? ">" : "")
          value = ">" if menu.icons
          c.text_right(121, y + 2, value, font: Font::MEDIUM, color: color) unless value.empty?
        end
        scrollbar(c, menu) if menu.scrolls?
      end

      def scrollbar(c, menu)
        total = menu.items.size
        height = [6, 52 * Menu::VISIBLE / total].max
        y = 12 + (52 - height) * menu.top / [1, total - Menu::VISIBLE].max
        c.line(126, 12, 126, 63)
        c.fill_rect(125, y, 127, y + height)
      end
    end
  end
end
