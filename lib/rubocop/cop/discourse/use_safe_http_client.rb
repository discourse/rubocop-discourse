# frozen_string_literal: true

module RuboCop
  module Cop
    module Discourse
      class UseSafeHttpClient < Base
        MSG = "Use `FinalDestination::HTTP` for outbound HTTP requests."

        def_node_matcher :net_http?, <<~PATTERN
          (const (const {nil? cbase} :Net) :HTTP)
        PATTERN

        def_node_matcher :direct_client?, <<~PATTERN
          (const {nil? cbase} {:Faraday :Excon})
        PATTERN

        def_node_matcher :integration_constant?, <<~PATTERN
          (const _ {:Adapter :Logging :Error :TimeoutError :ConnectionFailed :SSLError})
        PATTERN

        def_node_matcher :client_require?, <<~PATTERN
          (send nil? :require (str {"open-uri" "excon" "faraday"}))
        PATTERN

        def_node_matcher :uri_open?, <<~PATTERN
          {
            (send (const {nil? cbase} :URI) :open ...)
            (send (send (const {nil? cbase} :URI) {:parse :join} ...) :open ...)
            (send (send nil? :URI ...) :open ...)
          }
        PATTERN

        def on_const(node)
          return unless net_http?(node) || direct_client?(node)
          return if direct_client?(node) && integration_constant?(node.parent)

          add_offense(node)
        end

        def on_send(node)
          add_offense(node) if client_require?(node) || uri_open?(node)
        end
        alias on_csend on_send
      end
    end
  end
end
