# frozen_string_literal: true

module RuboCop
  module Cop
    module Discourse
      class NoUnboundedHttpClient < Base
        MSG =
          "Make outbound HTTP requests with Faraday or `FinalDestination`, " \
            "which apply Discourse's request limits."

        NET_HTTP_CONNECTION_METHODS = %i[
          new
          start
          get
          get_response
          get_print
          post
          post_form
          Proxy
        ].to_set.freeze

        def_node_matcher :net_http_connection?, <<~PATTERN
          (send (const (const {nil? cbase} :Net) :HTTP) NET_HTTP_CONNECTION_METHODS ...)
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

        def on_send(node)
          if net_http_connection?(node) || require_open_uri?(node) || uri_open?(node)
            add_offense(node)
          end
        end
        alias on_csend on_send
      end
    end
  end
end
