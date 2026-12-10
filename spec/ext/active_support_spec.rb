# frozen_string_literal: true

require 'spec_helper'

RSpec.describe 'AmazingPrint::ActiveSupport' do
  context 'when Rails is loaded', skip: -> { !ExtVerifier.has_rails? }.call do
    before do
      @ap = AmazingPrint::Inspector.new
    end

    it 'formats ActiveSupport::TimeWithZone as regular Time' do
      Time.zone = 'Eastern Time (US & Canada)'
      time = Time.utc(2007, 2, 10, 20, 30, 45).in_time_zone

      expected_date_str = (Rails.version.to_f >= 8.0 ? '2007-02-10' : 'Sat, 10 Feb 2007')
      expect(@ap.send(:awesome, time))
        .to eq("\e[0;32m#{expected_date_str} 15:30:45.000000000 EST -05:00\e[0m")
    end

    it 'formats HashWithIndifferentAccess as regular Hash' do
      hash = HashWithIndifferentAccess.new({ hello: 'world' })
      expect(@ap.send(:awesome, hash)).to eq("{\n    \"hello\"\e[0;37m => \e[0m\e[0;33m\"world\"\e[0m\n}")
    end

    # ActiveSupport sticks in instance variables to the date object. Make sure
    # we ignore that and format Date instance as regular date.
    it 'formates Date object as date' do
      date = Date.new(2003, 5, 26)
      expect(date.ai(colors: :none)).to eq('Mon, 26 May 2003')
      expect(date.ai).to eq("\e[0;32mMon, 26 May 2003\e[0m")
    end
  end

  context 'when loading colorize_logging' do
    before do
      require 'amazing_print/ext/active_support'
    end

    around do |example|
      original_force_colors = AmazingPrint.force_colors
      AmazingPrint.force_colors = nil
      example.run
    ensure
      AmazingPrint.force_colors = original_force_colors
    end

    it 'does not raise when ActiveSupport is partially loaded without try or LogSubscriber' do
      stub_const('ActiveSupport', Module.new)

      expect { AmazingPrint::ActiveSupport.apply_colorize_logging! }.not_to raise_error
      expect(AmazingPrint.force_colors).to be_nil
    end

    it 'does not raise when ActiveSupport is not defined' do
      hide_const('ActiveSupport')

      expect { AmazingPrint::ActiveSupport.apply_colorize_logging! }.not_to raise_error
      expect(AmazingPrint.force_colors).to be_nil
    end

    it 'uses ActiveSupport.colorize_logging when defined' do
      active_support = Module.new
      active_support.define_singleton_method(:colorize_logging) { true }
      stub_const('ActiveSupport', active_support)

      AmazingPrint::ActiveSupport.apply_colorize_logging!

      expect(AmazingPrint.force_colors).to be(true)
    end

    it 'respects false from ActiveSupport.colorize_logging without checking LogSubscriber' do
      log_subscriber = Module.new
      log_subscriber.define_singleton_method(:colorize_logging) { true }
      active_support = Module.new
      active_support.define_singleton_method(:colorize_logging) { false }
      active_support.const_set(:LogSubscriber, log_subscriber)
      stub_const('ActiveSupport', active_support)

      AmazingPrint::ActiveSupport.apply_colorize_logging!

      expect(AmazingPrint.force_colors).to be(false)
    end

    it 'falls back to ActiveSupport::LogSubscriber.colorize_logging when defined' do
      log_subscriber = Module.new
      log_subscriber.define_singleton_method(:colorize_logging) { true }
      active_support = Module.new
      active_support.const_set(:LogSubscriber, log_subscriber)
      stub_const('ActiveSupport', active_support)

      AmazingPrint::ActiveSupport.apply_colorize_logging!

      expect(AmazingPrint.force_colors).to be(true)
    end

    it 'does not raise on html: true when ActiveSupport is loaded without String#html_safe',
       skip: -> { ''.respond_to?(:html_safe) }.call do
      stub_const('ActiveSupport', Module.new)

      expect('hello'.ai(html: true, colors: :none)).to eq('<pre>&quot;hello&quot;</pre>')
    end
  end
end
