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

        CLIENT_CONSTANTS = %i[Excon HTTParty RestClient Typhoeus HTTPClient OpenURI].to_set.freeze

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

        def_node_matcher :client_constant?, <<~PATTERN
          (const {nil? cbase} CLIENT_CONSTANTS)
        PATTERN

        def_node_matcher :faraday_block, <<~PATTERN
          (block (send (const {nil? cbase} :Faraday) :new ...) (args (arg $_) ...) $_)
        PATTERN

        def_node_matcher :default_adapter_choice, <<~PATTERN
          (send (const {nil? cbase} :Faraday) :default_adapter= $_)
        PATTERN

        def_node_matcher :final_destination_adapter?, <<~PATTERN
          (const (const {nil? cbase} :FinalDestination) :FaradayAdapter)
        PATTERN

        def on_send(node)
          if net_http_connection?(node) || require_open_uri?(node) || uri_open?(node)
            add_offense(node)
            return
          end

          default_adapter_choice(node) do |adapter|
            add_offense(node) if !final_destination_adapter?(adapter)
          end
        end
        alias on_csend on_send

        def on_block(node)
          faraday_block(node) do |builder, body|
            body&.each_node(:send) do |send_node|
              next if send_node.method_name != :adapter
              next if !send_node.receiver&.lvar_type?
              next if send_node.receiver.children.first != builder
              next if final_destination_adapter?(send_node.first_argument)

              add_offense(send_node)
            end
          end
        end

        def on_const(node)
          add_offense(node) if client_constant?(node)
        end
      end
    end
  end
end
