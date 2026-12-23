# frozen_string_literal: true

# rubocop:disable Lint/ConstantDefinitionInBlock

require 'spec_helper'

RSpec.describe 'Single method' do
  after do
    Object.instance_eval { remove_const :Hello } if defined?(Hello)
  end

  it 'plain: should handle a method with no arguments' do
    method = ''.method(:upcase)
    expect(method.ai(colors: :none)).to eq('String#upcase(*arg1)')
  end

  it 'color: should handle a method with no arguments' do
    method = ''.method(:upcase)
    expect(method.ai).to eq("\e[1;33mString\e[0m#\e[0;35mupcase\e[0m\e[0;37m(*arg1)\e[0m")
  end

  it 'plain: should handle a method with one argument' do
    method = ''.method(:include?)
    expect(method.ai(colors: :none)).to eq('String#include?(arg1)')
  end

  it 'color: should handle a method with one argument' do
    method = ''.method(:include?)
    expect(method.ai).to eq("\e[1;33mString\e[0m#\e[0;35minclude?\e[0m\e[0;37m(arg1)\e[0m")
  end

  it 'plain: should handle a method with one required keyword argument' do
    class A
      def one(foo:); end
    end
    method = A.new.method(:one)
    expect(method.ai(colors: :none)).to eq('A#one(foo:)')
  end

  it 'color: should handle a method with one required keyword argument' do
    class A
      def one(foo:); end
    end
    method = A.new.method(:one)
    expect(method.ai).to eq("\e[1;33mA\e[0m#\e[0;35mone\e[0m\e[0;37m(foo:)\e[0m")
  end

  it 'plain: should handle a method with one required and one optional keyword arguments' do
    class A
      def one(foo:, bar: 'baz'); end
    end
    method = A.new.method(:one)
    expect(method.ai(colors: :none)).to eq('A#one(foo:, *bar:)')
  end

  it 'color: should handle a method with one required and one optional keyword arguments' do
    class A
      def one(foo:, bar: 'baz'); end
    end
    method = A.new.method(:one)
    expect(method.ai).to eq("\e[1;33mA\e[0m#\e[0;35mone\e[0m\e[0;37m(foo:, *bar:)\e[0m")
  end

  it 'plain: should handle a method with two arguments' do
    class A
      def two(foo, bar); end
    end
    method = A.new.method(:two)
    expect(method.ai(colors: :none)).to eq('A#two(foo, bar)')
  end

  it 'color: should handle a method with two arguments' do
    class A
      def two(foo, bar); end
    end
    method = A.new.method(:two)
    expect(method.ai).to eq("\e[1;33mA\e[0m#\e[0;35mtwo\e[0m\e[0;37m(foo, bar)\e[0m")
  end

  it 'plain: should handle a method with multiple arguments' do
    method = ''.method(:split)
    expect(method.ai(colors: :none)).to eq('String#split(*arg1)')
  end

  it 'color: should handle a method with multiple arguments' do
    method = ''.method(:split)
    expect(method.ai).to eq("\e[1;33mString\e[0m#\e[0;35msplit\e[0m\e[0;37m(*arg1)\e[0m")
  end

  it 'plain: should handle a method defined in mixin' do
    method = ''.method(:is_a?)
    expect(method.ai(colors: :none)).to eq('String (Kernel)#is_a?(arg1)')
  end

  it 'color: should handle a method defined in mixin' do
    method = ''.method(:is_a?)
    expect(method.ai).to eq("\e[1;33mString (Kernel)\e[0m#\e[0;35mis_a?\e[0m\e[0;37m(arg1)\e[0m")
  end

  it 'plain: should handle an unbound method' do
    class Hello
      def world; end
    end
    method = Hello.instance_method(:world)
    expect(method.ai(colors: :none)).to eq('Hello (unbound)#world()')
  end

  it 'color: should handle an unbound method' do
    class Hello
      def world(a, b); end
    end
    method = Hello.instance_method(:world)
    expect(method.ai).to eq("\e[1;33mHello (unbound)\e[0m#\e[0;35mworld\e[0m\e[0;37m(a, b)\e[0m")
  end
end

