# frozen_string_literal: true

module CRStruct
  VERSION = '1.0.261219'
  # :reek:IrresponsibleModule
  class Open
    # :reek:ManualDispatch
    # :reek:NilCheck
    # :reek:UncommunicativeVariableName
    # rubocop:disable-next Style/MissingRespondToMissing
    def method_missing(key, *args, &blk)
      # rubocop:disable-next Style/AndOr, Layout/SpaceAroundOperators
      super unless blk.nil? and key[-1]=='=' and args.length==1
      # rubocop:disable-next Style/ParallelAssignment, Layout/SpaceAfterComma
      k,v = key[0..-2].to_sym,args[0]
      # rubocop:disable-next Layout/EmptyLineAfterGuardClause
      raise FrozenError, "can't modify CRStruct method: :#{k}" if respond_to? k
      # rubocop:disable-next Layout/SpaceBeforeBlockBraces
      # rubocop:disable-next Layout/SpaceInsideBlockBraces
      define_singleton_method(k){v}
    end
  end

  # :reek:IrresponsibleModule
  class Registered < Open
    # rubocop:disable-next Lint/MissingSuper
    def initialize(*keys)
      @keys = keys
    end

    # :reek:UncommunicativeParameterName
    # rubocop:disable Naming/MethodParameterName, Layout/SpaceAfterComma
    # rubocop:disable Naming/BlockForwarding, Style/ArgumentsForwarding
    def define_singleton_method(k,&blk)
      # rubocop:disable-next Layout/EmptyLineAfterGuardClause, Layout/LineLength
      raise KeyError, "can't add unregistered key: :#{k}" unless @keys.include? k
      # rubocop:disable-next Style/SuperArguments
      super(k,&blk)
    end
    # rubocop:enable Naming/MethodParameterName, Layout/SpaceAfterComma
    # rubocop:enable Naming/BlockForwarding, Style/ArgumentsForwarding
  end
end
