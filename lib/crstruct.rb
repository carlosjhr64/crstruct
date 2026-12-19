# frozen_string_literal: true

# Create-and-read struct classes with write-once attributes.
module CRStruct
  VERSION = '1.0.261219'

  # Lite OpenStruct-like class whose attributes can only be set once.
  class Open
    SETTER = /\A[[:alpha:]_][[:alnum:]_]*=\z/
    private_constant :SETTER

    # :reek:ManualDispatch
    def method_missing(name, *args)
      super unless !block_given? && SETTER.match?(name) && args.length == 1

      key = name[0..-2].to_sym
      if respond_to?(key)
        raise FrozenError, "can't modify CRStruct method: :#{key}"
      end

      define_singleton_method(key) { args.first }
    end

    # :reek:ManualDispatch
    def respond_to_missing?(name, *)
      (!frozen? && SETTER.match?(name) && !respond_to?(name[0..-2])) || super
    end
  end

  # CRStruct::Open subclass restricted to a fixed set of registered keys.
  class Registered < Open
    def initialize(*keys)
      super()
      @keys = keys
    end

    def define_singleton_method(key, &)
      unless @keys.include?(key)
        raise KeyError, "can't add unregistered key: :#{key}"
      end

      super
    end

    def respond_to_missing?(name, *)
      super && @keys.include?(name[0..-2].to_sym)
    end
  end
end