RSpec.describe 'Object methods' do
  after do
    Object.instance_eval { remove_const :Hello } if defined?(Hello)
  end

  describe 'object.methods' do
    it 'index: should handle object.methods' do
      out = nil.methods.ai(colors: :none).split("\n").grep(/is_a\?/).first
      expect(out).to match(/^\s+\[\s*\d+\]\s+is_a\?\(arg1\)\s+NilClass \(Kernel\)$/)
    end

    it 'no index: should handle object.methods' do
      out = nil.methods.ai(colors: :none, index: false).split("\n").grep(/is_a\?/).first
      expect(out).to match(/^\s+is_a\?\(arg1\)\s+NilClass \(Kernel\)$/)
    end
  end

  describe 'object.public_methods' do
    it 'index: should handle object.public_methods' do
      out = nil.public_methods.ai(colors: :none).split("\n").grep(/is_a\?/).first
      expect(out).to match(/^\s+\[\s*\d+\]\s+is_a\?\(arg1\)\s+NilClass \(Kernel\)$/)
    end

    it 'no index: should handle object.public_methods' do
      out = nil.public_methods.ai(colors: :none, index: false).split("\n").grep(/is_a\?/).first
      expect(out).to match(/^\s+is_a\?\(arg1\)\s+NilClass \(Kernel\)$/)
    end
  end

  describe 'object.private_methods' do
    it 'index: should handle object.private_methods' do
      out = nil.private_methods.ai(colors: :none).split("\n").grep(/sleep/).first
      expect(out).to match(/^\s+\[\s*\d+\]\s+sleep\(\*arg1\)\s+NilClass \(Kernel\)$/)
    end

    it 'no index: should handle object.private_methods' do
      out = nil.private_methods.ai(colors: :none, index: false).split("\n").grep(/sleep/).first
      expect(out).to match(/^\s+sleep\(\*arg1\)\s+NilClass \(Kernel\)$/)
    end
  end

  describe 'object.protected_methods' do
    it 'index: should handle object.protected_methods' do
      class Hello
        protected

        def m1; end

        def m2; end
      end
      expect(Hello.new.protected_methods.ai(colors: :none)).to eq("[\n    [0] m1() Hello\n    [1] m2() Hello\n]")
    end

    it 'no index: should handle object.protected_methods' do
      class Hello
        protected

        def m3(a, b); end
      end
      expect(Hello.new.protected_methods.ai(colors: :none, index: false)).to eq("[\n     m3(a, b) Hello\n]")
    end
  end

  describe 'object.private_methods' do
    it 'index: should handle object.private_methods' do
      class Hello
        private

        def m1; end

        def m2; end
      end

      out = Hello.new.private_methods.ai(colors: :none).split("\n").grep(/m\d/)
      expect(out.first).to match(/^\s+\[\s*\d+\]\s+m1\(\)\s+Hello$/)
      expect(out.last).to  match(/^\s+\[\s*\d+\]\s+m2\(\)\s+Hello$/)
    end

    it 'no index: should handle object.private_methods' do
      class Hello
        private

        def m3(a, b); end
      end
      out = Hello.new.private_methods.ai(colors: :none).split("\n").grep(/m\d/)
      expect(out.first).to match(/^\s+\[\s*\d+\]\s+m3\(a, b\)\s+Hello$/)
    end
  end

  describe 'object.singleton_methods' do
    it 'index: should handle object.singleton_methods' do
      class Hello
        class << self
          def m1; end

          def m2; end
        end
      end
      out = Hello.singleton_methods.ai(colors: :none).split("\n").grep(/m\d/)
      expect(out.first).to match(/^\s+\[\s*\d+\]\s+m1\(\)\s+Hello$/)
      expect(out.last).to  match(/^\s+\[\s*\d+\]\s+m2\(\)\s+Hello$/)
    end

    it 'no index: should handle object.singleton_methods' do
      class Hello
        def self.m3(a, b); end
      end
      out = Hello.singleton_methods.ai(colors: :none, index: false).split("\n").grep(/m\d/)
      expect(out.first).to match(/^\s+m3\(a, b\)\s+Hello$/)
    end
  end
end

