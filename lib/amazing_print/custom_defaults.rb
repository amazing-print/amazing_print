# frozen_string_literal: true

module AmazingPrint
  class << self
    attr_accessor :defaults, :force_colors

    # Class accessor to force colorized output (ex. forked subprocess where TERM
    # might be dumb).
    #---------------------------------------------------------------------------
    def force_colors!(colors: true)
      @force_colors = colors
    end

    def console?
      boolean(defined?(IRB) || defined?(Pry))
    end

    def rails_console?
      console? && boolean(defined?(Rails::Console) || ENV['RAILS_ENV'])
    end

    def diet_rb
      IRB.formatter = Class.new(IRB::Formatter) do
        def inspect_object(object)
          object.ai
        end
      end.new
    end

    # Registered as an IRB inspector, so IRB keeps its pager, return format,
    # truncation on assignment and `conf.inspect_mode` switching.
    def usual_rb
      IRB::Inspector.def_inspector(:ap) do |value, colorize: true|
        value.ai(colorize ? {} : { plain: true })
      rescue NoMethodError
        "(Object doesn't support #ai)"
      end
      IRB.conf[:INSPECT_MODE] = :ap
      # The session already exists when irb! is called at the prompt.
      IRB.conf[:MAIN_CONTEXT]&.inspect_mode = :ap
    end

    def irb!
      return unless defined?(IRB)

      IRB.version.include?('DietRB') ? diet_rb : usual_rb
    end

    def pry!
      return unless defined?(Pry)

      Pry.print = proc do |_output, value, pry_instance|
        pry_instance.pager.open do |pager|
          pager.print "#{value.ai}\n"
        end
      end
    end

    def rdbg!
      return unless defined?(::DEBUGGER__::SESSION)

      ::DEBUGGER__::SESSION.extend_feature(
        thread_client: Module.new do
          # rdbg calls this for both p and pp printing paths
          def color_pp(obj, width)
            opts = {
              multiline: true,
              index: false,
              indent: 2
            }

            opts[:colors] = :none if ::DEBUGGER__::CONFIG[:no_color]

            if obj.respond_to?(:ai)
              obj.ai(opts)
            else
              # Fallback if AP isn't mixed into the object for some reason
              super
            end
          rescue StandardError
            # Never break the debugger; fall back to rdbg default
            super
          end
        end
      )
    end

    ##
    # Reload the cached custom configurations.
    #
    def reload!
      AmazingPrint::Inspector.reload_dotfile
    end

    private

    # Takes a value and returns true unless it is false or nil
    # This is an alternative to the less readable !!(value)
    # https://github.com/bbatsov/ruby-style-guide#no-bang-bang
    def boolean(value) # rubocop:todo Naming/PredicateMethod
      value ? true : false
    end
  end
end
