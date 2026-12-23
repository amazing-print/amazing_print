# frozen_string_literal: true

# Copyright (c) 2010-2016 Michael Dvorkin and contributors
#
# AmazingPrint is freely distributable under the terms of MIT license.
# See LICENSE file or http://www.opensource.org/licenses/mit-license.php
#------------------------------------------------------------------------------
#
# The following makes it possible to invoke amazing_print while performing
# operations on method arrays, ex:
#
#   ap [].methods - Object.methods
#   ap ''.methods.grep(/!|\?/)
#
# If you could think of a better way please let me know :-)
#
module AwesomeMethodArray # :nodoc:
  def -(other)
    super.tap do |arr|
      arr.instance_variable_set(:@__awesome_methods__, instance_variable_get(:@__awesome_methods__))
    end
  end

  def &(other)
    super.tap do |arr|
      arr.instance_variable_set(:@__awesome_methods__, instance_variable_get(:@__awesome_methods__))
    end
  end

  #
  # Intercepting Array#grep needs a special treatment since grep accepts
  # an optional block.
  #
  def grep(pattern, &blk)
    #
    # $~ (and therefore $1 etc.) is local to the method that called us, so when
    # grep is called with a block, for example:
    #
    #    [].methods.grep(/(.+?)_by/) { $1.to_sym }
    #
    # ...then simply passing the block to super doesn't set $1 within it. To
    # work around that we assign $~ through the block's binding.
    #
    # Security: only ever eval a constant string here. Interpolating method
    # names or the pattern allows code injection (CVE-2026-67986).
    #
    arr = if blk
            set_last_match = last_match_setter(blk) if Regexp === pattern
            super do |match|
              set_last_match&.call(Regexp.last_match)
              yield match
            end
          else
            super
          end
    arr.instance_variable_set(:@__awesome_methods__, instance_variable_get(:@__awesome_methods__))
    arr.select! { |item| item.is_a?(Symbol) || item.is_a?(String) } # grep block might return crap.
    arr
  end

  private

  # Use -> because proc or lambda would be method calls on the block's self, which may override them.
  def last_match_setter(blk)
    blk.binding.eval('->(last_match) { $~ = last_match }', __FILE__, __LINE__)
  rescue StandardError
    # Procs like &:succ have no usable binding: ArgumentError on CRuby, NullPointerException on JRuby.
    nil
  end
end
