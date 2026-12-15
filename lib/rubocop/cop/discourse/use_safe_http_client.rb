# frozen_string_literal: true

module RuboCop
  module Cop
    module Discourse
      class UseSafeHttpClient < Base
        MSG =
          "Make outbound HTTP requests with Faraday or `FinalDestination`. " \
            "Use `FinalDestination::HTTP` in place of `Net::HTTP`."

        def_node_matcher :net_http?, <<~PATTERN
          (const (const {nil? cbase} :Net) :HTTP)
        PATTERN

        def_node_matcher :require_open_uri?, <<~PATTERN
          (send nil? :require (str "open-uri"))
        PATTERN

        def_node_matcher :uri_open?, <<~PATTERN
          {
            (send (const {nil? cbase} :URI) :open ...)
            (send (send (const {nil? cbase} :URI) {:parse :join} ...) :open ...)
            (send (send nil? :URI ...) :open ...)
          }
        PATTERN

        def on_const(node)
          add_offense(node) if net_http?(node)
        end

        def on_send(node)
          add_offense(node) if require_open_uri?(node) || uri_open?(node)
        end
        alias on_csend on_send
      end
    end
  end
end
