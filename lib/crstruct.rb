# frozen_string_literal: true

# Create-and-read struct classes with write-once attributes.
module CRStruct
  VERSION = '1.0.261219'

  # Lite OpenStruct-like class whose attributes can only be set once.
  class Open
    SETTER = /\A[[:alpha:]_][[:alnum:]_]*=\z/
    private_constant :SETTER

    def method_missing(name, *args)
      super unless !block_given? && SETTER.match?(name) && args.length == 1

      define_singleton_method(name[0..-2].to_sym) { args.first }
    end

    # :reek:ManualDispatch
    def respond_to_missing?(name, *)
      key = name[0..-2].to_sym
      (!frozen? && SETTER.match?(name) &&
        key != :define_singleton_method && !respond_to?(key)) || super
    end

    private

    # :reek:ManualDispatch
    def define_singleton_method(key, &)
      key = key.to_sym
      if key == :define_singleton_method || respond_to?(key)
        raise FrozenError, "can't modify CRStruct method: :#{key}"
      end

      super
    end
  end

  # CRStruct::Open subclass restricted to a fixed set of registered keys.
  class Registered < Open
    def initialize(*keys)
      super()
      @keys = keys.map(&:to_sym)
    end

    def respond_to_missing?(name, *)
      super && @keys.include?(name[0..-2].to_sym)
    end

    private

    def define_singleton_method(key, &)
      unless @keys.include?(key.to_sym)
        raise KeyError, "can't add unregistered key: :#{key}"
      end

      super
    end
  end
end