RSpec.describe 'Class methods' do
  after do
    Object.instance_eval { remove_const :Hello } if defined?(Hello)
  end

  describe 'class.instance_methods' do
    it 'index: should handle unbound class.instance_methods' do
      class Hello
        def m1; end

        def m2; end
      end
      out = Hello.instance_methods.ai(colors: :none).split("\n").grep(/m\d/)
      expect(out.first).to match(/^\s+\[\s*\d+\]\s+m1\(\)\s+Hello\s\(unbound\)$/)
      expect(out.last).to  match(/^\s+\[\s*\d+\]\s+m2\(\)\s+Hello\s\(unbound\)$/)
    end

    it 'no index: should handle unbound class.instance_methods' do
      class Hello
        def m3(a, b); end
      end
      out = Hello.instance_methods.ai(colors: :none, index: false).split("\n").grep(/m\d/)
      expect(out.first).to match(/^\s+m3\(a, b\)\s+Hello\s\(unbound\)$/)
    end
  end

  describe 'class.public_instance_methods' do
    it 'index: should handle class.public_instance_methods' do
      class Hello
        def m1; end

        def m2; end
      end
      out = Hello.public_instance_methods.ai(colors: :none).split("\n").grep(/m\d/)
      expect(out.first).to match(/^\s+\[\s*\d+\]\s+m1\(\)\s+Hello\s\(unbound\)$/)
      expect(out.last).to  match(/^\s+\[\s*\d+\]\s+m2\(\)\s+Hello\s\(unbound\)$/)
    end

    it 'no index: should handle class.public_instance_methods' do
      class Hello
        def m3(a, b); end
      end
      out = Hello.public_instance_methods.ai(colors: :none, index: false).split("\n").grep(/m\d/)
      expect(out.first).to match(/^\s+m3\(a, b\)\s+Hello\s\(unbound\)$/)
    end
  end

  describe 'class.protected_instance_methods' do
    it 'index: should handle class.protected_instance_methods' do
      class Hello
        protected

        def m1; end

        def m2; end
      end
      out = Hello.protected_instance_methods.ai(colors: :none).split("\n").grep(/m\d/)
      expect(out.first).to match(/^\s+\[\s*\d+\]\s+m1\(\)\s+Hello\s\(unbound\)$/)
      expect(out.last).to  match(/^\s+\[\s*\d+\]\s+m2\(\)\s+Hello\s\(unbound\)$/)
    end

    it 'no index: should handle class.protected_instance_methods' do
      class Hello
        protected

        def m3(a, b); end
      end
      out = Hello.protected_instance_methods.ai(colors: :none, index: false).split("\n").grep(/m\d/)
      expect(out.first).to match(/^\s+m3\(a, b\)\s+Hello\s\(unbound\)$/)
    end
  end

  describe 'class.private_instance_methods' do
    it 'index: should handle class.private_instance_methods' do
      class Hello
        private

        def m1; end

        def m2; end
      end
      out = Hello.private_instance_methods.ai(colors: :none).split("\n").grep(/m\d/)
      expect(out.first).to match(/^\s+\[\s*\d+\]\s+m1\(\)\s+Hello\s\(unbound\)$/)
      expect(out.last).to  match(/^\s+\[\s*\d+\]\s+m2\(\)\s+Hello\s\(unbound\)$/)
    end

    it 'no index: should handle class.private_instance_methods' do
      class Hello
        private

        def m3(a, b); end
      end
      out = Hello.private_instance_methods.ai(colors: :none, index: false).split("\n").grep(/m\d/)
      expect(out.first).to match(/^\s+m3\(a, b\)\s+Hello\s\(unbound\)$/)
    end
  end
end

RSpec.describe 'Ruby 1.9.2+ Method#parameters' do
  before do
    stub_dotfile!
  end

  after do
    Object.instance_eval { remove_const :Hello } if defined?(Hello)
  end

  it '()' do
    class Hello
      def m1; end
    end
    out = Hello.new.methods.ai(colors: :none).split("\n").grep(/m1/)
    expect(out.first).to match(/^\s+\[\s*\d+\]\s+m1\(\)\s+Hello$/)
  end

  it ':req' do
    class Hello
      def m1(a, b, c); end
    end
    out = Hello.new.methods.ai(colors: :none).split("\n").grep(/m1/)
    expect(out.first).to match(/^\s+\[\s*\d+\]\s+m1\(a, b, c\)\s+Hello$/)
  end

  it ':opt' do
    class Hello
      # m1(a, *b, *c)
      def m1(a, b = 1, c = 2); end
    end
    out = Hello.new.methods.ai(colors: :none).split("\n").grep(/m1/)
    expect(out.first).to match(/^\s+\[\s*\d+\]\s+m1\(a, \*b, \*c\)\s+Hello$/)
  end

  it ':rest' do
    class Hello
      # m1(*a)
      def m1(*a); end
    end
    out = Hello.new.methods.ai(colors: :none).split("\n").grep(/m1/)
    expect(out.first).to match(/^\s+\[\s*\d+\]\s+m1\(\*a\)\s+Hello$/)
  end

  it ':block' do
    class Hello
      # m1(a, *b, &blk)
      def m1(a, b = nil, &); end
    end
    out = Hello.new.methods.ai(colors: :none).split("\n").grep(/m1/)
    expect(out.first).to match(/^\s+\[\s*\d+\]\s+m1\(a, \*b, &&\)\s+Hello$/)
  end
end

