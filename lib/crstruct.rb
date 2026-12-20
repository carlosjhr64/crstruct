# frozen_string_literal: true

# Create-and-read struct classes with write-once attributes.
module CRStruct
  VERSION = '2.0.261220'

  KEY = /\A[[:alpha:]_][[:alnum:]_\p{M}]*\z/
  SETTER = /\A[[:alpha:]_][[:alnum:]_\p{M}]*=\z/
  private_constant :KEY, :SETTER

  # Lite OpenStruct-like class whose attributes can only be set once.
  class Open
    PROTECTED = %i[
      define_singleton_method
      method_missing
      singleton_method_added
      initialize_clone
      initialize_copy
      initialize_dup
      marshal_dump
      marshal_load
    ].freeze
    private_constant :PROTECTED

    def each
      return enum_for(:each) unless block_given?

      singleton_methods(false).sort.each { yield(it, public_send(it)) }
      self
    end

    def encode_with(coder)
      each { |key, value| coder[key.to_s] = value }
    end

    def init_with(coder)
      coder.map.each do |key, value|
        define_singleton_method(key.to_sym) { value }
      end
    end

    private

    def method_missing(name, *args)
      super unless !block_given? && SETTER.match?(name) && args.length == 1

      value = args.first
      define_singleton_method(name[0..-2].to_sym) { value }
      value
    end

    # :reek:ManualDispatch
    def respond_to_missing?(name, *)
      key = name[0..-2].to_sym
      (!frozen? && SETTER.match?(name) &&
        !PROTECTED.include?(key) && !respond_to?(key)) || super
    end

    # :reek:ManualDispatch
    def define_singleton_method(key, &)
      key = key.to_sym
      if PROTECTED.include?(key) || respond_to?(key)
        Kernel.raise(
          FrozenError.new("can't modify CRStruct method: :#{key}",
                          receiver: self)
        )
      end

      super
    end

    def initialize_dup(orig)
      super
      orig.each { |key, value| define_singleton_method(key) { value } }
    end

    def marshal_dump = each.to_h

    def marshal_load(attrs)
      attrs.each { |key, value| define_singleton_method(key) { value } }
    end
  end

  # CRStruct::Open subclass restricted to a fixed set of registered keys.
  class Registered < Open
    def initialize(*keys)
      super()
      @keys = keys.map do |key|
        next key.to_sym if (key in Symbol | String) && KEY.match?(key)

        Kernel.raise(ArgumentError, "invalid key: #{key.inspect}")
      end.uniq.freeze
    end

    def encode_with(coder)
      coder['keys'] = @keys.map(&:to_s)
      coder['attributes'] = each.to_h.transform_keys(&:to_s)
    end

    def init_with(coder)
      initialize(*coder['keys'])
      coder['attributes'].each do |key, value|
        define_singleton_method(key.to_sym) { value }
      end
    end

    private

    def respond_to_missing?(name, *)
      super && @keys.include?(name[0..-2].to_sym)
    end

    def define_singleton_method(key, &)
      key = key.to_sym
      unless @keys.include?(key)
        Kernel.raise(
          KeyError.new("can't add unregistered key: :#{key}",
                       receiver: self, key:)
        )
      end

      super
    end

    def marshal_dump = [@keys, super]

    def marshal_load(data)
      keys, attrs = data
      @keys = keys.freeze
      super(attrs)
    end
  end
end
