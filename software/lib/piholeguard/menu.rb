module PiHoleGuard
  class Menu
    Item = Struct.new(:label, :action, :value)

    VISIBLE = 4

    attr_reader :title, :items, :icons
    attr_accessor :selected, :top

    def initialize(title, icons: false)
      @title = title
      @icons = icons
      @items = []
      @selected = 0
      @top = 0
      yield self if block_given?
    end

    def item(label, value = nil, &action)
      @items << Item.new(label, action, value)
    end

    def up
      @selected = (@selected - 1) % @items.size
    end

    def down
      @selected = (@selected + 1) % @items.size
    end

    def current
      @items[@selected]
    end

    def visible_items
      @top = @selected if @selected < @top
      @top = @selected - VISIBLE + 1 if @selected >= @top + VISIBLE
      @items[@top, VISIBLE].each_with_index.map { |item, i| [item, @top + i] }
    end

    def scrolls?
      @items.size > VISIBLE
    end
  end
end