RSpec.describe 'Methods arrays' do
  after do
    Object.instance_eval { remove_const :Hello } if defined?(Hello)
    Object.instance_eval { remove_const :World } if defined?(World)
  end

  it 'obj1.methods - obj2.methods should be awesome printed' do
    stub_dotfile!
    class Hello
      def self.m1; end
    end
    out = (Hello.methods - Class.methods).ai(colors: :none)
    expect(out).to eq("[\n    [0] m1() Hello\n]")
  end

  it 'obj1.methods & obj2.methods should be awesome printed' do
    stub_dotfile!
    class Hello
      def self.m1; end

      def self.m2; end
    end

    class World
      def self.m1; end
    end
    out = (Hello.methods & (World.methods - Class.methods)).ai(colors: :none)
    expect(out).to eq("[\n    [0] m1() Hello\n]")
  end

  it 'obj1.methods.grep(pattern) should be awesome printed' do
    stub_dotfile!
    class Hello
      def self.m1; end

      def self.m2; end

      def self.m3; end
    end
    out = Hello.methods.grep(/^m1$/).ai(colors: :none)
    expect(out).to eq("[\n    [0] m1() Hello\n]")
    out = Hello.methods.grep(/^m\d$/).ai(colors: :none)
    expect(out).to eq("[\n    [0] m1() Hello\n    [1] m2() Hello\n    [2] m3() Hello\n]")
  end

  it 'obj1.methods.grep(pattern, &block) should pass the matching string within the block' do
    class Hello
      def self.m_one; end

      def self.m_two; end
    end

    out = Hello.methods.sort.grep(/^m_(.+)$/) { Regexp.last_match(1).to_sym }
    expect(out).to eq(%i[one two])
  end

  it 'preserves grep captures when the block receiver defines proc' do
    receiver = Struct.new(:proc).new(:shadowed)
    out = receiver.instance_eval do
      methods.grep(/\A(to)_s\z/) { Regexp.last_match(1) }
    end

    expect(out).to eq(['to'])
  end

  it 'accepts grep patterns that implement === without is_a?' do
    pattern = BasicObject.new
    def pattern.===(name)
      name == :to_s
    end

    expect([].methods.grep(pattern, &:to_s)).to eq(['to_s'])
  end

  it 'obj1.methods.grep(pattern, &block) should be awesome printed' do
    stub_dotfile!
    class Hello
      def self.m0; end

      def self.none; end

      def self.m1; end

      def self.one; end
    end

    out = Hello.methods.grep(/^m(\d)$/) { %w[none one][Regexp.last_match(1).to_i] }.ai(colors: :none)
    expect(out).to eq("[\n    [0] none() Hello\n    [1]  one() Hello\n]")
  end

  # CVE-2026-67986
  describe 'obj1.methods.grep(pattern, &block) code injection' do
    let(:payload) { '#{Hello.injected}' } # rubocop:disable Lint/InterpolationCheck

    before do
      class Hello
        def self.m_one; end

        def self.injected; end
      end
    end

    it 'does not evaluate method names' do
      expect(Hello).not_to receive(:injected)

      name = :"m_#{payload}/"
      Hello.define_singleton_method(name) { nil }

      out = Hello.methods.grep(/^m_(.+)$/) { Regexp.last_match(1) }
      expect(out).to contain_exactly('one', "#{payload}/")
    end

    it 'does not evaluate the source of the pattern' do
      expect(Hello).not_to receive(:injected)

      out = Hello.methods.grep(Regexp.new("^m_(one)$|#{payload}")) { Regexp.last_match(1) }
      expect(out).to eq(%w[one])
    end
  end

  # See https://github.com/awesome-print/awesome_print/issues/30 for details.
  it 'grepping methods and converting them to_sym should work as expected' do
    class Hello
      private

      def him; end

      def his
        private_methods.grep(/^h..$/, &:to_sym)
      end

      def her
        private_methods.grep(/^.e.$/, &:to_sym)
      end
    end

    hello = Hello.new
    expect((hello.send(:his) - hello.send(:her)).sort_by(&:to_s)).to eq(%i[him his])
  end

  it 'appending garbage to methods array should not raise error' do
    arr = 42.methods << [:wtf]
    expect { arr.ai(colors: :none) }.not_to raise_error
    expect(arr.ai(colors: :none)).to match(/\s+\[:wtf\]\(\?\)\s+\?/) # [ :wtf ].to_s => [:wtf]
  end

  it 'computes name and argument column widths once when formatting a methods array' do
    stub_dotfile!
    obj = Object.new
    obj.define_singleton_method(:a) { |x| x }
    obj.define_singleton_method(:longer_method) { |first, *rest| [first, rest] }

    methods = obj.singleton_methods
    inspector = AmazingPrint::Inspector.new(colors: :none)
    formatter = AmazingPrint::Formatters::ArrayFormatter.new(methods, inspector)
    expect(formatter).to receive(:name_and_args_width).once.and_call_original

    out = formatter.format
    expect(out).to eq(
      [
        '[',
        "    [0]             a(x)            #{obj}",
        "    [1] longer_method(first, *rest) #{obj}",
        ']'
      ].join("\n")
    )
  end
end

# rubocop:enable Lint/ConstantDefinitionInBlock
