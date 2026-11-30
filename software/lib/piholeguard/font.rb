module PiHoleGuard
  class Font
    attr_reader :width, :height, :scale

    def initialize(data, scale: 1, bold: false)
      @width = data[:width]
      @height = data[:height]
      @scale = scale
      @bold = bold
      @glyphs = data[:glyphs].transform_values { |hex| hex.scan(/../).map { |h| h.to_i(16) } }
    end

    def advance
      (@width + (@bold ? 1 : 0)) * @scale
    end

    def line_height
      @height * @scale
    end

    def text_width(text)
      text.to_s.length * advance
    end

    def each_pixel(char)
      rows = @glyphs[char] || @glyphs["?"]
      rows.each_with_index do |bits, y|
        @width.times do |x|
          next if bits[@width - 1 - x].zero?

          @scale.times do |sy|
            @scale.times do |sx|
              yield x * @scale + sx, y * @scale + sy
              yield x * @scale + sx + @scale, y * @scale + sy if @bold
            end
          end
        end
      end
    end

    SMALL = new(FontData::SMALL)
    MEDIUM = new(FontData::MEDIUM)
    BOLD = new(FontData::MEDIUM, bold: true)
    LARGE = new(FontData::MEDIUM, scale: 2)
  end
end
