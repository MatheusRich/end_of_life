module EndOfLife
  class Table
    TOP = ["┌", "┬", "┐"].freeze
    MIDDLE = ["├", "┼", "┤"].freeze
    BOTTOM = ["└", "┴", "┘"].freeze
    HORIZONTAL = "─"
    VERTICAL = "│"
    PADDING = 1

    def initialize(headers, rows)
      @headers = headers.map { |header| header.to_s }
      @rows = rows.map { |row| row.map { |cell| cell.to_s } }
    end

    def render
      lines = [border(TOP), row_line(headers), border(MIDDLE)]
      rows.each { |row| lines << row_line(row) }
      lines << border(BOTTOM)

      lines.join("\n")
    end

    private

    attr_reader :headers, :rows

    def widths
      @widths ||= headers.each_with_index.map do |header, index|
        cells = rows.map { |row| width_of(row[index].to_s) }

        cells.push(width_of(header)).max
      end
    end

    def border(parts)
      left, joint, right = parts
      segments = widths.map { |width| HORIZONTAL * (width + PADDING * 2) }

      "#{left}#{segments.join(joint)}#{right}"
    end

    def row_line(row)
      cells = widths.each_with_index.map do |width, index|
        cell = row[index].to_s
        pad = " " * PADDING

        "#{pad}#{cell}#{" " * (width - width_of(cell))}#{pad}"
      end

      "#{VERTICAL}#{cells.join(VERTICAL)}#{VERTICAL}"
    end

    # Every cell is a URL, a version or a date, so one character takes one
    # column. A wide character would need a width table.
    def width_of(text) = text.length
  end
end
