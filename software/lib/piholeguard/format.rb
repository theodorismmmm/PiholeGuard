module PiHoleGuard
  module Format
    module_function

    def human(number)
      return "--" if number.nil?

      n = number.to_f
      ["", "k", "M"].each do |unit|
        return (unit.empty? || n >= 100 ? n.round.to_s : format("%.1f", n)) + unit if n.abs < 1000

        n /= 1000
      end
      format("%.1fG", n)
    end

    def grouped(number)
      number.to_i.to_s.reverse.scan(/\d{1,3}/).join(",").reverse
    end

    def clock(seconds)
      seconds = seconds.to_i
      format("%d:%02d", seconds / 60, seconds % 60)
    end

    def duration(seconds)
      return "never" if seconds.zero?

      seconds < 60 ? "#{seconds}s" : "#{seconds / 60}m"
    end

    def fit(text, font, max_width)
      text = text.to_s
      return text if font.text_width(text) <= max_width

      text = text[0..-2] while font.text_width("#{text}..") > max_width && text.length > 1
      "#{text}.."
    end
  end
end
