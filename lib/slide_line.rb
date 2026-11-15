require 'colorize'

# One line of a slide: text plus optional formats, e.g. "text#CODE" or "text#red.blink".
#
# Only the last '#' can introduce formats, and only when everything after it looks
# like a format list (names joined by '.'). Otherwise the '#' is plain content
# (e.g. "Hello # world"). A well-formed list that contains an unknown name
# raises UnknownFormat so typos are not silently ignored or sent to String.
class SlideLine
  class UnknownFormat < StandardError; end

  CONTROLS = %w[CODE NOTES URL SNAPSHOT PNG].freeze
  STYLES = (String.color_methods + String.modes).map(&:to_s).freeze
  FORMAT_LIST = /\A\w+(\.\w+)*\z/

  attr_reader :content, :controls, :styles

  def initialize(line)
    content, sep, suffix = line.rpartition('#')
    if sep.empty? || suffix !~ FORMAT_LIST
      content = line
      names = []
    else
      names = suffix.split('.')
      unknown = names - CONTROLS - STYLES
      raise UnknownFormat, "Unknown format #{unknown.join(', ')} in slide line: #{line.inspect}" unless unknown.empty?
    end
    @content = content
    @controls = names & CONTROLS
    @styles = names & STYLES
  end

  def control?(name)
    controls.include?(name.to_s)
  end

  # Apply the style formats (colors, bold, blink...) to text. Blink can be dropped (e.g. for recording).
  def style(text, blink: true)
    styles.reject { |s| !blink && s == 'blink' }.inject(text) { |res, s| res.public_send(s) }
  end
end
